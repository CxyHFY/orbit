import SwiftUI
import OrbitCore

struct OmnibarView: View {
    @Bindable var vm: OrbitViewModel
    let palette: OrbitPalette
    @FocusState private var isFocused: Bool

    @State private var isSubmitHovered = false
    @State private var isContextCloseHovered = false

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 10) {
                Image(systemName: iconName)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(isFocused ? AnyShapeStyle(palette.orbitGradient) : AnyShapeStyle(palette.inkSecondary))
                    .frame(width: 18)

                TextField(placeholderText, text: $vm.omnibarText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14.5, weight: .regular))
                    .foregroundStyle(palette.inkPrimary)
                    .focused($isFocused)
                    .onSubmit {
                        vm.captureFromOmnibar()
                    }

                if !vm.omnibarText.isEmpty {
                    Button {
                        vm.captureFromOmnibar()
                    } label: {
                        HStack(spacing: 3) {
                            Text("↵")
                                .font(OrbitTypography.mono(11, weight: .semibold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(palette.orbitGradient, in: Capsule())
                        .brightness(isSubmitHovered ? 0.06 : 0)
                        .contentShape(Capsule())
                    }
                    .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.94))
                    .onHover { isSubmitHovered = $0 }
                } else {
                    Text(vm.snapshot.settings.hotkey.displayLabel)
                        .font(OrbitTypography.mono(10.5, weight: .medium))
                        .foregroundStyle(palette.inkTertiary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2.5)
                        .background(palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(palette.surfaceRaised)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .strokeBorder(
                        isFocused ? AnyShapeStyle(palette.orbitGradient.opacity(0.78)) : AnyShapeStyle(palette.hairlineStrong),
                        lineWidth: isFocused ? 1.0 : 0.7
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
            .onTapGesture {
                isFocused = true
            }

            if shouldShowMetaStrip {
                HStack(spacing: 6) {
                    if let parsed = vm.parsedOmnibarPreview {
                        previewChip(
                            icon: parsed.kind.symbolName,
                            text: parsed.kind.localizedName(in: vm.lang),
                            tint: parsed.kind == .snippet ? palette.orbitCyan : (parsed.kind == .note ? palette.orbitViolet : palette.orbitIndigo)
                        )

                        if parsed.priority != .none, let tag = parsed.priority.shortTag {
                            previewChip(icon: "flag.fill", text: tag, tint: palette.priorityColor(parsed.priority))
                        }

                        if parsed.startFocusImmediately {
                            previewChip(icon: "scope", text: vm.s.chipStartFocus, tint: palette.orbitIndigo)
                        } else if parsed.bucket == .float {
                            previewChip(icon: "tray", text: vm.s.bucketFloat, tint: palette.inkSecondary)
                        }

                        if let due = parsed.dueDate, let label = dueDateLabel(for: due) {
                            previewChip(icon: "calendar", text: label, tint: palette.medium)
                        }

                        ForEach(parsed.tags.prefix(3), id: \.self) { tag in
                            previewChip(icon: "number", text: tag, tint: palette.orbitCyan)
                        }
                    }

                    Spacer(minLength: 4)

                    if let ctx = vm.pendingCapturedContext, let badge = ctx.displayBadge {
                        HStack(spacing: 4) {
                            Image(systemName: "link")
                                .font(.system(size: 9.5, weight: .semibold))
                            Text(badge)
                                .lineLimit(1)
                                .truncationMode(.tail)
                            Button {
                                vm.clearPendingContext()
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 8.5, weight: .bold))
                                    .foregroundStyle(isContextCloseHovered ? palette.inkPrimary : palette.inkTertiary)
                                    .frame(width: 17, height: 17)
                                    .background(
                                        isContextCloseHovered ? (palette.isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.08)) : Color.clear,
                                        in: Circle()
                                    )
                                    .contentShape(Circle())
                            }
                            .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.9))
                            .onHover { isContextCloseHovered = $0 }
                        }
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(palette.inkSecondary)
                        .padding(.leading, 7)
                        .padding(.trailing, 3)
                        .padding(.vertical, 2)
                        .background(palette.surfaceSunken, in: Capsule())
                        .frame(maxWidth: 210, alignment: .trailing)
                    }
                }
                .padding(.horizontal, 3)
            }
        }
        .onAppear {
            isFocused = true
        }
        .onChange(of: vm.omnibarFocusToken) { _, _ in
            isFocused = true
        }
    }

    private var iconName: String {
        if let kind = vm.parsedOmnibarPreview?.kind {
            switch kind {
            case .snippet: return "terminal"
            case .note: return "note.text"
            case .task: return "sparkle"
            }
        }
        return vm.activeTab == .stream ? "note.text.badge.plus" : "plus.circle"
    }

    private var placeholderText: String {
        if vm.activeTab == .stream {
            return vm.s.omnibarPlaceholderStream
        }
        return vm.s.omnibarPlaceholderFocus
    }

    private var shouldShowMetaStrip: Bool {
        vm.parsedOmnibarPreview != nil || vm.pendingCapturedContext != nil
    }

    private func dueDateLabel(for date: Date) -> String? {
        let cal = Calendar.current
        if cal.isDateInToday(date) {
            return vm.s.chipToday
        }
        if cal.isDateInTomorrow(date) {
            return vm.s.chipTomorrow
        }
        let startToday = cal.startOfDay(for: Date())
        let startTarget = cal.startOfDay(for: date)
        if let days = cal.dateComponents([.day], from: startToday, to: startTarget).day, days == 2 {
            return vm.s.chipDayAfterTomorrow
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return formatter.string(from: date)
    }

    private func previewChip(icon: String, text: String, tint: Color) -> some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 9, weight: .semibold))
            Text(text)
                .font(.system(size: 10.5, weight: .medium))
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 6.5)
        .padding(.vertical, 2.5)
        .background(tint.opacity(palette.isDark ? 0.16 : 0.10), in: Capsule())
    }
}
