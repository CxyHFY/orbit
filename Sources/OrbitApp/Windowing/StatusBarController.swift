import AppKit
import OrbitCore

@MainActor
final class StatusBarController: NSObject {
    private let statusItem: NSStatusItem
    private let onToggleHUD: () -> Void
    private let onToggleFocus: () -> Void
    private let onToggleMiniHUD: () -> Void
    private let onQuickCapture: () -> Void
    private let onOpenVault: () -> Void
    private let onToggleLoginItem: () -> Void
    private let onQuit: () -> Void

    private var latestTitle: String = ""
    private var latestIsRunning: Bool = false
    private var latestLanguage: AppLanguage = .zhHans
    private var latestHotkeyLabel: String = HotkeyPreset.optionSpace.displayLabel

    var buttonScreenFrame: NSRect? {
        guard let window = statusItem.button?.window else { return nil }
        return window.frame.insetBy(dx: -4, dy: -4)
    }

    init(
        onToggleHUD: @escaping () -> Void,
        onToggleFocus: @escaping () -> Void,
        onToggleMiniHUD: @escaping () -> Void,
        onQuickCapture: @escaping () -> Void,
        onOpenVault: @escaping () -> Void,
        onToggleLoginItem: @escaping () -> Void,
        onQuit: @escaping () -> Void
    ) {
        self.onToggleHUD = onToggleHUD
        self.onToggleFocus = onToggleFocus
        self.onToggleMiniHUD = onToggleMiniHUD
        self.onQuickCapture = onQuickCapture
        self.onOpenVault = onOpenVault
        self.onToggleLoginItem = onToggleLoginItem
        self.onQuit = onQuit

        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        super.init()

        if let button = statusItem.button {
            button.image = Self.makeOrbitTemplateImage(pulsing: false)
            button.imagePosition = .imageLeading
            button.target = self
            button.action = #selector(handleClick(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            button.toolTip = OrbitStrings(.zhHans).statusBarTooltip(HotkeyPreset.optionSpace.displayLabel)
        }
    }

    func update(
        language: AppLanguage,
        hotkeyLabel: String,
        mode: MenuBarDisplayMode,
        openTodayCount: Int,
        activeTaskTitle: String?,
        focusClock: String?,
        isFocusRunning: Bool
    ) {
        guard let button = statusItem.button else { return }

        if latestLanguage != language || latestHotkeyLabel != hotkeyLabel {
            latestLanguage = language
            latestHotkeyLabel = hotkeyLabel
            button.toolTip = OrbitStrings(language).statusBarTooltip(hotkeyLabel)
        }

        if latestIsRunning != isFocusRunning {
            latestIsRunning = isFocusRunning
            button.image = Self.makeOrbitTemplateImage(pulsing: isFocusRunning)
        }

        let s = OrbitStrings(language)
        let newTitle: String
        switch mode {
        case .iconOnly:
            newTitle = ""
        case .countOnly:
            newTitle = openTodayCount > 0 ? " \(openTodayCount)" : ""
        case .focusTicker:
            if isFocusRunning, let clock = focusClock {
                let compact = activeTaskTitle.map { Self.truncate($0, max: 14) } ?? s.statusBarFallbackFocus
                newTitle = " \(compact) · \(clock)"
            } else if openTodayCount > 0 {
                newTitle = " \(openTodayCount)"
            } else {
                newTitle = ""
            }
        }

        if newTitle != latestTitle {
            latestTitle = newTitle
            let font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium)
            let attrs: [NSAttributedString.Key: Any] = [.font: font]
            button.attributedTitle = NSAttributedString(string: newTitle, attributes: attrs)
        }
    }

    @objc private func handleClick(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else {
            onToggleHUD()
            return
        }
        if event.type == .rightMouseUp || event.modifierFlags.contains(.control) {
            showContextMenu(from: sender)
        } else {
            onToggleHUD()
        }
    }

    private func showContextMenu(from button: NSStatusBarButton) {
        let s = OrbitStrings(latestLanguage)
        let menu = NSMenu()

        let toggleItem = NSMenuItem(title: s.menuShowHide, action: #selector(menuToggleHUD), keyEquivalent: "")
        toggleItem.target = self
        menu.addItem(toggleItem)

        let focusTitle = latestIsRunning ? s.menuPauseFocus : s.menuStartFocus
        let focusItem = NSMenuItem(title: focusTitle, action: #selector(menuToggleFocus), keyEquivalent: "")
        focusItem.target = self
        menu.addItem(focusItem)

        let miniItem = NSMenuItem(title: s.menuToggleMiniHUD, action: #selector(menuToggleMiniHUD), keyEquivalent: "")
        miniItem.target = self
        menu.addItem(miniItem)

        let clipItem = NSMenuItem(title: s.menuQuickCapture, action: #selector(menuQuickCapture), keyEquivalent: "")
        clipItem.target = self
        menu.addItem(clipItem)

        menu.addItem(.separator())

        let vaultItem = NSMenuItem(title: s.menuOpenVault, action: #selector(menuOpenVault), keyEquivalent: "")
        vaultItem.target = self
        menu.addItem(vaultItem)

        let loginItem = NSMenuItem(title: s.menuLaunchAtLogin, action: #selector(menuToggleLogin), keyEquivalent: "")
        loginItem.target = self
        loginItem.state = LoginItemManager.status.isOn ? .on : .off
        menu.addItem(loginItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: s.menuQuit, action: #selector(menuQuit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        button.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func menuToggleHUD() { onToggleHUD() }
    @objc private func menuToggleFocus() { onToggleFocus() }
    @objc private func menuToggleMiniHUD() { onToggleMiniHUD() }
    @objc private func menuQuickCapture() { onQuickCapture() }
    @objc private func menuOpenVault() { onOpenVault() }
    @objc private func menuToggleLogin() { onToggleLoginItem() }
    @objc private func menuQuit() { onQuit() }

    private static func truncate(_ text: String, max: Int) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count > max else { return trimmed }
        let end = trimmed.index(trimmed.startIndex, offsetBy: max - 1)
        return String(trimmed[..<end]) + "…"
    }

    private static func makeOrbitTemplateImage(pulsing: Bool) -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size, flipped: false) { rect in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            ctx.setShouldAntialias(true)
            let center = CGPoint(x: rect.midX, y: rect.midY)

            // Tilted orbital ring
            ctx.saveGState()
            ctx.translateBy(x: center.x, y: center.y)
            ctx.rotate(by: -0.44)
            let ringRect = CGRect(x: -7.5, y: -3.2, width: 15, height: 6.4)
            ctx.setStrokeColor(NSColor.labelColor.cgColor)
            ctx.setLineWidth(1.35)
            ctx.strokeEllipse(in: ringRect)
            ctx.restoreGState()

            // Core floating sphere
            let dotRadius: CGFloat = pulsing ? 3.2 : 2.5
            let dotRect = CGRect(
                x: center.x - dotRadius,
                y: center.y - dotRadius,
                width: dotRadius * 2,
                height: dotRadius * 2
            )
            ctx.setFillColor(NSColor.labelColor.cgColor)
            ctx.fillEllipse(in: dotRect)

            // Tiny satellite speck on upper right orbit
            if pulsing {
                let satRect = CGRect(x: center.x + 4.4, y: center.y + 3.2, width: 2.3, height: 2.3)
                ctx.fillEllipse(in: satRect)
            }
            return true
        }
        image.isTemplate = true
        return image
    }
}
