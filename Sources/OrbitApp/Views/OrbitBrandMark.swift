import SwiftUI

struct OrbitBrandMark: View {
    let size: CGFloat
    let isPulsing: Bool
    let palette: OrbitPalette

    init(size: CGFloat = 18, isPulsing: Bool = false, palette: OrbitPalette) {
        self.size = size
        self.isPulsing = isPulsing
        self.palette = palette
    }

    var body: some View {
        ZStack {
            if isPulsing {
                Circle()
                    .fill(palette.orbitIndigo.opacity(0.28))
                    .frame(width: size * 1.15, height: size * 1.15)
                    .blur(radius: 3)
            }

            Ellipse()
                .stroke(palette.orbitGradient, lineWidth: max(1.2, size * 0.085))
                .frame(width: size * 0.96, height: size * 0.42)
                .rotationEffect(.degrees(-24))

            Circle()
                .fill(
                    RadialGradient(
                        colors: [.white.opacity(0.95), palette.orbitIndigo, palette.orbitViolet],
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: size * 0.42
                    )
                )
                .frame(width: size * 0.38, height: size * 0.38)
                .shadow(color: palette.orbitIndigo.opacity(0.45), radius: 2, y: 1)

            if isPulsing {
                Circle()
                    .fill(palette.orbitCyan)
                    .frame(width: size * 0.16, height: size * 0.16)
                    .offset(x: size * 0.34, y: -size * 0.18)
            }
        }
        .frame(width: size, height: size)
    }
}
