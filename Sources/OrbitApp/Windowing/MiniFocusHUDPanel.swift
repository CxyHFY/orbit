import AppKit

@MainActor
final class MiniFocusHUDPanel: NSPanel {
    static let shadowMargin: CGFloat = 18
    static let capsuleHeight: CGFloat = 42
    static let compactPillWidth: CGFloat = 168
    static let expandedPillWidth: CGFloat = 336

    // Always use a fixed transparent canvas so Focus expand/collapse animates purely at 120Hz in SwiftUI with zero window-resize stutter
    static var panelSize: NSSize {
        NSSize(width: expandedPillWidth + shadowMargin * 2, height: capsuleHeight + shadowMargin * 2)
    }

    var onRequestHide: (() -> Void)?
    var onRequestOpenSettings: (() -> Void)?
    var onPositionChanged: ((NSPoint) -> Void)?
    var onPositionReset: (() -> Void)?
    var menuTitles: () -> (hide: String, reset: String, settings: String) = {
        ("隐藏悬浮胶囊", "重置到右下角", "打开设置")
    }

    private var positionedOnce = false
    private var isExpanded = false
    private var trackingLeftMouse = false
    private var didDrag = false
    private var dragStartMouse: NSPoint = .zero
    private var dragStartOrigin: NSPoint = .zero
    private let dragThreshold: CGFloat = 3.5

    nonisolated(unsafe) private var globalMoveMonitor: Any?

    init() {
        super.init(
            contentRect: NSRect(origin: .zero, size: Self.panelSize),
            styleMask: [.nonactivatingPanel, .borderless, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        self.isFloatingPanel = true
        self.level = .floating
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = false
        self.isMovableByWindowBackground = false
        self.hidesOnDeactivate = false
        self.ignoresMouseEvents = true
    }

    deinit {
        if let monitor = globalMoveMonitor {
            NSEvent.removeMonitor(monitor)
        }
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    func visiblePillScreenRect(padding: CGFloat = 0) -> NSRect {
        let width = isExpanded ? Self.expandedPillWidth : Self.compactPillWidth
        let maxX = frame.maxX - Self.shadowMargin
        let minY = frame.minY + Self.shadowMargin
        return NSRect(
            x: maxX - width - padding,
            y: minY - padding,
            width: width + padding * 2,
            height: Self.capsuleHeight + padding * 2
        )
    }

    func containsVisiblePillPoint(_ point: NSPoint) -> Bool {
        guard isVisible else { return false }
        return visiblePillScreenRect(padding: 2).contains(point)
    }

    override func sendEvent(_ event: NSEvent) {
        switch event.type {
        case .leftMouseDown:
            let screenPoint = NSEvent.mouseLocation
            guard visiblePillScreenRect(padding: 2).contains(screenPoint) else { return }
            trackingLeftMouse = true
            didDrag = false
            dragStartMouse = screenPoint
            dragStartOrigin = frame.origin
            super.sendEvent(event)

        case .leftMouseDragged:
            guard trackingLeftMouse else {
                super.sendEvent(event)
                return
            }
            let currentMouse = NSEvent.mouseLocation
            let dx = currentMouse.x - dragStartMouse.x
            let dy = currentMouse.y - dragStartMouse.y

            if !didDrag && hypot(dx, dy) >= dragThreshold {
                didDrag = true
                if let cancelEvent = NSEvent.mouseEvent(
                    with: .leftMouseUp,
                    location: NSPoint(x: -10_000, y: -10_000),
                    modifierFlags: event.modifierFlags,
                    timestamp: event.timestamp,
                    windowNumber: self.windowNumber,
                    context: nil,
                    eventNumber: event.eventNumber,
                    clickCount: 1,
                    pressure: 0
                ) {
                    super.sendEvent(cancelEvent)
                }
            }

            if didDrag {
                let candidate = NSPoint(x: dragStartOrigin.x + dx, y: dragStartOrigin.y + dy)
                setFrameOrigin(clampedOrigin(candidate, forSize: frame.size))
            } else {
                super.sendEvent(event)
            }

        case .leftMouseUp:
            let wasDragging = didDrag
            trackingLeftMouse = false
            didDrag = false
            if wasDragging {
                onPositionChanged?(frame.origin)
                return
            }
            super.sendEvent(event)

        case .rightMouseDown:
            guard visiblePillScreenRect(padding: 2).contains(NSEvent.mouseLocation) else { return }
            showContextMenu(with: event)

        default:
            super.sendEvent(event)
        }
    }

    func showPill() {
        if !positionedOnce {
            positionBottomRight()
            positionedOnce = true
        }
        installPassThroughMonitor()
        updateMousePassThrough(for: NSEvent.mouseLocation)
        alphaValue = 0
        orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.18
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.16, 1.0, 0.30, 1.0)
            self.animator().alphaValue = 1.0
        }
    }

    func hidePill() {
        removePassThroughMonitor()
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.13
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.4, 0.0, 1.0, 1.0)
            self.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            Task { @MainActor in
                self?.orderOut(nil)
            }
        })
    }

    func updateExpanded(_ expanded: Bool, animated: Bool = true) {
        isExpanded = expanded
        updateMousePassThrough(for: NSEvent.mouseLocation)
    }

    func positionBottomRight() {
        guard let screen = screenContainingMouse() ?? NSScreen.main ?? NSScreen.screens.first else { return }
        let visible = screen.visibleFrame
        let x = visible.maxX - frame.width - 10
        let y = visible.minY + 10
        setFrameOrigin(NSPoint(x: round(x), y: round(y)))
    }

    func restoreOrigin(_ savedOrigin: NSPoint) {
        positionedOnce = true
        setFrameOrigin(clampedOrigin(savedOrigin, forSize: frame.size))
    }

    private func installPassThroughMonitor() {
        removePassThroughMonitor()
        globalMoveMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved]) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.isVisible else { return }
                self.updateMousePassThrough(for: NSEvent.mouseLocation)
            }
        }
    }

    private func removePassThroughMonitor() {
        if let monitor = globalMoveMonitor {
            NSEvent.removeMonitor(monitor)
            globalMoveMonitor = nil
        }
    }

    private func updateMousePassThrough(for mouse: NSPoint) {
        if trackingLeftMouse {
            ignoresMouseEvents = false
            return
        }
        ignoresMouseEvents = !visiblePillScreenRect(padding: 4).contains(mouse)
    }

    private func screenContainingMouse() -> NSScreen? {
        let mouse = NSEvent.mouseLocation
        return NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) })
    }

    private func clampedOrigin(_ origin: NSPoint, forSize size: NSSize) -> NSPoint {
        let pillWidth = isExpanded ? Self.expandedPillWidth : Self.compactPillWidth
        let pillCenterX = origin.x + size.width - Self.shadowMargin - pillWidth / 2
        let pillCenterY = origin.y + Self.shadowMargin + Self.capsuleHeight / 2
        let center = NSPoint(x: pillCenterX, y: pillCenterY)
        guard let screen = NSScreen.screens.first(where: { NSMouseInRect(center, $0.frame, false) })
                ?? NSScreen.main ?? NSScreen.screens.first else {
            return origin
        }
        let visible = screen.visibleFrame
        let maxX = visible.maxX - size.width + Self.shadowMargin - 8
        let minX = visible.minX - (size.width - Self.shadowMargin - pillWidth) + 8
        let minY = visible.minY - Self.shadowMargin + 8
        let maxY = visible.maxY - size.height + Self.shadowMargin - 8
        return NSPoint(
            x: round(min(max(origin.x, minX), max(minX, maxX))),
            y: round(min(max(origin.y, minY), max(minY, maxY)))
        )
    }

    private func showContextMenu(with event: NSEvent) {
        let titles = menuTitles()
        let menu = NSMenu()

        let resetItem = NSMenuItem(title: titles.reset, action: #selector(handleResetPos), keyEquivalent: "")
        resetItem.target = self
        menu.addItem(resetItem)

        let settingsItem = NSMenuItem(title: titles.settings, action: #selector(handleOpenSettings), keyEquivalent: "")
        settingsItem.target = self
        menu.addItem(settingsItem)

        menu.addItem(.separator())

        let hideItem = NSMenuItem(title: titles.hide, action: #selector(handleHide), keyEquivalent: "")
        hideItem.target = self
        menu.addItem(hideItem)

        let targetView = contentView ?? NSView()
        NSMenu.popUpContextMenu(menu, with: event, for: targetView)
    }

    @objc private func handleHide() { onRequestHide?() }
    @objc private func handleResetPos() {
        positionBottomRight()
        onPositionReset?()
    }
    @objc private func handleOpenSettings() { onRequestOpenSettings?() }
}
