import AppKit
import SwiftUI
import OrbitCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private static let activateExistingNotification = Notification.Name("\(OrbitVersion.bundleIdentifier).activateExistingInstance")
    private static let capsuleVisibleKey = "orbit.capsule.visible"
    private static let capsuleOriginXKey = "orbit.capsule.originX"
    private static let capsuleOriginYKey = "orbit.capsule.originY"

    private var viewModel: OrbitViewModel!
    private var mainPanel: OrbitFloatingPanel!
    private var mainGlassHost: LiquidGlassHost!
    private var miniPanel: MiniFocusHUDPanel!
    private var miniHostingView: NSHostingView<MiniFocusHUDView>!
    private var notchPanel: OrbitNotchPanel!
    private var statusBar: StatusBarController!
    private var hotKeyManager: GlobalHotKeyManager!
    private var localKeyMonitor: Any?
    private var activateObserver: NSObjectProtocol?

    private var shouldPersistCapsulePrefs: Bool {
        ProcessInfo.processInfo.environment["ORBIT_VAULT_DIR"] == nil
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Single-instance guard: wake existing Orbit instead of spawning duplicates
        if ProcessInfo.processInfo.environment["ORBIT_ALLOW_MULTIPLE_INSTANCES"] != "1",
           let bundleID = Bundle.main.bundleIdentifier {
            let myPID = ProcessInfo.processInfo.processIdentifier
            let others = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
                .filter { $0.processIdentifier != myPID }
            if !others.isEmpty {
                DistributedNotificationCenter.default().postNotificationName(
                    Self.activateExistingNotification,
                    object: bundleID,
                    userInfo: nil,
                    deliverImmediately: true
                )
                NSApp.terminate(nil)
                return
            }

            activateObserver = DistributedNotificationCenter.default().addObserver(
                forName: Self.activateExistingNotification,
                object: bundleID,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    self?.showHUD()
                }
            }
        }

        NSApp.setActivationPolicy(.accessory)
        installMinimalEditMenu()

        let vm = OrbitViewModel()
        self.viewModel = vm

        // Main floating Liquid Glass HUD (620 × 540)
        let hudSize = NSSize(width: 620, height: 540)
        let panel = OrbitFloatingPanel(size: hudSize)
        let rootView = OrbitRootView(vm: vm)
        let host = LiquidGlassHost(
            frame: NSRect(origin: .zero, size: hudSize),
            cornerRadius: 22,
            useRegularStyle: vm.snapshot.settings.glassStyleRegular,
            interactive: false,
            rootView: rootView
        )
        host.applyAppearance(vm.snapshot.settings.appearance)
        panel.contentView = host.containerView

        panel.onEscape = { [weak self] in
            self?.handleEscapeKey()
        }
        panel.shouldDismissOnClickOutside = { [weak vm] in
            guard let vm else { return true }
            return vm.snapshot.settings.dismissOnClickOutside && !vm.showSettings && vm.editingItem == nil
        }
        panel.shouldIgnoreClickAt = { [weak self] point in
            guard let self else { return false }
            if let statusFrame = self.statusBar?.buttonScreenFrame, statusFrame.contains(point) {
                return true
            }
            if let pill = self.miniPanel, pill.containsVisiblePillPoint(point) {
                return true
            }
            if let notch = self.notchPanel, notch.containsScreenPoint(point) {
                return true
            }
            return false
        }
        panel.onDismissRequested = { [weak self] in
            self?.hideHUD()
        }

        self.mainPanel = panel
        self.mainGlassHost = host

        // Multipurpose draggable porcelain/obsidian floating capsule (Codex-inspired)
        let pill = MiniFocusHUDPanel()
        let pillView = MiniFocusHUDView(
            vm: vm,
            onToggleMainHUD: { [weak self] in self?.toggleHUD() },
            onOpenScratchpad: { [weak self] in self?.openHUD(onTab: .scratch) },
            onQuickCaptureClipboard: { [weak self] in self?.quickCaptureClipboard() },
            onToggleFocus: { [weak vm] in vm?.toggleFocusRunning() }
        )
        let pillHosting = NSHostingView(rootView: pillView)
        pillHosting.sizingOptions = []
        pillHosting.frame = NSRect(origin: .zero, size: MiniFocusHUDPanel.panelSize)
        pillHosting.autoresizingMask = [.width, .height]
        pillHosting.wantsLayer = true
        pillHosting.layer?.backgroundColor = NSColor.clear.cgColor
        pill.contentView = pillHosting
        pill.menuTitles = { [weak vm] in
            let s = vm?.s ?? OrbitStrings(.zhHans)
            return (s.capsuleMenuHide, s.capsuleMenuResetPos, s.cmdOpenSettings)
        }
        pill.onRequestHide = { [weak vm] in
            guard let vm, vm.isMiniHUDVisible else { return }
            vm.toggleMiniHUD()
        }
        pill.onRequestOpenSettings = { [weak self] in
            self?.openHUD(onTab: nil)
            self?.viewModel.showSettings = true
        }
        pill.onPositionChanged = { [weak self] origin in
            guard let self, self.shouldPersistCapsulePrefs else { return }
            let defaults = UserDefaults.standard
            defaults.set(Double(origin.x), forKey: Self.capsuleOriginXKey)
            defaults.set(Double(origin.y), forKey: Self.capsuleOriginYKey)
        }
        pill.onPositionReset = { [weak self] in
            guard let self, self.shouldPersistCapsulePrefs else { return }
            let defaults = UserDefaults.standard
            defaults.removeObject(forKey: Self.capsuleOriginXKey)
            defaults.removeObject(forKey: Self.capsuleOriginYKey)
        }
        self.miniPanel = pill
        self.miniHostingView = pillHosting
        applyMiniPanelAppearance(vm.snapshot.settings.appearance)

        if shouldPersistCapsulePrefs {
            let defaults = UserDefaults.standard
            if defaults.object(forKey: Self.capsuleOriginXKey) != nil,
               defaults.object(forKey: Self.capsuleOriginYKey) != nil {
                let savedX = defaults.double(forKey: Self.capsuleOriginXKey)
                let savedY = defaults.double(forKey: Self.capsuleOriginYKey)
                pill.restoreOrigin(NSPoint(x: savedX, y: savedY))
            }
        }

        // Hardware-aware Dynamic Notch Island (auto-docks to MacBook Air/Pro notch)
        let notch = OrbitNotchPanel(
            viewModel: vm,
            onOpenMainHUD: { [weak self] in self?.openHUD(onTab: .focus) },
            onOpenScratchpad: { [weak self] in self?.openHUD(onTab: .scratch) },
            onQuickCaptureClipboard: { [weak self] in self?.quickCaptureClipboard() },
            onDropReceived: { [weak self] urls, texts in
                guard let self else { return }
                let context = self.viewModel.snapshot.settings.autoCaptureContext
                    ? ContextCaptureService.captureFrontmostContext()
                    : nil
                self.viewModel.captureDropped(urls: urls, texts: texts, context: context)
            }
        )
        self.notchPanel = notch

        // Status Bar Menu Item
        self.statusBar = StatusBarController(
            onToggleHUD: { [weak self] in self?.toggleHUD() },
            onToggleFocus: { [weak vm] in vm?.toggleFocusRunning() },
            onToggleMiniHUD: { [weak vm] in vm?.toggleMiniHUD() },
            onQuickCapture: { [weak self] in self?.quickCaptureClipboard() },
            onOpenVault: { [weak vm] in vm?.revealVaultInFinder() },
            onToggleLoginItem: { [weak vm] in
                guard let vm else { return }
                vm.toggleLoginItem(!vm.loginItemStatus.isOn)
            },
            onQuit: { NSApp.terminate(nil) }
        )

        // Wire ViewModel callbacks
        vm.onStatusBarNeedsRefresh = { [weak self] in
            self?.refreshStatusBar()
        }
        vm.onAppearanceChanged = { [weak self] mode, regular in
            self?.mainGlassHost.applyAppearance(mode)
            self?.mainGlassHost.updateStyle(useRegularStyle: regular)
            self?.applyMiniPanelAppearance(mode)
        }
        vm.onHotkeyChanged = { [weak self] preset in
            self?.hotKeyManager.register(preset: preset) ?? false
        }
        vm.onToggleMiniHUDPanel = { [weak self] visible in
            guard let self else { return }
            if visible {
                self.miniPanel.updateExpanded(self.viewModel.snapshot.focusSession.isRunning, animated: false)
                self.miniPanel.showPill()
            } else {
                self.miniPanel.hidePill()
            }
        }
        vm.onFocusRunningChanged = { [weak self] running in
            self?.miniPanel.updateExpanded(running, animated: true)
            self?.notchPanel.setFocusRunning(running)
        }
        vm.onNotchSettingsChanged = { [weak self] mode, hoverToExpand in
            self?.notchPanel.configure(
                mode: mode,
                hoverToExpand: hoverToExpand,
                showWindow: ProcessInfo.processInfo.environment["ORBIT_START_HIDDEN"] != "1"
            )
        }
        vm.onNotchPulseTriggered = { [weak self] active in
            self?.notchPanel.setPulseActive(active)
        }
        vm.onRequestHideHUD = { [weak self] in
            self?.hideHUD()
        }

        // Global Carbon Hotkeys (zero Accessibility permission prompts)
        let hotKeys = GlobalHotKeyManager()
        hotKeys.onToggleHUD = { [weak self] in self?.toggleHUD() }
        hotKeys.onQuickCaptureClipboard = { [weak self] in self?.quickCaptureClipboard() }
        hotKeys.register(preset: vm.snapshot.settings.hotkey)
        self.hotKeyManager = hotKeys

        installLocalKeyboardShortcuts()
        refreshStatusBar()

        // Present gracefully on launch unless explicitly started hidden
        let startHidden = ProcessInfo.processInfo.environment["ORBIT_START_HIDDEN"] == "1"
        notchPanel.configure(
            mode: vm.snapshot.settings.notchMode,
            hoverToExpand: vm.snapshot.settings.notchHoverToExpand,
            showWindow: !startHidden
        )
        notchPanel.setFocusRunning(vm.snapshot.focusSession.isRunning)

        if !startHidden {
            if shouldPersistCapsulePrefs && UserDefaults.standard.bool(forKey: Self.capsuleVisibleKey) {
                vm.isMiniHUDVisible = true
                miniPanel.updateExpanded(vm.snapshot.focusSession.isRunning, animated: false)
                miniPanel.showPill()
            }
            showHUD()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        viewModel?.prepareForTermination()
        notchPanel?.stop()
        if let observer = activateObserver {
            DistributedNotificationCenter.default().removeObserver(observer)
            activateObserver = nil
        }
        if let monitor = localKeyMonitor {
            NSEvent.removeMonitor(monitor)
            localKeyMonitor = nil
        }
    }

    private func toggleHUD() {
        if mainPanel.isVisible {
            hideHUD()
        } else {
            showHUD()
        }
    }

    private func showHUD() {
        let context = ContextCaptureService.captureFrontmostContext()
        viewModel.prepareForSummon(capturedContext: context)
        mainPanel.showAnimated(onScreenWithMouse: true)
    }

    private func openHUD(onTab: OrbitTab?) {
        if let onTab {
            viewModel.activeTab = onTab
        }
        if !mainPanel.isVisible {
            showHUD()
        } else {
            mainPanel.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    private func applyMiniPanelAppearance(_ mode: AppearanceMode) {
        switch mode {
        case .system:
            miniPanel.appearance = nil
        case .light:
            miniPanel.appearance = NSAppearance(named: .aqua)
        case .dark:
            miniPanel.appearance = NSAppearance(named: .darkAqua)
        }
    }

    private func hideHUD() {
        viewModel.flushPendingPersistence()
        viewModel.showCommandPalette = false
        mainPanel.hideAnimated()
    }

    private func quickCaptureClipboard() {
        let context = viewModel.snapshot.settings.autoCaptureContext
            ? ContextCaptureService.captureFrontmostContext()
            : nil
        viewModel.captureClipboard(context: context)
        if !mainPanel.isVisible {
            NSSound(named: NSSound.Name("Pop"))?.play()
        }
    }

    private func refreshStatusBar() {
        statusBar.update(
            language: viewModel.lang,
            hotkeyLabel: viewModel.snapshot.settings.hotkey.displayLabel,
            mode: viewModel.snapshot.settings.menuBarMode,
            openTodayCount: viewModel.openTodayCount,
            activeTaskTitle: viewModel.activeFocusItem?.title,
            focusClock: viewModel.snapshot.focusSession.compactClock,
            isFocusRunning: viewModel.snapshot.focusSession.isRunning
        )
    }

    private func handleEscapeKey() {
        if viewModel.showCommandPalette {
            viewModel.showCommandPalette = false
            viewModel.resetCommandPalette()
        } else if viewModel.showSettings {
            viewModel.showSettings = false
        } else if viewModel.editingItem != nil {
            viewModel.editingItem = nil
        } else {
            hideHUD()
        }
    }

    private func installLocalKeyboardShortcuts() {
        localKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

            if event.keyCode == 53 { // Escape
                self.handleEscapeKey()
                return nil
            }

            if self.viewModel.showCommandPalette {
                if event.keyCode == 125 { // Down arrow
                    self.viewModel.moveCommandPaletteSelection(delta: 1)
                    return nil
                }
                if event.keyCode == 126 { // Up arrow
                    self.viewModel.moveCommandPaletteSelection(delta: -1)
                    return nil
                }
                if event.keyCode == 36 { // Return
                    self.viewModel.commandPaletteTriggerToken += 1
                    return nil
                }
            }

            guard flags.contains(.command) else { return event }
            let key = event.charactersIgnoringModifiers?.lowercased() ?? ""

            if flags == [.command] {
                switch key {
                case "k":
                    let next = !self.viewModel.showCommandPalette
                    self.viewModel.showCommandPalette = next
                    if next { self.viewModel.resetCommandPalette() }
                    return nil
                case ",":
                    self.viewModel.showSettings.toggle()
                    return nil
                case "n":
                    self.viewModel.focusOmnibar()
                    return nil
                case "1":
                    self.viewModel.activeTab = .focus
                    return nil
                case "2":
                    self.viewModel.activeTab = .stream
                    return nil
                case "3":
                    self.viewModel.activeTab = .scratch
                    return nil
                case "4":
                    self.viewModel.activeTab = .log
                    return nil
                case "q":
                    NSApp.terminate(nil)
                    return nil
                default:
                    break
                }
            }

            if flags == [.command, .shift] && key == "p" {
                self.viewModel.toggleMiniHUD()
                return nil
            }

            return event
        }
    }

    private func installMinimalEditMenu() {
        let mainMenu = NSMenu()
        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "Quit Orbit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appMenuItem.submenu = appMenu

        // Standard Edit menu so ⌘C / ⌘V / ⌘X / ⌘A / ⌘Z always work in borderless NSPanel
        let editMenuItem = NSMenuItem()
        mainMenu.addItem(editMenuItem)
        let editMenu = NSMenu(title: "Edit")
        editMenu.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        let redo = NSMenuItem(title: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        redo.keyEquivalentModifierMask = [.command, .shift]
        editMenu.addItem(redo)
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editMenuItem.submenu = editMenu

        NSApp.mainMenu = mainMenu
    }
}
