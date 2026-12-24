import SwiftUI
import OrbitCore

struct CommandPaletteView: View {
    @Bindable var vm: OrbitViewModel
    let palette: OrbitPalette
    let onClose: () -> Void

    @FocusState private var isFocused: Bool

    private struct ActionItem: Identifiable {
        let id: String
        let icon: String
        let title: String
        let shortcut: String?
        let action: () -> Void
    }

    private var actions: [ActionItem] {
        let s = vm.s
        var list: [ActionItem] = [
            ActionItem(id: "focus.toggle", icon: "playpause.fill", title: vm.snapshot.focusSession.isRunning ? s.cmdPauseFocus : s.cmdStartFocus, shortcut: nil) {
                vm.toggleFocusRunning()
            },
            ActionItem(id: "mini.toggle", icon: "pip", title: vm.isMiniHUDVisible ? s.cmdHideMiniPill : s.cmdShowMiniPill, shortcut: "⌘⇧P") {
                vm.toggleMiniHUD()
            },
            ActionItem(id: "notch.toggle", icon: "rectangle.topthird.inset.filled", title: s.cmdToggleNotch, shortcut: nil) {
                vm.cycleNotchVisibility()
            },
            ActionItem(id: "standup.copy", icon: "doc.on.clipboard", title: s.cmdCopyStandup, shortcut: nil) {
                vm.copyStandupToPasteboard()
            },
            ActionItem(id: "clipboard.capture", icon: "clipboard", title: s.cmdQuickCapture, shortcut: "⌥⇧ Space") {
                vm.captureClipboard(context: vm.pendingCapturedContext)
            },
            ActionItem(id: "scratch.new", icon: "plus.square", title: s.cmdNewScratch, shortcut: nil) {
                vm.activeTab = .scratch
                vm.addScratchTab()
            },
            ActionItem(id: "vault.reveal", icon: "folder", title: s.cmdRevealVault, shortcut: nil) {
                vm.revealVaultInFinder()
            },
            ActionItem(id: "settings.open", icon: "gearshape", title: s.cmdOpenSettings, shortcut: "⌘,") {
                vm.showSettings = true
            },
            ActionItem(id: "tab.focus", icon: "scope", title: s.cmdSwitchTab(s.tabFocus), shortcut: "⌘1") { vm.activeTab = .focus },
            ActionItem(id: "tab.stream", icon: "note.text", title: s.cmdSwitchTab(s.tabStream), shortcut: "⌘2") { vm.activeTab = .stream },
            ActionItem(id: "tab.scratch", icon: "square.and.pencil", title: s.cmdSwitchTab(s.tabScratch), shortcut: "⌘3") { vm.activeTab = .scratch },
            ActionItem(id: "tab.log", icon: "checkmark.circle", title: s.cmdSwitchTab(s.tabLog), shortcut: "⌘4") { vm.activeTab = .log }
        ]

        for language in AppLanguage.allCases where language != vm.lang {
            list.append(ActionItem(id: "lang.\(language.rawValue)", icon: "globe", title: s.cmdSwitchLanguage(language), shortcut: language.rawValue) {
                vm.updateLanguage(language)
            })
        }

        for task in vm.todayTasks.prefix(5) {
            list.append(ActionItem(id: "task.\(task.id.uuidString)", icon: "target", title: s.cmdFocusTask(task.title), shortcut: task.shortCode) {
                vm.activeTab = .focus
                vm.activateFocus(for: task.id, autoStart: true)
            })
        }

        let needle = vm.commandPaletteQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !needle.isEmpty else { return list }
        return list.filter { $0.title.lowercased().contains(needle) || ($0.shortcut?.lowercased().contains(needle) ?? false) }
    }

    var body: some View {
        let currentActions = actions
        let clampedIndex = currentActions.isEmpty ? 0 : min(max(vm.commandPaletteSelectedIndex, 0), currentActions.count - 1)

        VStack(spacing: 0) {
            HStack(spacing: 9) {
                Image(systemName: "command")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(palette.orbitGradient)
                TextField(vm.s.commandPlaceholder, text: $vm.commandPaletteQuery)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13.5))
                    .foregroundStyle(palette.inkPrimary)
                    .focused($isFocused)
                    .onSubmit {
                        triggerSelected(in: currentActions, index: clampedIndex)
                    }
                Text("ESC")
                    .font(OrbitTypography.mono(9.5, weight: .semibold))
                    .foregroundStyle(palette.inkTertiary)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 11)

            Divider().overlay(palette.hairline)

            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 2) {
                        ForEach(Array(currentActions.enumerated()), id: \.element.id) { idx, item in
                            let isSelected = (idx == clampedIndex)
                            Button {
                                item.action()
                                onClose()
                            } label: {
                                HStack(spacing: 9) {
                                    Image(systemName: item.icon)
                                        .font(.system(size: 11.5, weight: .medium))
                                        .foregroundStyle(isSelected ? palette.orbitCyan : palette.inkSecondary)
                                        .frame(width: 18)
                                    Text(item.title)
                                        .font(.system(size: 12.5, weight: isSelected ? .medium : .regular))
                                        .foregroundStyle(palette.inkPrimary)
                                        .lineLimit(1)
                                    Spacer()
                                    if let shortcut = item.shortcut {
                                        Text(shortcut)
                                            .font(OrbitTypography.mono(10))
                                            .foregroundStyle(isSelected ? palette.inkSecondary : palette.inkTertiary)
                                    }
                                }
                                .padding(.horizontal, 11)
                                .padding(.vertical, 7.5)
                                .background(
                                    isSelected
                                        ? (palette.isDark ? Color.white.opacity(0.11) : palette.orbitIndigo.opacity(0.10))
                                        : Color.clear,
                                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                                )
                                .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.985))
                            .id(item.id)
                            .onHover { hovering in
                                if hovering {
                                    vm.commandPaletteSelectedIndex = idx
                                }
                            }
                        }
                    }
                    .padding(6)
                }
                .frame(maxHeight: 270)
                .onChange(of: clampedIndex) { _, newIdx in
                    guard newIdx >= 0 && newIdx < currentActions.count else { return }
                    withAnimation(.easeOut(duration: 0.1)) {
                        proxy.scrollTo(currentActions[newIdx].id, anchor: .center)
                    }
                }
            }
        }
        .frame(width: 428)
        .background(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(palette.isDark ? Color(red: 0.11, green: 0.12, blue: 0.16).opacity(0.96) : Color.white.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .strokeBorder(palette.hairlineStrong, lineWidth: 0.8)
        )
        .shadow(color: .black.opacity(0.28), radius: 28, y: 12)
        .onAppear {
            isFocused = true
            vm.commandPaletteActionCount = currentActions.count
            vm.commandPaletteSelectedIndex = 0
        }
        .onChange(of: vm.commandPaletteQuery) { _, _ in
            vm.commandPaletteSelectedIndex = 0
            vm.commandPaletteActionCount = actions.count
        }
        .onChange(of: vm.commandPaletteTriggerToken) { _, _ in
            let list = actions
            let idx = list.isEmpty ? 0 : min(max(vm.commandPaletteSelectedIndex, 0), list.count - 1)
            triggerSelected(in: list, index: idx)
        }
    }

    private func triggerSelected(in list: [ActionItem], index: Int) {
        guard index >= 0 && index < list.count else { return }
        list[index].action()
        onClose()
    }
}
