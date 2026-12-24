import AppKit

@MainActor
final class OrbitFloatingPanel: NSPanel {
    var onEscape: (() -> Void)?
    var shouldDismissOnClickOutside: () -> Bool = { true }
    var shouldIgnoreClickAt: ((NSPoint) -> Bool)?
    var onDismissRequested: (() -> Void)?

    nonisolated(unsafe) private var globalClickMonitor: Any?
    private var hasUserDragged = false
    private var lastDisplayID: CGDirectDisplayID?
    private var isAnimatingOut = false

    init(size: NSSize) {
        let initialRect = NSRect(origin: .zero, size: size)
        super.init(
            contentRect: initialRect,
            styleMask: [.nonactivatingPanel, .borderless, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        self.isFloatingPanel = true
        self.level = .floating
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle, .transient]
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = true
        self.isMovableByWindowBackground = true
        self.hidesOnDeactivate = false
        self.animationBehavior = .none

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleWindowDidMove),
            name: NSWindow.didMoveNotification,
            object: self
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        if let monitor = globalClickMonitor {
            NSEvent.removeMonitor(monitor)
        }
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func cancelOperation(_ sender: Any?) {
        onEscape?()
    }

    @objc private func handleWindowDidMove() {
        if isVisible && !isAnimatingOut {
            hasUserDragged = true
        }
    }

    func showAnimated(onScreenWithMouse: Bool = true) {
        isAnimatingOut = false
        let targetOrigin = resolveTargetOrigin(preferMouseScreen: onScreenWithMouse)
        let startOrigin = NSPoint(x: targetOrigin.x, y: targetOrigin.y - 12)

        setFrameOrigin(startOrigin)
        alphaValue = 0
        makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.21
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.16, 1.0, 0.30, 1.0)
            self.animator().setFrameOrigin(targetOrigin)
            self.animator().alphaValue = 1.0
        }

        installClickOutsideMonitor()
    }

    func hideAnimated(completion: (@MainActor @Sendable () -> Void)? = nil) {
        removeClickOutsideMonitor()
        guard isVisible, !isAnimatingOut else {
            completion?()
            return
        }
        isAnimatingOut = true
        let endOrigin = NSPoint(x: frame.origin.x, y: frame.origin.y + 8)
        let restoredOrigin = frame.origin

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.13
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.4, 0.0, 1.0, 1.0)
            self.animator().setFrameOrigin(endOrigin)
            self.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            Task { @MainActor in
                guard let self else { return }
                self.orderOut(nil)
                self.setFrameOrigin(restoredOrigin)
                self.isAnimatingOut = false
                completion?()
            }
        })
    }

    func resetPosition() {
        hasUserDragged = false
    }

    private func resolveTargetOrigin(preferMouseScreen: Bool) -> NSPoint {
        let mouse = NSEvent.mouseLocation
        let targetScreen = (preferMouseScreen
            ? NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) })
            : nil) ?? NSScreen.main ?? NSScreen.screens.first

        guard let screen = targetScreen else {
            return frame.origin
        }

        let displayID = (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value
        let visible = screen.visibleFrame
        let size = frame.size

        if hasUserDragged, displayID == lastDisplayID {
            // Clamp gently within visible screen bounds
            let clampedX = min(max(frame.origin.x, visible.minX + 12), visible.maxX - size.width - 12)
            let clampedY = min(max(frame.origin.y, visible.minY + 12), visible.maxY - size.height - 12)
            return NSPoint(x: clampedX, y: clampedY)
        }

        lastDisplayID = displayID
        hasUserDragged = false
        let x = visible.midX - size.width / 2
        // Spotlight / Antigravity upper-third buoyant placement
        let y = visible.maxY - size.height - max(52, (visible.height - size.height) * 0.24)
        return NSPoint(x: round(x), y: round(y))
    }

    private func installClickOutsideMonitor() {
        removeClickOutsideMonitor()
        globalClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.isVisible, self.shouldDismissOnClickOutside() else { return }
                let clickLocation = NSEvent.mouseLocation
                if self.shouldIgnoreClickAt?(clickLocation) == true {
                    return
                }
                if !self.frame.contains(clickLocation) {
                    self.onDismissRequested?()
                }
            }
        }
    }

    private func removeClickOutsideMonitor() {
        if let monitor = globalClickMonitor {
            NSEvent.removeMonitor(monitor)
            globalClickMonitor = nil
        }
    }
}
