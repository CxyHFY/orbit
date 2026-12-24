import SwiftUI
import OrbitCore

struct FocusListView: View {
    @Bindable var vm: OrbitViewModel
    let palette: OrbitPalette

    @State private var showFloatSection = true
    @State private var isFloatHeaderHovered = false

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                // Today section
                VStack(alignment: .leading, spacing: 5) {
                    sectionHeader(title: vm.s.sectionToday, count: vm.todayTasks.count, trailing: nil, hovered: false)

                    if vm.todayTasks.isEmpty {
                        emptyState(
                            icon: "checkmark.circle",
                            title: vm.s.emptyTodayTitle,
                            subtitle: vm.s.emptyTodaySubtitle
                        )
                    } else {
                        ForEach(vm.todayTasks) { item in
                            TaskRowView(
                                vm: vm,
                                item: item,
                                isActiveFocus: vm.snapshot.focusSession.activeItemID == item.id,
                                palette: palette
                            )
                        }
                    }
                }

                // Float (Backlog) section
                if !vm.floatTasks.isEmpty {
                    VStack(alignment: .leading, spacing: 5) {
                        Button {
                            withAnimation(OrbitMotion.snappy) {
                                showFloatSection.toggle()
                            }
                        } label: {
                            sectionHeader(
                                title: vm.s.sectionFloat,
                                count: vm.floatTasks.count,
                                trailing: showFloatSection ? "chevron.down" : "chevron.right",
                                hovered: isFloatHeaderHovered
                            )
                            .frame(maxWidth: .infinity)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.99))
                        .onHover { isFloatHeaderHovered = $0 }

                        if showFloatSection {
                            ForEach(vm.floatTasks) { item in
                                TaskRowView(
                                    vm: vm,
                                    item: item,
                                    isActiveFocus: false,
                                    palette: palette
                                )
                            }
                        }
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func sectionHeader(title: String, count: Int, trailing: String?, hovered: Bool) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.system(size: 10.5, weight: .semibold))
                .tracking(0.8)
                .foregroundStyle(hovered ? palette.inkPrimary : palette.inkTertiary)
            Text("\(count)")
                .font(OrbitTypography.mono(10, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(palette.inkTertiary.opacity(0.85))
            Spacer()
            if let trailing {
                Image(systemName: trailing)
                    .font(.system(size: 9.5, weight: .semibold))
                    .foregroundStyle(hovered ? palette.inkPrimary : palette.inkTertiary)
            }
        }
        .padding(.horizontal, 7)
        .padding(.vertical, trailing == nil ? 2 : 4)
        .background(
            hovered ? palette.surfaceSunken.opacity(0.8) : Color.clear,
            in: RoundedRectangle(cornerRadius: 6, style: .continuous)
        )
    }

    private func emptyState(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .light))
                .foregroundStyle(palette.inkTertiary)
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(palette.inkSecondary)
            Text(subtitle)
                .font(.system(size: 11.5))
                .foregroundStyle(palette.inkTertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(palette.surfaceCard.opacity(0.5))
        )
    }
}

private struct TaskRowView: View {
    @Bindable var vm: OrbitViewModel
    let item: OrbitItem
    let isActiveFocus: Bool
    let palette: OrbitPalette

    @State private var isHovered = false
    @State private var isCheckboxHovered = false

    private var isExpanded: Bool {
        vm.expandedItemID == item.id
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 8) {
                // Generous 24×24 tactile checkbox hit target
                Button {
                    withAnimation(OrbitMotion.snappy) {
                        vm.toggleComplete(item)
                    }
                } label: {
                    ZStack {
                        Color.clear.frame(width: 24, height: 24)
                        Circle()
                            .stroke(
                                item.priority == .none ? (isCheckboxHovered ? palette.done : palette.inkTertiary.opacity(0.55)) : palette.priorityColor(item.priority),
                                lineWidth: 1.6
                            )
                            .frame(width: 16, height: 16)
                        if isCheckboxHovered {
                            Circle()
                                .fill(palette.done.opacity(0.18))
                                .frame(width: 16, height: 16)
                            Image(systemName: "checkmark")
                                .font(.system(size: 8.5, weight: .bold))
                                .foregroundStyle(palette.done)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.9))
                .onHover { isCheckboxHovered = $0 }
                .help(vm.s.tipCompleteTask)

                VStack(alignment: .leading, spacing: 2.5) {
                    HStack(spacing: 6) {
                        Text(item.title)
                            .font(.system(size: 13, weight: isActiveFocus ? .semibold : .regular))
                            .foregroundStyle(palette.inkPrimary)
                            .lineLimit(1)

                        if item.isRolledOver {
                            Text(vm.s.badgeRollover)
                                .font(.system(size: 9.5, weight: .semibold))
                                .foregroundStyle(palette.medium)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(palette.medium.opacity(0.14), in: Capsule())
                        }

                        if let due = item.dueDate {
                            let info = vm.s.formatDueDate(due)
                            if !(item.isRolledOver && info.isToday) {
                                let dueTint = info.isOverdue ? palette.urgent : (info.isToday ? palette.orbitIndigo : palette.medium)
                                HStack(spacing: 2.5) {
                                    Image(systemName: "calendar")
                                        .font(.system(size: 8.5, weight: .semibold))
                                    Text(info.label)
                                        .font(.system(size: 9.5, weight: .semibold))
                                }
                                .foregroundStyle(dueTint)
                                .padding(.horizontal, 5.5)
                                .padding(.vertical, 1.5)
                                .background(dueTint.opacity(palette.isDark ? 0.18 : 0.12), in: Capsule())
                            }
                        }
                    }

                    if !item.tags.isEmpty || item.context?.displayBadge != nil || item.focusSeconds > 0 {
                        HStack(spacing: 6) {
                            ForEach(item.tags.prefix(3), id: \.self) { tag in
                                Text("#\(tag)")
                                    .font(.system(size: 10.5, weight: .medium))
                                    .foregroundStyle(palette.orbitCyan.opacity(0.9))
                            }
                            if let badge = item.context?.displayBadge {
                                HStack(spacing: 2.5) {
                                    Image(systemName: "link")
                                        .font(.system(size: 8.5))
                                    Text(badge)
                                        .lineLimit(1)
                                }
                                .font(.system(size: 10.5))
                                .foregroundStyle(palette.inkTertiary)
                            }
                            if item.focusSeconds > 0 {
                                Text(item.formattedFocusDuration)
                                    .font(OrbitTypography.mono(10))
                                    .monospacedDigit()
                                    .foregroundStyle(palette.inkTertiary)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture {
                    if !item.body.isEmpty {
                        withAnimation(OrbitMotion.snappy) {
                            vm.expandedItemID = isExpanded ? nil : item.id
                        }
                    } else {
                        vm.editingItem = item
                    }
                }

                if isHovered {
                    HStack(spacing: 2) {
                        OrbitIconButton(icon: "scope", palette: palette, size: 25, iconSize: 11, tooltip: vm.s.actionFocusThis) {
                            vm.activateFocus(for: item.id, autoStart: true)
                        }
                        if item.bucket == .float {
                            OrbitIconButton(icon: "arrow.up.circle", palette: palette, size: 25, iconSize: 11, tooltip: vm.s.actionMoveToday) {
                                vm.promoteToToday(item)
                            }
                        } else if !isActiveFocus {
                            OrbitIconButton(icon: "tray.and.arrow.down", palette: palette, size: 25, iconSize: 11, tooltip: vm.s.actionMoveFloat) {
                                vm.demoteToFloat(item)
                            }
                        }
                        OrbitIconButton(icon: "pencil", palette: palette, size: 25, iconSize: 11, tooltip: vm.s.actionEdit) {
                            vm.editingItem = item
                        }
                        OrbitIconButton(icon: "trash", palette: palette, size: 25, iconSize: 11, tint: palette.urgent.opacity(0.9), tooltip: vm.s.actionDelete) {
                            vm.deleteItem(item)
                        }
                    }
                } else if isActiveFocus {
                    Circle()
                        .fill(palette.orbitGradient)
                        .frame(width: 6.5, height: 6.5)
                        .padding(.trailing, 4)
                } else if !item.body.isEmpty {
                    Image(systemName: isExpanded ? "chevron.up" : "text.alignleft")
                        .font(.system(size: 10))
                        .foregroundStyle(palette.inkTertiary.opacity(0.65))
                        .padding(.trailing, 4)
                }
            }

            if isExpanded && !item.body.isEmpty {
                Text(item.body)
                    .font(OrbitTypography.mono(11.5))
                    .foregroundStyle(palette.inkSecondary)
                    .textSelection(.enabled)
                    .padding(9)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .padding(.leading, 32)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(isHovered ? palette.surfaceCardHover : (isActiveFocus ? palette.surfaceCard.opacity(0.85) : palette.surfaceCard))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(isActiveFocus ? palette.orbitIndigo.opacity(0.32) : palette.hairline.opacity(isHovered ? 1 : 0.6), lineWidth: 0.6)
        )
        .onHover { isHovered = $0 }
    }
}
