import SwiftUI
import OrbitCore

struct FocusHeroCard: View {
    @Bindable var vm: OrbitViewModel
    let item: OrbitItem
    let palette: OrbitPalette

    @State private var isRingHovered = false
    @State private var isModeHovered = false
    @State private var isTitleHovered = false

    var body: some View {
        let session = vm.snapshot.focusSession
        HStack(spacing: 13) {
            // Orbital progress ring button
            Button {
                vm.toggleFocusRunning()
            } label: {
                ZStack {
                    Circle()
                        .fill(isRingHovered ? palette.surfaceSunken : Color.clear)
                        .frame(width: 36, height: 36)
                    Circle()
                        .stroke(palette.hairlineStrong, lineWidth: 2.5)
                        .frame(width: 34, height: 34)
                    Circle()
                        .trim(from: 0, to: max(0.03, session.progress))
                        .stroke(palette.orbitGradient, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 34, height: 34)
                    Image(systemName: session.isRunning ? "pause.fill" : "play.fill")
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundStyle(session.isRunning ? palette.orbitCyan : palette.inkPrimary)
                        .offset(x: session.isRunning ? 0 : 0.8)
                }
                .scaleEffect(isRingHovered ? 1.04 : 1.0)
                .contentShape(Circle())
            }
            .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.94))
            .onHover { isRingHovered = $0 }
            .help(session.isRunning ? vm.s.tipPauseTimer : vm.s.tipStartTimer)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(session.isRunning ? vm.s.heroInOrbit : vm.s.heroOnDeck)
                        .font(.system(size: 9.5, weight: .bold))
                        .tracking(0.8)
                        .foregroundStyle(palette.orbitGradient)

                    if let pTag = item.priority.shortTag {
                        Text(pTag)
                            .font(.system(size: 9.5, weight: .bold))
                            .foregroundStyle(palette.priorityColor(item.priority))
                    }

                    if let badge = item.context?.displayBadge {
                        Text(badge)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(palette.inkTertiary)
                            .lineLimit(1)
                    }
                }

                Text(item.title)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(isTitleHovered ? palette.orbitCyan : palette.inkPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .onHover { isTitleHovered = $0 }
            .onTapGesture { vm.editingItem = item }
            .help(vm.s.actionEdit)

            // Tabular live clock + hoverable mode pill
            VStack(alignment: .trailing, spacing: 2) {
                Text(session.formattedClock)
                    .font(OrbitTypography.mono(17, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(session.isRunning ? palette.inkPrimary : palette.inkSecondary)

                Button {
                    vm.toggleFocusMode()
                } label: {
                    Text(session.mode == .pomodoro ? vm.s.heroTimerMinutes(vm.snapshot.settings.pomodoroMinutes) : vm.s.heroOpenFlow)
                        .font(.system(size: 9.5, weight: .medium))
                        .foregroundStyle(isModeHovered ? palette.inkPrimary : palette.inkTertiary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1.5)
                        .background(
                            isModeHovered ? palette.surfaceSunken : Color.clear,
                            in: Capsule()
                        )
                        .contentShape(Capsule())
                }
                .buttonStyle(OrbitPressableButtonStyle())
                .onHover { isModeHovered = $0 }
                .help(vm.s.tipSwitchFocusMode)
            }

            HStack(spacing: 4) {
                OrbitIconButton(
                    icon: "arrow.counterclockwise",
                    palette: palette,
                    size: 28,
                    iconSize: 11,
                    cornerRadius: 14,
                    tooltip: vm.s.tipResetTimer
                ) {
                    vm.resetFocusTimer()
                }
                .opacity(session.elapsedSeconds > 0 ? 1 : 0.45)

                OrbitIconButton(
                    icon: "checkmark",
                    palette: palette,
                    size: 28,
                    iconSize: 11.5,
                    cornerRadius: 14,
                    tint: palette.done,
                    persistentFill: palette.done.opacity(palette.isDark ? 0.16 : 0.12),
                    tooltip: vm.s.tipCompleteTask
                ) {
                    vm.completeActiveFocusItem()
                }
            }
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(palette.surfaceRaised)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(
                    session.isRunning ? AnyShapeStyle(palette.orbitGradient.opacity(0.65)) : AnyShapeStyle(palette.hairline),
                    lineWidth: session.isRunning ? 1.0 : 0.7
                )
        )
    }
}
