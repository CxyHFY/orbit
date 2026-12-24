import SwiftUI
import OrbitCore

struct DailyLogView: View {
    @Bindable var vm: OrbitViewModel
    let palette: OrbitPalette

    @State private var isStandupHovered = false

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            // Today metrics + Standup action
            HStack(spacing: 10) {
                statTile(label: vm.s.statDoneToday, value: "\(vm.completedTodayCount)", tint: palette.done)
                statTile(label: vm.s.statFocusTime, value: StandupFormatter.formatDuration(vm.focusSecondsToday), tint: palette.orbitCyan)
                statTile(label: vm.s.statOpenQueue, value: "\(vm.openTodayCount)", tint: palette.orbitIndigo)

                Button {
                    vm.copyStandupToPasteboard()
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: "doc.on.clipboard")
                            .font(.system(size: 13, weight: .semibold))
                        Text(vm.s.actionCopyStandup)
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .frame(width: 96)
                    .frame(maxHeight: .infinity)
                    .background(palette.orbitGradient, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .brightness(isStandupHovered ? 0.06 : 0)
                    .contentShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                }
                .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.96))
                .onHover { isStandupHovered = $0 }
                .help(vm.s.tipCopyStandup)
            }
            .frame(height: 56)

            // Grouped archive log
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    if vm.completedTasksGroupedByDay.isEmpty {
                        VStack(spacing: 6) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 20, weight: .light))
                                .foregroundStyle(palette.inkTertiary)
                            Text(vm.s.emptyLogTitle)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(palette.inkSecondary)
                            Text(vm.s.emptyLogSubtitle)
                                .font(.system(size: 11.5))
                                .foregroundStyle(palette.inkTertiary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 32)
                    } else {
                        ForEach(vm.completedTasksGroupedByDay, id: \.date) { group in
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text(group.dayLabel.uppercased())
                                        .font(.system(size: 10.5, weight: .semibold))
                                        .tracking(0.8)
                                        .foregroundStyle(palette.inkTertiary)
                                    Text("\(group.items.count)")
                                        .font(OrbitTypography.mono(10))
                                        .monospacedDigit()
                                        .foregroundStyle(palette.inkTertiary.opacity(0.8))
                                    Spacer()
                                }
                                .padding(.horizontal, 6)

                                ForEach(group.items) { item in
                                    CompletedTaskRow(vm: vm, item: item, palette: palette)
                                }
                            }
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private func statTile(label: String, value: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.system(size: 9, weight: .bold))
                .tracking(0.6)
                .foregroundStyle(palette.inkTertiary)
            Text(value)
                .font(OrbitTypography.mono(17, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(tint)
        }
        .padding(.horizontal, 11)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(palette.surfaceCard, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(palette.hairline, lineWidth: 0.6)
        )
    }
}

private struct CompletedTaskRow: View {
    @Bindable var vm: OrbitViewModel
    let item: OrbitItem
    let palette: OrbitPalette

    @State private var isHovered = false

    var body: some View {
        HStack(spacing: 8) {
            Button {
                vm.toggleComplete(item)
            } label: {
                ZStack {
                    Color.clear.frame(width: 24, height: 24)
                    Image(systemName: isHovered ? "arrow.uturn.backward.circle.fill" : "checkmark.circle.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(isHovered ? palette.orbitCyan : palette.done.opacity(0.85))
                }
                .contentShape(Circle())
            }
            .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.9))
            .help(vm.s.tipRestoreTask)

            Text(item.title)
                .font(.system(size: 12.5))
                .foregroundStyle(palette.inkSecondary)
                .strikethrough(true, color: palette.inkTertiary.opacity(0.6))
                .lineLimit(1)

            Spacer(minLength: 6)

            if item.focusSeconds > 0 {
                Text(item.formattedFocusDuration)
                    .font(OrbitTypography.mono(10.5))
                    .monospacedDigit()
                    .foregroundStyle(palette.inkTertiary)
            }

            if let badge = item.context?.displayBadge {
                Text(badge)
                    .font(.system(size: 10))
                    .foregroundStyle(palette.inkTertiary)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            isHovered ? palette.surfaceCardHover : palette.surfaceCard,
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .onHover { isHovered = $0 }
    }
}
