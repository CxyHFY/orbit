import SwiftUI

struct OrbitPressableButtonStyle: ButtonStyle {
    var pressedScale: CGFloat = 0.96
    var pressedOpacity: Double = 0.86

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressedScale : 1.0)
            .opacity(configuration.isPressed ? pressedOpacity : 1.0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct OrbitIconButton: View {
    let icon: String
    let palette: OrbitPalette
    var size: CGFloat = 26
    var iconSize: CGFloat = 11.5
    var cornerRadius: CGFloat = 7
    var tint: Color? = nil
    var highlighted: Bool = false
    var persistentFill: Color? = nil
    var tooltip: String = ""
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(backgroundColor)
                    .frame(width: size, height: size)

                Image(systemName: icon)
                    .font(.system(size: iconSize, weight: .medium))
                    .foregroundStyle(foregroundColor)
            }
            .frame(width: size, height: size)
            .contentShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
        .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.92))
        .onHover { isHovered = $0 }
        .help(tooltip)
    }

    private var foregroundColor: Color {
        if let tint { return tint }
        if highlighted { return palette.orbitCyan }
        return isHovered ? palette.inkPrimary : palette.inkSecondary
    }

    private var backgroundColor: Color {
        if highlighted {
            return palette.orbitCyan.opacity(isHovered ? 0.24 : 0.16)
        }
        if isHovered {
            return palette.isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.075)
        }
        return persistentFill ?? Color.clear
    }
}

struct OrbitPillButton: View {
    let title: String
    var icon: String? = nil
    let palette: OrbitPalette
    var tint: Color? = nil
    var filledGradient: Bool = false
    var tooltip: String = ""
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 10, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 11, weight: filledGradient ? .semibold : .medium))
            }
            .foregroundStyle(filledGradient ? .white : (tint ?? (isHovered ? palette.inkPrimary : palette.inkSecondary)))
            .padding(.horizontal, 9.5)
            .padding(.vertical, 4.5)
            .background(backgroundShape, in: Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(filledGradient ? Color.clear : palette.hairline.opacity(isHovered ? 1.0 : 0.5), lineWidth: 0.6)
            )
            .brightness(filledGradient && isHovered ? 0.05 : 0)
            .contentShape(Capsule())
        }
        .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.96))
        .onHover { isHovered = $0 }
        .help(tooltip)
    }

    private var backgroundShape: AnyShapeStyle {
        if filledGradient {
            return AnyShapeStyle(palette.orbitGradient)
        }
        if let tint {
            return AnyShapeStyle(tint.opacity(isHovered ? 0.22 : 0.13))
        }
        return AnyShapeStyle(isHovered ? palette.surfaceCardHover : palette.surfaceSunken)
    }
}
