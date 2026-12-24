import AppKit
import Foundation
import Observation
import OrbitCore
import SwiftUI

struct NotchGeometry: Equatable {
    let screenName: String
    let screenFrame: NSRect
    let notchWidth: CGFloat
    let notchHeight: CGFloat
    let notchCenterX: CGFloat
    let screenTopY: CGFloat
    let isPhysicalNotch: Bool

    static func resolve(mode: NotchMode) -> NotchGeometry? {
        guard mode != .off else { return nil }

        // Prefer a display with a physical MacBook camera housing (notch)
        for screen in NSScreen.screens {
            let safeTop = screen.safeAreaInsets.top
            if safeTop > 0,
               let leftArea = screen.auxiliaryTopLeftArea,
               let rightArea = screen.auxiliaryTopRightArea {
                let rawWidth = rightArea.minX - leftArea.maxX
                if rawWidth > 40 {
                    let centerX = (leftArea.maxX + rightArea.minX) / 2
                    return NotchGeometry(
                        screenName: screen.localizedName,
                        screenFrame: screen.frame,
                        notchWidth: round(rawWidth),
                        notchHeight: round(safeTop),
                        notchCenterX: round(centerX),
                        screenTopY: screen.frame.maxY,
                        isPhysicalNotch: true
                    )
                }
            }
        }

        guard mode == .auto, let fallback = NSScreen.main ?? NSScreen.screens.first else {
            return nil
        }

        // Virtual dynamic island tucked cleanly below the top menu edge on non-notched displays
        return NotchGeometry(
            screenName: fallback.localizedName,
            screenFrame: fallback.frame,
            notchWidth: 164,
            notchHeight: 28,
            notchCenterX: round(fallback.frame.midX),
            screenTopY: fallback.frame.maxY,
            isPhysicalNotch: false
        )
    }
}

enum NotchVisualState: Equatable {
    case dormant
    case peek
    case ears
    case pulse
    case expanded
    case dropTarget
}

@MainActor
@Observable
final class NotchInteractionState {
    var visualState: NotchVisualState = .dormant
    var previousState: NotchVisualState = .dormant
    var geometry: NotchGeometry?
    var isDropHovered: Bool = false
    var isQuickInputFocused: Bool = false

    static let canvasWidth: CGFloat = 504
    static let canvasHeight: CGFloat = 276

    static let expandedBodyWidth: CGFloat = 440
    static let dropBodyWidth: CGFloat = 368

    func shoulderRadius(for state: NotchVisualState) -> CGFloat {
        guard geometry?.isPhysicalNotch ?? true else { return 0 }
        switch state {
        case .dormant: return 8
        case .peek, .ears: return 10
        case .pulse: return 12
        case .expanded: return 14
        case .dropTarget: return 13
        }
    }

    var currentShoulderRadius: CGFloat {
        shoulderRadius(for: visualState)
    }

    var currentBottomRadius: CGFloat {
        let isPhysical = geometry?.isPhysicalNotch ?? true
        switch visualState {
        case .dormant: return isPhysical ? 10 : 11
        case .peek: return isPhysical ? 12 : 13
        case .ears: return isPhysical ? 13 : 16
        case .pulse: return 20
        case .expanded: return 24
        case .dropTarget: return 22
        }
    }

    func bodyWidth(for state: NotchVisualState) -> CGFloat {
        let nw = geometry?.notchWidth ?? 180
        let isPhysical = geometry?.isPhysicalNotch ?? true

        switch state {
        case .dormant:
            return isPhysical ? nw : 124
        case .peek:
            return isPhysical ? (nw + 18) : 148
        case .ears:
            return nw + 124
        case .pulse:
            return max(nw + 136, 326)
        case .expanded:
            return Self.expandedBodyWidth
        case .dropTarget:
            return Self.dropBodyWidth
        }
    }

    var currentSize: CGSize {
        let nh = geometry?.notchHeight ?? 32
        let isPhysical = geometry?.isPhysicalNotch ?? true
        let shoulder = currentShoulderRadius
        let width = bodyWidth(for: visualState) + shoulder * 2

        let height: CGFloat
        switch visualState {
        case .dormant:
            height = isPhysical ? nh : 22
        case .peek:
            height = isPhysical ? (nh + 3) : 26
        case .ears:
            height = max(nh, 32)
        case .pulse:
            height = nh + 40
        case .expanded:
            height = nh + 206
        case .dropTarget:
            height = nh + 108
        }
        return CGSize(width: width, height: height)
    }

    func transition(to next: NotchVisualState) {
        guard visualState != next else { return }
        previousState = visualState
        visualState = next
    }

    var isExpandingTransition: Bool {
        rank(of: visualState) >= rank(of: previousState)
    }

    private func rank(of state: NotchVisualState) -> Int {
        switch state {
        case .dormant: return 0
        case .peek: return 1
        case .ears: return 2
        case .pulse: return 3
        case .dropTarget: return 4
        case .expanded: return 5
        }
    }

    func activeScreenRect(extraPadding: CGFloat = 0) -> NSRect? {
        guard let geometry else { return nil }
        let size = currentSize
        let topOffset: CGFloat = geometry.isPhysicalNotch ? 0 : 4
        let originX = geometry.notchCenterX - size.width / 2 - extraPadding
        let originY = geometry.screenTopY - topOffset - size.height - extraPadding
        return NSRect(
            x: originX,
            y: originY,
            width: size.width + extraPadding * 2,
            height: size.height + extraPadding * 2
        )
    }

    // Exact visible obsidian box excluding outer concave shoulders so leaving the black frame triggers instant collapse
    func visibleBlackBoxScreenRect(padding: CGFloat = 0) -> NSRect? {
        guard let geometry else { return nil }
        let bodyW = bodyWidth(for: visualState)
        let height = currentSize.height
        let topOffset: CGFloat = geometry.isPhysicalNotch ? 0 : 4
        let originX = geometry.notchCenterX - bodyW / 2 - padding
        let originY = geometry.screenTopY - topOffset - height - padding
        return NSRect(
            x: originX,
            y: originY,
            width: bodyW + padding * 2,
            height: height + padding * 2
        )
    }

    func dropZoneScreenRect() -> NSRect? {
        guard let geometry else { return nil }
        let halfW = max(geometry.notchWidth / 2 + 78, 150)
        let height: CGFloat = geometry.notchHeight + 52
        return NSRect(
            x: geometry.notchCenterX - halfW,
            y: geometry.screenTopY - height,
            width: halfW * 2,
            height: height + 10
        )
    }
}

@MainActor
final class OrbitNotchPanel: NSPanel {
    let interactionState = NotchInteractionState()

    private var mode: NotchMode = .auto
    private var hoverToExpand: Bool = true
    private var focusRunning: Bool = false
    private var pulseActive: Bool = false
    private var isStarted: Bool = false

    private var hoverExpandTask: Task<Void, Never>?
    private var hoverCollapseTask: Task<Void, Never>?
    private var exitWatchdogTimer: Timer?
    private var baselineDragChangeCount: Int = NSPasteboard(name: .drag).changeCount
    private var isPotentialDragActive = false

    nonisolated(unsafe) private var globalMouseMonitor: Any?
    nonisolated(unsafe) private var localMouseMonitor: Any?
    nonisolated(unsafe) private var screenObserver: NSObjectProtocol?

    private let onDropReceived: ([URL], [String]) -> Void

    init(
        viewModel: OrbitViewModel,
        onOpenMainHUD: @escaping () -> Void,
        onOpenScratchpad: @escaping () -> Void,
        onQuickCaptureClipboard: @escaping () -> Void,
        onDropReceived: @escaping ([URL], [String]) -> Void
    ) {
        self.onDropReceived = onDropReceived

        let initialRect = NSRect(
            x: 0,
            y: 0,
            width: NotchInteractionState.canvasWidth,
            height: NotchInteractionState.canvasHeight
        )
        super.init(
            contentRect: initialRect,
            styleMask: [.nonactivatingPanel, .borderless, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        self.isFloatingPanel = true
        self.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.statusWindow)) + 3)
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle, .stationary]
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = false
        self.hidesOnDeactivate = false
        self.ignoresMouseEvents = true
        self.animationBehavior = .none

        let rootView = NotchIslandView(
            vm: viewModel,
            state: interactionState,
            onRequestExpand: { [weak self] in self?.expandNow() },
            onRequestCollapse: { [weak self] in self?.collapseToRest() },
            onRequestFocusInput: { [weak self] in self?.activateForTyping() },
            onOpenMainHUD: { [weak self] in
                self?.collapseToRest()
                onOpenMainHUD()
            },
            onOpenScratchpad: { [weak self] in
                self?.collapseToRest()
                onOpenScratchpad()
            },
            onQuickCaptureClipboard: onQuickCaptureClipboard
        )

        let hosting = NSHostingView(rootView: rootView)
        hosting.sizingOptions = []
        hosting.frame = initialRect
        hosting.autoresizingMask = [.width, .height]
        hosting.wantsLayer = true
        hosting.layer?.backgroundColor = NSColor.clear.cgColor

        let dropContainer = NotchDropContainerView(frame: initialRect)
        dropContainer.autoresizingMask = [.width, .height]
        dropContainer.addSubview(hosting)

        dropContainer.onDragEntered = { [weak self] in
            Task { @MainActor in
                guard let self else { return }
                self.hoverCollapseTask?.cancel()
                self.interactionState.isDropHovered = true
                self.interactionState.transition(to: .dropTarget)
                self.ignoresMouseEvents = false
                self.startExitWatchdogIfNeeded()
            }
        }
        dropContainer.onDragExited = { [weak self] in
            Task { @MainActor in
                guard let self else { return }
                self.interactionState.isDropHovered = false
                if !self.isPotentialDragActive {
                    self.collapseToRest()
                }
            }
        }
        dropContainer.onDragEnded = { [weak self] in
            Task { @MainActor in
                guard let self else { return }
                self.isPotentialDragActive = false
                self.interactionState.isDropHovered = false
                self.collapseToRest()
            }
        }
        dropContainer.onPerformDrop = { [weak self] urls, texts in
            Task { @MainActor in
                guard let self else { return }
                self.isPotentialDragActive = false
                self.interactionState.isDropHovered = false
                self.onDropReceived(urls, texts)
            }
        }

        self.contentView = dropContainer
    }

    deinit {
        if let g = globalMouseMonitor { NSEvent.removeMonitor(g) }
        if let l = localMouseMonitor { NSEvent.removeMonitor(l) }
        if let obs = screenObserver { NotificationCenter.default.removeObserver(obs) }
    }

    override var canBecomeKey: Bool {
        interactionState.visualState == .expanded
    }
    override var canBecomeMain: Bool { false }

    override func cancelOperation(_ sender: Any?) {
        collapseToRest()
    }

    func configure(mode: NotchMode, hoverToExpand: Bool, showWindow: Bool = true) {
        self.mode = mode
        self.hoverToExpand = hoverToExpand
        repositionForCurrentScreens(showWindow: showWindow)

        if !isStarted {
            isStarted = true
            installMonitors()
        }
    }

    func setFocusRunning(_ running: Bool) {
        guard focusRunning != running else { return }
        focusRunning = running
        if interactionState.visualState != .expanded &&
           interactionState.visualState != .dropTarget &&
           interactionState.visualState != .peek &&
           !pulseActive {
            interactionState.transition(to: running ? .ears : .dormant)
        }
    }

    func setPulseActive(_ active: Bool) {
        pulseActive = active
        if active {
            if interactionState.visualState != .expanded && interactionState.visualState != .dropTarget {
                interactionState.transition(to: .pulse)
            }
        } else if interactionState.visualState == .pulse {
            interactionState.transition(to: restingState())
        }
    }

    func containsScreenPoint(_ point: NSPoint) -> Bool {
        guard isVisible, let rect = interactionState.activeScreenRect() else { return false }
        return rect.contains(point)
    }

    func stop() {
        hoverExpandTask?.cancel()
        hoverCollapseTask?.cancel()
        stopExitWatchdog()
        if let g = globalMouseMonitor {
            NSEvent.removeMonitor(g)
            globalMouseMonitor = nil
        }
        if let l = localMouseMonitor {
            NSEvent.removeMonitor(l)
            localMouseMonitor = nil
        }
        if let obs = screenObserver {
            NotificationCenter.default.removeObserver(obs)
            screenObserver = nil
        }
        orderOut(nil)
    }

    private func activateForTyping() {
        if interactionState.visualState != .expanded {
            expandNow()
        }
        ignoresMouseEvents = false
        NSApp.activate(ignoringOtherApps: true)
        makeKeyAndOrderFront(nil)
    }

    private func restingState() -> NotchVisualState {
        if pulseActive { return .pulse }
        if focusRunning { return .ears }
        return .dormant
    }

    private func expandNow() {
        hoverExpandTask?.cancel()
        hoverExpandTask = nil
        hoverCollapseTask?.cancel()
        hoverCollapseTask = nil
        ignoresMouseEvents = false
        interactionState.transition(to: .expanded)
        startExitWatchdogIfNeeded()
    }

    private func collapseToRest() {
        hoverExpandTask?.cancel()
        hoverExpandTask = nil
        hoverCollapseTask?.cancel()
        hoverCollapseTask = nil
        stopExitWatchdog()
        interactionState.isQuickInputFocused = false
        interactionState.isDropHovered = false
        makeFirstResponder(nil)
        interactionState.transition(to: restingState())
        updateMousePassThrough(for: NSEvent.mouseLocation)
    }

    private func repositionForCurrentScreens(showWindow: Bool) {
        guard let geometry = NotchGeometry.resolve(mode: mode) else {
            interactionState.geometry = nil
            stopExitWatchdog()
            orderOut(nil)
            return
        }

        interactionState.geometry = geometry
        let originX = round(geometry.notchCenterX - NotchInteractionState.canvasWidth / 2)
        let originY = round(geometry.screenTopY - NotchInteractionState.canvasHeight)
        setFrame(
            NSRect(
                x: originX,
                y: originY,
                width: NotchInteractionState.canvasWidth,
                height: NotchInteractionState.canvasHeight
            ),
            display: true
        )

        if interactionState.visualState != .expanded && interactionState.visualState != .dropTarget {
            interactionState.transition(to: restingState())
        }

        if showWindow {
            orderFrontRegardless()
        }
    }

    private func installMonitors() {
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.repositionForCurrentScreens(showWindow: self?.isVisible ?? true)
            }
        }

        let mask: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDragged, .leftMouseUp, .leftMouseDown]
        globalMouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: mask) { [weak self] event in
            let type = event.type
            Task { @MainActor in
                self?.handlePointerEvent(type: type, isGlobal: true)
            }
        }
        localMouseMonitor = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self] event in
            let type = event.type
            Task { @MainActor in
                self?.handlePointerEvent(type: type, isGlobal: false)
            }
            return event
        }
    }

    private func startExitWatchdogIfNeeded() {
        guard exitWatchdogTimer == nil else { return }
        let timer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                let st = self.interactionState.visualState
                if st != .peek && st != .expanded && st != .dropTarget {
                    self.stopExitWatchdog()
                    return
                }
                if !self.isPotentialDragActive {
                    self.handleHover(at: NSEvent.mouseLocation)
                }
            }
        }
        timer.tolerance = 0.01
        exitWatchdogTimer = timer
    }

    private func stopExitWatchdog() {
        exitWatchdogTimer?.invalidate()
        exitWatchdogTimer = nil
    }

    private func handlePointerEvent(type: NSEvent.EventType, isGlobal: Bool) {
        guard isVisible, interactionState.geometry != nil else { return }
        let mouse = NSEvent.mouseLocation

        switch type {
        case .leftMouseDragged:
            let dragCount = NSPasteboard(name: .drag).changeCount
            if dragCount != baselineDragChangeCount {
                if let dropZone = interactionState.dropZoneScreenRect(), dropZone.contains(mouse) {
                    isPotentialDragActive = true
                    hoverExpandTask?.cancel()
                    hoverCollapseTask?.cancel()
                    ignoresMouseEvents = false
                    if interactionState.visualState != .dropTarget {
                        interactionState.transition(to: .dropTarget)
                    }
                    startExitWatchdogIfNeeded()
                }
            }

        case .leftMouseUp:
            baselineDragChangeCount = NSPasteboard(name: .drag).changeCount
            if isPotentialDragActive {
                isPotentialDragActive = false
                if !interactionState.isDropHovered {
                    collapseToRest()
                }
            }

        case .leftMouseDown:
            if interactionState.visualState == .expanded,
               isGlobal,
               let activeRect = interactionState.activeScreenRect(extraPadding: 8),
               !activeRect.contains(mouse) {
                collapseToRest()
            }

        case .mouseMoved:
            baselineDragChangeCount = NSPasteboard(name: .drag).changeCount
            handleHover(at: mouse)

        default:
            break
        }
    }

    private func handleHover(at mouse: NSPoint) {
        let padding: CGFloat = (interactionState.visualState == .expanded) ? 2 : 4
        guard let boxRect = interactionState.visibleBlackBoxScreenRect(padding: padding) else {
            ignoresMouseEvents = true
            return
        }

        let inside = boxRect.contains(mouse)
        if inside {
            hoverCollapseTask?.cancel()
            hoverCollapseTask = nil
            ignoresMouseEvents = false

            if interactionState.visualState == .dormant {
                interactionState.transition(to: .peek)
                startExitWatchdogIfNeeded()
            }

            if hoverToExpand &&
               interactionState.visualState != .expanded &&
               interactionState.visualState != .dropTarget &&
               hoverExpandTask == nil {
                hoverExpandTask = Task { @MainActor [weak self] in
                    try? await Task.sleep(nanoseconds: 120_000_000)
                    guard !Task.isCancelled, let self else { return }
                    self.hoverExpandTask = nil
                    if let rect = self.interactionState.visibleBlackBoxScreenRect(padding: 4),
                       rect.contains(NSEvent.mouseLocation),
                       self.interactionState.visualState != .dropTarget {
                        self.interactionState.transition(to: .expanded)
                        self.startExitWatchdogIfNeeded()
                    }
                }
            }
        } else {
            hoverExpandTask?.cancel()
            hoverExpandTask = nil

            if interactionState.visualState == .peek || interactionState.visualState == .expanded {
                // Leaving the visible black box immediately unfocuses and begins collapsing with 0ms delay
                collapseToRest()
            } else if interactionState.visualState != .dropTarget {
                ignoresMouseEvents = true
            }
        }
    }

    private func updateMousePassThrough(for mouse: NSPoint) {
        guard let rect = interactionState.visibleBlackBoxScreenRect(padding: 4) else {
            ignoresMouseEvents = true
            return
        }
        ignoresMouseEvents = !rect.contains(mouse)
    }
}

final class NotchDropContainerView: NSView {
    var onDragEntered: (() -> Void)?
    var onDragExited: (() -> Void)?
    var onDragEnded: (() -> Void)?
    var onPerformDrop: (([URL], [String]) -> Void)?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        registerForDraggedTypes([.fileURL, .URL, .string])
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        registerForDraggedTypes([.fileURL, .URL, .string])
    }

    override func draggingEntered(_ sender: any NSDraggingInfo) -> NSDragOperation {
        onDragEntered?()
        return .copy
    }

    override func draggingUpdated(_ sender: any NSDraggingInfo) -> NSDragOperation {
        .copy
    }

    override func draggingExited(_ sender: (any NSDraggingInfo)?) {
        onDragExited?()
    }

    override func draggingEnded(_ sender: any NSDraggingInfo) {
        onDragEnded?()
    }

    override func performDragOperation(_ sender: any NSDraggingInfo) -> Bool {
        let pb = sender.draggingPasteboard
        var urls: [URL] = []
        var texts: [String] = []

        if let fileURLs = pb.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL],
           !fileURLs.isEmpty {
            urls.append(contentsOf: fileURLs)
        } else if let anyURLs = pb.readObjects(forClasses: [NSURL.self], options: nil) as? [URL],
                  !anyURLs.isEmpty {
            urls.append(contentsOf: anyURLs)
        }

        if let str = pb.string(forType: .string)?.trimmingCharacters(in: .whitespacesAndNewlines),
           !str.isEmpty {
            texts.append(str)
        }

        guard !urls.isEmpty || !texts.isEmpty else { return false }
        onPerformDrop?(urls, texts)
        return true
    }
}
