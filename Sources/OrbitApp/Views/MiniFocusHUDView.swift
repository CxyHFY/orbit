import AppKit
import SwiftUI
import OrbitCore

struct MiniFocusHUDView: View {
    @Bindable var vm: OrbitViewModel
    let onToggleMainHUD: () -> Void
    let onOpenScratchpad: () -> Void
    let onQuickCaptureClipboard: () -> Void
    let onToggleFocus: () -> Void

    @Environment(\.colorScheme) private var systemColorScheme

    private var effectiveIsDark: Bool {
        switch vm.snapshot.settings.appearance {
        case .system: return systemColorScheme == .dark
        case .light: return false
        case .dark: return true
        }
    }

    private var palette: OrbitPalette {
        OrbitPalette(isDark: effectiveIsDark)
    }

    private var isFocusing: Bool {
        vm.snapshot.focusSession.isRunning
    }

    var body: some View {
        let pillWidth = isFocusing ? MiniFocusHUDPanel.expandedPillWidth : MiniFocusHUDPanel.compactPillWidth

        ZStack {
            Capsule()
                .fill(Color.clear)
                .background(CapsuleVisualEffect(isDark: effectiveIsDark).clipShape(Capsule()))
                .overlay(
                    Capsule()
                        .fill(
                            effectiveIsDark
                                ? Color(red: 0.11, green: 0.12, blue: 0.16).opacity(0.84)
                                : Color.white.opacity(0.86)
                        )
                )
                .overlay(
                    Capsule()
                        .strokeBorder(
                            LinearGradient(
                                colors: effectiveIsDark
                                    ? [Color.white.opacity(0.24), Color.white.opacity(0.08)]
                                    : [Color.white.opacity(0.95), Color.black.opacity(0.11)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 0.75
                        )
                )
                .shadow(
                    color: Color.black.opacity(effectiveIsDark ? 0.36 : 0.11),
                    radius: effectiveIsDark ? 14 : 11,
                    x: 0,
                    y: 5
                )
                .shadow(
                    color: Color.black.opacity(effectiveIsDark ? 0.18 : 0.05),
                    radius: 2.5,
                    x: 0,
                    y: 1
                )

            if isFocusing {
                expandedFocusContent
            } else {
                compactActionContent
            }
        }
        .frame(width: pillWidth, height: MiniFocusHUDPanel.capsuleHeight)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
        .padding(.trailing, MiniFocusHUDPanel.shadowMargin)
        .animation(.spring(response: 0.36, dampingFraction: 0.80), value: isFocusing)
    }

    // MARK: - Idle Jewel Capsule (Codex-inspired multipurpose quick bar)

    private var compactActionContent: some View {
        HStack(spacing: 0) {
            CapsuleIconSlot(tooltip: vm.s.capsuleTipOpen, isDark: effectiveIsDark, action: onToggleMainHUD) {
                ZStack(alignment: .topTrailing) {
                    OrbitBrandMark(size: 16, isPulsing: false, palette: palette)
                    if vm.openTodayCount > 0 {
                        Circle()
                            .fill(palette.orbitCyan)
                            .frame(width: 5.5, height: 5.5)
                            .offset(x: 3.5, y: -2.5)
                    }
                }
            }

            divider

            CapsuleIconSlot(tooltip: vm.s.capsuleTipScratch, isDark: effectiveIsDark, action: onOpenScratchpad) {
                Image(systemName: "square.and.pencil")
                    .font(.system(size: 13.5, weight: .regular))
                    .foregroundStyle(effectiveIsDark ? Color.white.opacity(0.88) : Color(white: 0.18))
            }

            divider

            CapsuleIconSlot(tooltip: vm.s.capsuleTipClipboard, isDark: effectiveIsDark, action: onQuickCaptureClipboard) {
                Image(systemName: vm.capsuleClipboardJustCaptured ? "checkmark" : "clipboard")
                    .font(.system(size: 13, weight: vm.capsuleClipboardJustCaptured ? .bold : .regular))
                    .foregroundStyle(
                        vm.capsuleClipboardJustCaptured
                            ? palette.done
                            : (effectiveIsDark ? Color.white.opacity(0.88) : Color(white: 0.18))
                    )
                    .scaleEffect(vm.capsuleClipboardJustCaptured ? 1.1 : 1.0)
            }

            divider

            CapsuleIconSlot(tooltip: vm.s.capsuleTipFocus, isDark: effectiveIsDark, action: onToggleFocus) {
                Image(systemName: "play.fill")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(effectiveIsDark ? Color.white.opacity(0.88) : Color(white: 0.18))
                    .offset(x: 0.8)
            }
        }
        .padding(.horizontal, 6)
    }

    // MARK: - Expanded Active Focus Capsule

    private var expandedFocusContent: some View {
        let session = vm.snapshot.focusSession
        let item = vm.activeFocusItem

        return HStack(spacing: 6) {
            // Ring pause button
            Button(action: onToggleFocus) {
                ZStack {
                    Circle()
                        .stroke(palette.hairlineStrong, lineWidth: 2)
                        .frame(width: 24, height: 24)
                    Circle()
                        .trim(from: 0, to: max(0.04, session.progress))
                        .stroke(palette.orbitGradient, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 24, height: 24)
                    Image(systemName: "pause.fill")
                        .font(.system(size: 8.5, weight: .bold))
                        .foregroundStyle(palette.orbitCyan)
                }
                .frame(width: 28, height: 28)
                .contentShape(Circle())
            }
            .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.92))
            .help(vm.s.tipPauseTimer)

            Button(action: onToggleMainHUD) {
                HStack(spacing: 6) {
                    Text(item?.title ?? vm.s.statusBarFallbackFocus)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(palette.inkPrimary)
                        .lineLimit(1)
                    Spacer(minLength: 2)
                    Text(session.compactClock)
                        .font(OrbitTypography.mono(11.5, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(palette.orbitCyan)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if item != nil {
                OrbitIconButton(
                    icon: "checkmark",
                    palette: palette,
                    size: 24,
                    iconSize: 10,
                    cornerRadius: 12,
                    tint: palette.done,
                    persistentFill: palette.done.opacity(0.14),
                    tooltip: vm.s.tipCompleteTask
                ) {
                    vm.completeActiveFocusItem()
                }
            }

            divider

            CapsuleIconSlot(tooltip: vm.s.capsuleTipClipboard, isDark: effectiveIsDark, width: 28, height: 28, action: onQuickCaptureClipboard) {
                Image(systemName: vm.capsuleClipboardJustCaptured ? "checkmark" : "clipboard")
                    .font(.system(size: 12, weight: vm.capsuleClipboardJustCaptured ? .bold : .regular))
                    .foregroundStyle(
                        vm.capsuleClipboardJustCaptured
                            ? palette.done
                            : (effectiveIsDark ? Color.white.opacity(0.84) : Color(white: 0.22))
                    )
            }

            CapsuleIconSlot(tooltip: vm.s.capsuleTipScratch, isDark: effectiveIsDark, width: 28, height: 28, action: onOpenScratchpad) {
                Image(systemName: "square.and.pencil")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(effectiveIsDark ? Color.white.opacity(0.84) : Color(white: 0.22))
            }
        }
        .padding(.leading, 8)
        .padding(.trailing, 7)
    }

    private var divider: some View {
        Rectangle()
            .fill(effectiveIsDark ? Color.white.opacity(0.13) : Color.black.opacity(0.10))
            .frame(width: 0.75, height: 16)
            .padding(.horizontal, 1)
    }
}

private struct CapsuleIconSlot<Content: View>: View {
    let tooltip: String
    let isDark: Bool
    var width: CGFloat = 36
    var height: CGFloat = 30
    let action: () -> Void
    @ViewBuilder let content: () -> Content

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            ZStack {
                Capsule()
                    .fill(
                        isHovered
                            ? (isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.06))
                            : Color.clear
                    )
                content()
            }
            .frame(width: width, height: height)
            .contentShape(Capsule())
        }
        .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.92))
        .onHover { isHovered = $0 }
        .help(tooltip)
    }
}

private struct CapsuleVisualEffect: NSViewRepresentable {
    let isDark: Bool

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .popover
        view.blendingMode = .behindWindow
        view.state = .active
        view.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) {
        view.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
    }
}
