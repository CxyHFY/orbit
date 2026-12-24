import AppKit
import SwiftUI
import OrbitCore

@MainActor
final class LiquidGlassHost {
    let containerView: NSView
    private let contentWrapper: NSView
    private var glassBackingView: NSView
    private let isNativeGlass: Bool
    private let hostingView: NSView

    init<Content: View>(
        frame: NSRect,
        cornerRadius: CGFloat,
        useRegularStyle: Bool,
        interactive: Bool,
        rootView: Content
    ) {
        let container = NSView(frame: frame)
        container.wantsLayer = true
        container.layer?.backgroundColor = NSColor.clear.cgColor

        let hosting = NSHostingView(rootView: rootView)
        hosting.sizingOptions = [] // Prevent SwiftUI sizing loop from fighting NSPanel bounds
        hosting.frame = container.bounds
        hosting.autoresizingMask = [.width, .height]

        let wrapper = NSView(frame: container.bounds)
        wrapper.autoresizingMask = [.width, .height]
        wrapper.addSubview(hosting)

        let backing: NSView
        let nativeGlass: Bool
        // Runtime lookup keeps builds compatible with macOS 15 / Xcode 16 SDK while using real Liquid Glass on macOS 26+.
        if #available(macOS 26.0, *),
           let glassClass = NSClassFromString("NSGlassEffectView") as? NSView.Type {
            let glass = glassClass.init(frame: container.bounds)
            glass.autoresizingMask = [.width, .height]
            if glass.responds(to: NSSelectorFromString("setCornerRadius:")) {
                glass.setValue(cornerRadius, forKey: "cornerRadius")
            }
            if glass.responds(to: NSSelectorFromString("setStyle:")) {
                // NSGlassEffectViewStyleRegular = 0, NSGlassEffectViewStyleClear = 1
                glass.setValue(useRegularStyle ? 0 : 1, forKey: "style")
            }
            if #available(macOS 27.0, *),
               glass.responds(to: NSSelectorFromString("setEffectIsInteractive:")) {
                glass.setValue(interactive, forKey: "effectIsInteractive")
            }
            if glass.responds(to: NSSelectorFromString("setContentView:")) {
                glass.setValue(wrapper, forKey: "contentView")
            } else {
                glass.addSubview(wrapper)
            }
            backing = glass
            nativeGlass = true
        } else {
            let visual = NSVisualEffectView(frame: container.bounds)
            visual.autoresizingMask = [.width, .height]
            visual.material = .hudWindow
            visual.blendingMode = .behindWindow
            visual.state = .active
            visual.wantsLayer = true
            visual.layer?.cornerRadius = cornerRadius
            visual.layer?.cornerCurve = .continuous
            visual.layer?.masksToBounds = true
            visual.layer?.borderWidth = 0.75
            visual.layer?.borderColor = NSColor.white.withAlphaComponent(0.18).cgColor
            visual.addSubview(wrapper)
            backing = visual
            nativeGlass = false
        }

        container.addSubview(backing)

        self.containerView = container
        self.contentWrapper = wrapper
        self.glassBackingView = backing
        self.isNativeGlass = nativeGlass
        self.hostingView = hosting
    }

    func updateStyle(useRegularStyle: Bool) {
        if isNativeGlass, glassBackingView.responds(to: NSSelectorFromString("setStyle:")) {
            glassBackingView.setValue(useRegularStyle ? 0 : 1, forKey: "style")
        }
    }

    func applyAppearance(_ mode: AppearanceMode) {
        switch mode {
        case .system:
            containerView.appearance = nil
        case .light:
            containerView.appearance = NSAppearance(named: .aqua)
        case .dark:
            containerView.appearance = NSAppearance(named: .darkAqua)
        }
    }
}
