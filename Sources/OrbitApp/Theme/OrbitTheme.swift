import SwiftUI
import OrbitCore

struct OrbitPalette {
    let isDark: Bool

    var inkPrimary: Color {
        isDark ? Color(red: 0.96, green: 0.97, blue: 0.99) : Color(red: 0.08, green: 0.09, blue: 0.12)
    }

    var inkSecondary: Color {
        isDark ? Color(red: 0.66, green: 0.69, blue: 0.77) : Color(red: 0.32, green: 0.35, blue: 0.42)
    }

    var inkTertiary: Color {
        isDark ? Color(red: 0.44, green: 0.48, blue: 0.56) : Color(red: 0.53, green: 0.56, blue: 0.62)
    }

    var surfaceRaised: Color {
        isDark ? Color.white.opacity(0.085) : Color.white.opacity(0.72)
    }

    var surfaceCard: Color {
        isDark ? Color.white.opacity(0.055) : Color.white.opacity(0.48)
    }

    var surfaceCardHover: Color {
        isDark ? Color.white.opacity(0.095) : Color.white.opacity(0.70)
    }

    var surfaceSunken: Color {
        isDark ? Color.black.opacity(0.28) : Color.black.opacity(0.045)
    }

    var hairline: Color {
        isDark ? Color.white.opacity(0.11) : Color.black.opacity(0.085)
    }

    var hairlineStrong: Color {
        isDark ? Color.white.opacity(0.18) : Color.black.opacity(0.14)
    }

    // Antigravity signature celestial accent (used with restraint)
    var orbitIndigo: Color { Color(red: 0.36, green: 0.42, blue: 0.98) }
    var orbitViolet: Color { Color(red: 0.55, green: 0.36, blue: 0.96) }
    var orbitCyan: Color {
        isDark ? Color(red: 0.25, green: 0.76, blue: 0.99) : Color(red: 0.04, green: 0.46, blue: 0.85)
    }

    var orbitGradient: LinearGradient {
        LinearGradient(
            colors: [orbitIndigo, orbitViolet, orbitCyan],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var urgent: Color { Color(red: 1.0, green: 0.27, blue: 0.23) }
    var medium: Color { Color(red: 1.0, green: 0.62, blue: 0.04) }
    var low: Color { isDark ? Color(red: 0.39, green: 0.82, blue: 1.0) : Color(red: 0.04, green: 0.52, blue: 1.0) }
    var done: Color { Color(red: 0.19, green: 0.82, blue: 0.35) }

    func priorityColor(_ priority: OrbitPriority) -> Color {
        switch priority {
        case .high: return urgent
        case .medium: return medium
        case .low: return low
        case .none: return inkTertiary.opacity(0.45)
        }
    }

    // Slight inner atmospheric tint over the native Liquid Glass sheet
    var glassOverlayWash: Color {
        isDark ? Color(red: 0.05, green: 0.06, blue: 0.11).opacity(0.32) : Color.white.opacity(0.18)
    }

    var modalBackdrop: Color {
        isDark ? Color.black.opacity(0.48) : Color.black.opacity(0.16)
    }
}

enum OrbitMotion {
    static let snappy = Animation.spring(response: 0.24, dampingFraction: 0.84)
    static let lift = Animation.spring(response: 0.34, dampingFraction: 0.78)
    static let quickFade = Animation.easeOut(duration: 0.15)
}

enum OrbitTypography {
    static func brand(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }

    static func title(_ size: CGFloat = 14) -> Font {
        .system(size: size, weight: .medium, design: .default)
    }

    static func body(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .regular, design: .default)
    }

    static func caption(_ size: CGFloat = 11) -> Font {
        .system(size: size, weight: .medium, design: .default)
    }

    static func mono(_ size: CGFloat = 12, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}
