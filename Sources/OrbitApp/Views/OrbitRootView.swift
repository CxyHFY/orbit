import SwiftUI
import OrbitCore

struct OrbitRootView: View {
    @Bindable var vm: OrbitViewModel
    @Environment(\.colorScheme) private var systemColorScheme
    @Namespace private var tabNamespace
    @State private var hoveredTab: OrbitTab?
    @State private var isVaultHovered = false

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

    var body: some View {
        ZStack {
            // Subtle atmospheric tint layered on top of native NSGlassEffectView
            palette.glassOverlayWash

            VStack(spacing: 11) {
                headerBar

                OmnibarView(vm: vm, palette: palette)

                if vm.activeTab == .focus, let active = vm.activeFocusItem {
                    FocusHeroCard(vm: vm, item: active, palette: palette)
                }

                segmentedTabBar

                Group {
                    switch vm.activeTab {
                    case .focus:
                        FocusListView(vm: vm, palette: palette)
                    case .stream:
                        StreamView(vm: vm, palette: palette)
                    case .scratch:
                        ScratchpadView(vm: vm, palette: palette)
                    case .log:
                        DailyLogView(vm: vm, palette: palette)
                    }
                }
                .id(vm.activeTab)
                .transition(.opacity)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                footerBar
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 10)

            // Transient toast pill
            if let message = vm.toastMessage {
                VStack {
                    Spacer()
                    HStack(spacing: 9) {
                        Text(message)
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(.white)

                        if vm.canUndo {
                            Button {
                                vm.undoLastAction()
                            } label: {
                                Text(vm.s.actionUndo)
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundStyle(palette.orbitCyan)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.white.opacity(0.10), in: Capsule())
                                    .contentShape(Capsule())
                            }
                            .buttonStyle(OrbitPressableButtonStyle())
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.80), in: Capsule())
                    .overlay(Capsule().strokeBorder(Color.white.opacity(0.16), lineWidth: 0.6))
                    .shadow(color: .black.opacity(0.24), radius: 10, y: 4)
                    .padding(.bottom, 34)
                }
                .allowsHitTesting(vm.canUndo)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            // Command Palette overlay (⌘K)
            if vm.showCommandPalette {
                modalScrim {
                    vm.showCommandPalette = false
                    vm.resetCommandPalette()
                }
                CommandPaletteView(vm: vm, palette: palette) {
                    vm.showCommandPalette = false
                    vm.resetCommandPalette()
                }
            }

            // Edit Item sheet
            if let editing = vm.editingItem {
                modalScrim {
                    vm.editingItem = nil
                }
                ItemDetailSheet(
                    item: editing,
                    lang: vm.lang,
                    palette: palette,
                    onSave: { vm.saveEditedItem($0) },
                    onDelete: { vm.deleteItem($0) },
                    onClose: { vm.editingItem = nil }
                )
            }

            // Settings overlay (⌘,)
            if vm.showSettings {
                modalScrim {
                    vm.showSettings = false
                }
                SettingsView(vm: vm, palette: palette) {
                    vm.showSettings = false
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: effectiveIsDark
                            ? [Color.white.opacity(0.22), Color.white.opacity(0.06)]
                            : [Color.white.opacity(0.85), Color.black.opacity(0.08)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 0.75
                )
                .allowsHitTesting(false)
        )
        .animation(.easeOut(duration: 0.14), value: vm.activeTab)
        .animation(OrbitMotion.quickFade, value: vm.toastMessage)
        .animation(OrbitMotion.quickFade, value: vm.showCommandPalette)
        .animation(OrbitMotion.quickFade, value: vm.showSettings)
        .onChange(of: vm.activeTab) { oldTab, _ in
            if oldTab == .scratch {
                vm.flushPendingPersistence()
            }
        }
    }

    private var headerBar: some View {
        HStack(spacing: 8) {
            OrbitBrandMark(
                size: 18,
                isPulsing: vm.snapshot.focusSession.isRunning,
                palette: palette
            )
            Text("Orbit")
                .font(OrbitTypography.brand(13.5))
                .foregroundStyle(palette.inkPrimary)

            Spacer()

            HStack(spacing: 2) {
                OrbitIconButton(icon: "command", palette: palette, tooltip: vm.s.tipCommandPalette) {
                    let next = !vm.showCommandPalette
                    vm.showCommandPalette = next
                    if next { vm.resetCommandPalette() }
                }

                OrbitIconButton(
                    icon: vm.isMiniHUDVisible ? "pip.fill" : "pip",
                    palette: palette,
                    highlighted: vm.isMiniHUDVisible,
                    tooltip: vm.s.tipMiniPill
                ) {
                    vm.toggleMiniHUD()
                }

                OrbitIconButton(icon: "gearshape", palette: palette, tooltip: vm.s.tipSettings) {
                    vm.showSettings.toggle()
                }

                OrbitIconButton(icon: "minus", palette: palette, tooltip: vm.s.tipHide) {
                    vm.onRequestHideHUD?()
                }
            }
        }
    }

    private var segmentedTabBar: some View {
        HStack(spacing: 4) {
            ForEach(OrbitTab.allCases) { tab in
                let isSelected = (vm.activeTab == tab)
                let isHovered = (hoveredTab == tab)
                let count = badgeCount(for: tab)

                Button {
                    withAnimation(OrbitMotion.snappy) {
                        vm.activeTab = tab
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: tab.symbolName)
                            .font(.system(size: 10.5, weight: isSelected ? .semibold : .medium))
                            .foregroundStyle(isSelected ? palette.orbitCyan : (isHovered ? palette.inkPrimary : palette.inkTertiary))
                        Text(tab.localizedLabel(in: vm.lang))
                            .font(.system(size: 12, weight: isSelected ? .semibold : .medium))
                        if let count, count > 0 {
                            Text("\(count)")
                                .font(OrbitTypography.mono(9.5, weight: .semibold))
                                .monospacedDigit()
                                .foregroundStyle(isSelected ? palette.orbitCyan : palette.inkTertiary)
                                .padding(.horizontal, 4.5)
                                .padding(.vertical, 1)
                                .background(
                                    (isSelected ? palette.orbitCyan : palette.inkTertiary).opacity(isSelected ? 0.14 : 0.12),
                                    in: Capsule()
                                )
                        }
                    }
                    .foregroundStyle(isSelected ? palette.inkPrimary : (isHovered ? palette.inkPrimary : palette.inkSecondary))
                    .frame(maxWidth: .infinity, minHeight: 30)
                    .background {
                        ZStack {
                            if isSelected {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(palette.surfaceRaised)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .strokeBorder(palette.hairlineStrong, lineWidth: 0.6)
                                    )
                                    .shadow(color: Color.black.opacity(effectiveIsDark ? 0.22 : 0.06), radius: 3, y: 1)
                                    .matchedGeometryEffect(id: "activeTabIndicator", in: tabNamespace)
                            } else if isHovered {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(effectiveIsDark ? Color.white.opacity(0.06) : Color.black.opacity(0.045))
                            }
                        }
                    }
                    .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.98, pressedOpacity: 0.92))
                .onHover { hovering in
                    if hovering {
                        hoveredTab = tab
                    } else if hoveredTab == tab {
                        hoveredTab = nil
                    }
                }
                .help("\(tab.localizedLabel(in: vm.lang)) (\(tab.shortcutHint))")
            }
        }
        .padding(3)
        .background(palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(palette.hairline.opacity(0.7), lineWidth: 0.5)
        )
    }

    private func badgeCount(for tab: OrbitTab) -> Int? {
        switch tab {
        case .focus: return vm.openTodayCount
        case .stream: return vm.streamItems.count
        case .scratch: return nil
        case .log: return vm.completedTodayCount > 0 ? vm.completedTodayCount : nil
        }
    }

    private var footerBar: some View {
        HStack(spacing: 12) {
            hint("⌘K", vm.s.hintCommands)
            hint("⌘1–4", vm.s.hintSwitch)
            hint("⌘⇧P", vm.s.hintMiniPill)
            Spacer()
            Button {
                vm.revealVaultInFinder()
            } label: {
                HStack(spacing: 3.5) {
                    Image(systemName: "externaldrive")
                        .font(.system(size: 9))
                    Text("~/.orbit")
                        .font(OrbitTypography.mono(10))
                }
                .foregroundStyle(isVaultHovered ? palette.inkPrimary : palette.inkTertiary)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(
                    isVaultHovered ? palette.surfaceSunken : Color.clear,
                    in: Capsule()
                )
                .contentShape(Capsule())
            }
            .buttonStyle(OrbitPressableButtonStyle())
            .onHover { isVaultHovered = $0 }
            .help(vm.s.tipOpenVault)
        }
        .padding(.horizontal, 3)
    }

    private func hint(_ key: String, _ label: String) -> some View {
        HStack(spacing: 3.5) {
            Text(key)
                .font(OrbitTypography.mono(9.5, weight: .semibold))
                .foregroundStyle(palette.inkSecondary)
                .padding(.horizontal, 4.5)
                .padding(.vertical, 1.5)
                .background(palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(palette.inkTertiary)
        }
    }

    private func modalScrim(onTap: @escaping () -> Void) -> some View {
        palette.modalBackdrop
            .contentShape(Rectangle())
            .onTapGesture(perform: onTap)
    }
}
