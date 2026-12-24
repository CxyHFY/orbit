import SwiftUI
import OrbitCore

struct StreamView: View {
    @Bindable var vm: OrbitViewModel
    let palette: OrbitPalette
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            // Search & filter bar
            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 11.5))
                        .foregroundStyle(isSearchFocused ? palette.orbitCyan : palette.inkTertiary)
                    TextField(vm.s.streamFilterPlaceholder, text: $vm.searchQuery)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))
                        .foregroundStyle(palette.inkPrimary)
                        .focused($isSearchFocused)
                    if !vm.searchQuery.isEmpty {
                        OrbitIconButton(icon: "xmark.circle.fill", palette: palette, size: 20, iconSize: 11, cornerRadius: 10) {
                            vm.searchQuery = ""
                        }
                    }
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 5.5)
                .background(palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(isSearchFocused ? palette.orbitCyan.opacity(0.55) : Color.clear, lineWidth: 0.7)
                )
                .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .onTapGesture { isSearchFocused = true }

                if vm.selectedTagFilter != nil || vm.selectedContextFilter != nil {
                    OrbitPillButton(title: vm.s.actionClear, palette: palette, tint: palette.orbitCyan) {
                        vm.selectedTagFilter = nil
                        vm.selectedContextFilter = nil
                    }
                }
            }

            if !vm.availableStreamTags.isEmpty || !vm.availableStreamContexts.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        ForEach(vm.availableStreamContexts, id: \.self) { ctx in
                            StreamFilterPill(
                                label: ctx,
                                icon: "link",
                                active: vm.selectedContextFilter == ctx,
                                palette: palette
                            ) {
                                vm.selectedContextFilter = (vm.selectedContextFilter == ctx) ? nil : ctx
                            }
                        }
                        ForEach(vm.availableStreamTags, id: \.self) { tag in
                            StreamFilterPill(
                                label: "#\(tag)",
                                icon: nil,
                                active: vm.selectedTagFilter == tag,
                                palette: palette
                            ) {
                                vm.selectedTagFilter = (vm.selectedTagFilter == tag) ? nil : tag
                            }
                        }
                    }
                }
            }

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 8) {
                    if vm.streamItems.isEmpty {
                        VStack(spacing: 6) {
                            Image(systemName: "tray")
                                .font(.system(size: 20, weight: .light))
                                .foregroundStyle(palette.inkTertiary)
                            Text(vm.s.emptyStreamTitle)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(palette.inkSecondary)
                            Text(vm.s.emptyStreamSubtitle)
                                .font(.system(size: 11.5))
                                .foregroundStyle(palette.inkTertiary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 32)
                    } else {
                        ForEach(vm.streamItems) { item in
                            StreamCardView(vm: vm, item: item, palette: palette)
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }
}

private struct StreamFilterPill: View {
    let label: String
    let icon: String?
    let active: Bool
    let palette: OrbitPalette
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 3.5) {
                if let icon {
                    Image(systemName: icon).font(.system(size: 8.5))
                }
                Text(label).font(.system(size: 10.5, weight: .medium))
            }
            .foregroundStyle(active ? .white : (isHovered ? palette.inkPrimary : palette.inkSecondary))
            .padding(.horizontal, 9)
            .padding(.vertical, 3.5)
            .background(
                active ? AnyShapeStyle(palette.orbitGradient) : AnyShapeStyle(isHovered ? palette.surfaceCardHover : palette.surfaceCard),
                in: Capsule()
            )
            .overlay(
                Capsule().strokeBorder(active ? Color.clear : palette.hairline.opacity(isHovered ? 1 : 0.7), lineWidth: 0.5)
            )
            .contentShape(Capsule())
        }
        .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.95))
        .onHover { isHovered = $0 }
    }
}

private struct StreamCardView: View {
    @Bindable var vm: OrbitViewModel
    let item: OrbitItem
    let palette: OrbitPalette

    @State private var isHovered = false

    private var isCopied: Bool { vm.copiedItemID == item.id }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 7) {
                Text(item.kind == .snippet ? vm.s.badgeSnippet : vm.s.badgeNote)
                    .font(.system(size: 9, weight: .bold))
                    .tracking(0.6)
                    .foregroundStyle(item.kind == .snippet ? palette.orbitCyan : palette.orbitViolet)
                    .padding(.horizontal, 6.5)
                    .padding(.vertical, 2.5)
                    .background(
                        (item.kind == .snippet ? palette.orbitCyan : palette.orbitViolet).opacity(palette.isDark ? 0.16 : 0.10),
                        in: Capsule()
                    )

                if let badge = item.context?.displayBadge {
                    Text(badge)
                        .font(.system(size: 10.5))
                        .foregroundStyle(palette.inkTertiary)
                        .lineLimit(1)
                }

                Spacer()

                HStack(spacing: 3) {
                    OrbitPillButton(
                        title: isCopied ? vm.s.actionCopied : vm.s.actionCopy,
                        icon: isCopied ? "checkmark" : "doc.on.doc",
                        palette: palette,
                        tint: isCopied ? palette.done : nil
                    ) {
                        vm.copyItemToClipboard(item)
                    }

                    if isHovered {
                        OrbitIconButton(icon: "arrow.uturn.up", palette: palette, size: 24, iconSize: 10, cornerRadius: 12, tooltip: vm.s.actionPromoteTask) {
                            vm.promoteToToday(item)
                        }
                        OrbitIconButton(icon: "pencil", palette: palette, size: 24, iconSize: 10, cornerRadius: 12, tooltip: vm.s.actionEdit) {
                            vm.editingItem = item
                        }
                        OrbitIconButton(icon: "trash", palette: palette, size: 24, iconSize: 10, cornerRadius: 12, tint: palette.urgent.opacity(0.9), tooltip: vm.s.actionDelete) {
                            vm.deleteItem(item)
                        }
                    }
                }
            }

            if item.kind == .snippet {
                Text(item.title)
                    .font(OrbitTypography.mono(12.5, weight: .medium))
                    .foregroundStyle(palette.inkPrimary)
                    .textSelection(.enabled)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            } else {
                Text(item.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(palette.inkPrimary)
                    .textSelection(.enabled)
            }

            if !item.body.isEmpty {
                Text(item.body)
                    .font(item.kind == .snippet ? OrbitTypography.mono(11.5) : OrbitTypography.body(12))
                    .foregroundStyle(palette.inkSecondary)
                    .lineLimit(6)
                    .textSelection(.enabled)
                    .padding(item.kind == .snippet ? 8 : 0)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        item.kind == .snippet ? AnyShapeStyle(palette.surfaceSunken.opacity(0.85)) : AnyShapeStyle(Color.clear),
                        in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                    )
            }

            if !item.tags.isEmpty {
                HStack(spacing: 5) {
                    ForEach(item.tags, id: \.self) { tag in
                        Text("#\(tag)")
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(palette.orbitCyan.opacity(0.9))
                    }
                }
            }
        }
        .padding(11)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(isHovered ? palette.surfaceCardHover : palette.surfaceCard)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(palette.hairline.opacity(isHovered ? 1 : 0.7), lineWidth: 0.6)
        )
        .onHover { isHovered = $0 }
    }
}
