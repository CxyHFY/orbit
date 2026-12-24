import SwiftUI
import OrbitCore

struct SettingsView: View {
    @Bindable var vm: OrbitViewModel
    let palette: OrbitPalette
    let onClose: () -> Void

    private let pomodoroOptions = [15, 25, 45, 60]

    var body: some View {
        let s = vm.s
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 7) {
                    OrbitBrandMark(size: 16, isPulsing: false, palette: palette)
                    Text(s.settingsTitle)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(palette.inkPrimary)
                }
                Spacer()
                OrbitIconButton(icon: "xmark", palette: palette, size: 24, iconSize: 10.5, cornerRadius: 12, tooltip: s.tipHide, action: onClose)
            }

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 9) {
                    settingRow(s.settingLanguage) {
                        Picker("", selection: Binding(
                            get: { vm.snapshot.settings.language },
                            set: { vm.updateLanguage($0) }
                        )) {
                            ForEach(AppLanguage.allCases) { lang in
                                Text(lang.nativeName).tag(lang)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 148)
                    }

                    settingRow(s.settingHotkey) {
                        Picker("", selection: Binding(
                            get: { vm.snapshot.settings.hotkey },
                            set: { vm.updateHotkey($0) }
                        )) {
                            ForEach(HotkeyPreset.allCases) { preset in
                                Text(preset.displayLabel).tag(preset)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 148)
                    }

                    settingRow(s.settingMenuBar) {
                        Picker("", selection: Binding(
                            get: { vm.snapshot.settings.menuBarMode },
                            set: { vm.updateMenuBarMode($0) }
                        )) {
                            ForEach(MenuBarDisplayMode.allCases) { mode in
                                Text(mode.localizedName(in: vm.lang)).tag(mode)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 148)
                    }

                    settingRow(s.settingAppearance) {
                        Picker("", selection: Binding(
                            get: { vm.snapshot.settings.appearance },
                            set: { vm.updateAppearance($0) }
                        )) {
                            ForEach(AppearanceMode.allCases) { mode in
                                Text(mode.localizedName(in: vm.lang)).tag(mode)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                        .frame(width: 224)
                    }

                    settingRow(s.settingGlassDensity) {
                        Picker("", selection: Binding(
                            get: { vm.snapshot.settings.glassStyleRegular },
                            set: { vm.updateGlassStyle(regular: $0) }
                        )) {
                            Text(s.glassRegular).tag(true)
                            Text(s.glassClear).tag(false)
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                        .frame(width: 148)
                    }

                    settingRow(s.settingFocusDuration) {
                        Picker("", selection: Binding(
                            get: { vm.snapshot.settings.pomodoroMinutes },
                            set: { vm.updatePomodoroMinutes($0) }
                        )) {
                            ForEach(pomodoroOptions, id: \.self) { m in
                                Text("\(m)m").tag(m)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                        .frame(width: 176)
                    }

                    settingRow(s.settingNotchMode) {
                        Picker("", selection: Binding(
                            get: { vm.snapshot.settings.notchMode },
                            set: { vm.updateNotchMode($0) }
                        )) {
                            ForEach(NotchMode.allCases) { mode in
                                Text(mode.localizedName(in: vm.lang)).tag(mode)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 148)
                    }

                    if vm.snapshot.settings.notchMode != .off {
                        toggleRow(
                            title: s.settingNotchHoverTitle,
                            subtitle: s.settingNotchHoverSubtitle,
                            isOn: Binding(
                                get: { vm.snapshot.settings.notchHoverToExpand },
                                set: { vm.toggleNotchHoverToExpand($0) }
                            )
                        )
                    }

                    Divider().overlay(palette.hairline)

                    toggleRow(
                        title: s.settingAutoContextTitle,
                        subtitle: s.settingAutoContextSubtitle,
                        isOn: Binding(
                            get: { vm.snapshot.settings.autoCaptureContext },
                            set: { vm.toggleAutoCaptureContext($0) }
                        )
                    )

                    toggleRow(
                        title: s.settingDismissTitle,
                        subtitle: s.settingDismissSubtitle,
                        isOn: Binding(
                            get: { vm.snapshot.settings.dismissOnClickOutside },
                            set: { vm.toggleDismissOnClickOutside($0) }
                        )
                    )

                    toggleRow(
                        title: s.settingLoginTitle,
                        subtitle: s.settingLoginSubtitle(vm.loginItemStatus.label(in: vm.lang)),
                        isOn: Binding(
                            get: { vm.loginItemStatus.isOn },
                            set: { vm.toggleLoginItem($0) }
                        )
                    )

                    if let err = vm.loginItemError {
                        Text(err)
                            .font(.system(size: 10.5))
                            .foregroundStyle(palette.medium)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 4)
                    }
                }
                .padding(12)
            }
            .frame(maxHeight: 355)
            .background(palette.surfaceCard, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(palette.hairline, lineWidth: 0.6)
            )

            HStack(spacing: 8) {
                OrbitPillButton(title: s.actionRevealVault, icon: "folder", palette: palette, tooltip: s.tipOpenVault) {
                    vm.revealVaultInFinder()
                }

                OrbitPillButton(
                    title: vm.isCLIInstalled ? s.actionCLIInstalled : s.actionInstallCLI,
                    icon: vm.isCLIInstalled ? "checkmark.circle.fill" : "terminal",
                    palette: palette,
                    tint: vm.isCLIInstalled ? palette.low : nil,
                    tooltip: s.tipInstallCLI
                ) {
                    vm.installCLI()
                }

                Spacer()

                Text(s.settingsClipboardHint)
                    .font(OrbitTypography.mono(9.5))
                    .foregroundStyle(palette.inkTertiary)
                    .lineLimit(1)
            }

            HStack(spacing: 8) {
                Text("Orbit v\(OrbitVersion.current) · MIT")
                    .font(OrbitTypography.mono(10))
                    .foregroundStyle(palette.inkTertiary)

                Spacer()

                Button {
                    vm.openGitHubRepository()
                } label: {
                    HStack(spacing: 3) {
                        Text("GitHub")
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 8.5, weight: .semibold))
                    }
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(palette.inkSecondary)
                }
                .buttonStyle(.plain)
                .help(s.tipOpenGitHub)
            }
            .padding(.horizontal, 2)
        }
        .padding(16)
        .frame(width: 486)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(palette.isDark ? Color(red: 0.11, green: 0.12, blue: 0.16).opacity(0.96) : Color.white.opacity(0.95))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(palette.hairlineStrong, lineWidth: 0.8)
        )
        .shadow(color: .black.opacity(0.28), radius: 28, y: 12)
    }

    private func settingRow<Control: View>(_ title: String, @ViewBuilder control: () -> Control) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(palette.inkPrimary)
            Spacer()
            control()
        }
    }

    private func toggleRow(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 1.5) {
                Text(title)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(palette.inkPrimary)
                Text(subtitle)
                    .font(.system(size: 10.5))
                    .foregroundStyle(palette.inkTertiary)
            }
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            isOn.wrappedValue.toggle()
        }
    }
}
