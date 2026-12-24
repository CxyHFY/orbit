import SwiftUI
import OrbitCore

struct ItemDetailSheet: View {
    let original: OrbitItem
    let lang: AppLanguage
    let palette: OrbitPalette
    let onSave: (OrbitItem) -> Void
    let onDelete: (OrbitItem) -> Void
    let onClose: () -> Void

    @State private var title: String
    @State private var bodyText: String
    @State private var kind: OrbitItemKind
    @State private var priority: OrbitPriority
    @State private var bucket: OrbitBucket
    @State private var dueDate: Date?
    @State private var tagsText: String
    @State private var isSaveHovered = false
    @State private var isCancelHovered = false

    private var s: OrbitStrings { OrbitStrings(lang) }

    init(
        item: OrbitItem,
        lang: AppLanguage,
        palette: OrbitPalette,
        onSave: @escaping (OrbitItem) -> Void,
        onDelete: @escaping (OrbitItem) -> Void,
        onClose: @escaping () -> Void
    ) {
        self.original = item
        self.lang = lang
        self.palette = palette
        self.onSave = onSave
        self.onDelete = onDelete
        self.onClose = onClose
        _title = State(initialValue: item.title)
        _bodyText = State(initialValue: item.body)
        _kind = State(initialValue: item.kind)
        _priority = State(initialValue: item.priority)
        _bucket = State(initialValue: item.bucket)
        _dueDate = State(initialValue: item.dueDate)
        _tagsText = State(initialValue: item.tags.joined(separator: ", "))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(s.editItemTitle)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(palette.inkPrimary)
                Spacer()
                Text(original.shortCode)
                    .font(OrbitTypography.mono(10.5))
                    .foregroundStyle(palette.inkTertiary)
                OrbitIconButton(icon: "xmark", palette: palette, size: 24, iconSize: 10.5, cornerRadius: 12, tooltip: s.actionCancel, action: onClose)
            }

            TextField(s.fieldTitlePlaceholder, text: $title)
                .textFieldStyle(.plain)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(palette.inkPrimary)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 9, style: .continuous))

            HStack(spacing: 10) {
                Picker("", selection: $kind) {
                    ForEach(OrbitItemKind.allCases, id: \.self) { k in
                        Text(k.localizedName(in: lang)).tag(k)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)

                Picker("", selection: $priority) {
                    ForEach(OrbitPriority.allCases, id: \.self) { p in
                        Text(p.localizedName(in: lang)).tag(p)
                    }
                }
                .labelsHidden()
                .frame(width: 108)

                Picker("", selection: $bucket) {
                    Text(s.bucketToday).tag(OrbitBucket.today)
                    Text(s.bucketFloat).tag(OrbitBucket.float)
                }
                .labelsHidden()
                .frame(width: 92)
            }

            if kind == .task {
                dueDatePickerRow
            }

            TextField(s.fieldTagsPlaceholder, text: $tagsText)
                .textFieldStyle(.plain)
                .font(.system(size: 12))
                .foregroundStyle(palette.inkPrimary)
                .padding(.horizontal, 10)
                .padding(.vertical, 6.5)
                .background(palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(kind == .snippet ? s.fieldBodyCodeLabel : s.fieldBodyNoteLabel)
                    .font(.system(size: 9.5, weight: .bold))
                    .tracking(0.6)
                    .foregroundStyle(palette.inkTertiary)

                TextEditor(text: $bodyText)
                    .font(kind == .snippet ? OrbitTypography.mono(12) : OrbitTypography.body(12.5))
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .frame(height: 128)
                    .background(palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            }

            if let badge = original.context?.displayBadge {
                HStack(spacing: 5) {
                    Image(systemName: "link")
                        .font(.system(size: 10))
                    Text(s.capturedFrom(badge))
                        .font(.system(size: 11))
                }
                .foregroundStyle(palette.inkTertiary)
            }

            HStack(spacing: 8) {
                OrbitPillButton(title: s.actionDelete, palette: palette, tint: palette.urgent) {
                    onDelete(original)
                }

                Spacer()

                Button(action: onClose) {
                    Text(s.actionCancel)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(isCancelHovered ? palette.inkPrimary : palette.inkSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(isCancelHovered ? palette.surfaceSunken : Color.clear, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(OrbitPressableButtonStyle())
                .onHover { isCancelHovered = $0 }

                Button {
                    var updated = original
                    let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                    updated.title = trimmedTitle.isEmpty ? original.title : trimmedTitle
                    updated.body = bodyText
                    updated.kind = kind
                    updated.priority = priority
                    updated.bucket = bucket
                    updated.dueDate = (kind == .task) ? dueDate : nil
                    updated.tags = tagsText
                        .split(separator: ",")
                        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
                        .filter { !$0.isEmpty }
                    onSave(updated)
                } label: {
                    Text(s.actionSaveChanges)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(palette.orbitGradient, in: Capsule())
                        .brightness(isSaveHovered ? 0.06 : 0)
                        .contentShape(Capsule())
                }
                .buttonStyle(OrbitPressableButtonStyle())
                .onHover { isSaveHovered = $0 }
            }
        }
        .padding(16)
        .frame(width: 500)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(palette.isDark ? Color(red: 0.11, green: 0.12, blue: 0.16).opacity(0.95) : Color.white.opacity(0.94))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(palette.hairlineStrong, lineWidth: 0.8)
        )
        .shadow(color: .black.opacity(0.28), radius: 28, y: 12)
    }

    private var dueDatePickerRow: some View {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let tomorrow = cal.date(byAdding: .day, value: 1, to: today)
        let afterTomorrow = cal.date(byAdding: .day, value: 2, to: today)

        return HStack(spacing: 6) {
            Text(s.dueDateLabel)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(palette.inkSecondary)

            dueQuickButton(label: s.dueNone, active: dueDate == nil) {
                dueDate = nil
            }
            dueQuickButton(label: s.chipToday, active: dueDate.map { cal.isDate($0, inSameDayAs: today) } ?? false) {
                dueDate = today
            }
            dueQuickButton(label: s.chipTomorrow, active: tomorrow.flatMap { t in dueDate.map { cal.isDate($0, inSameDayAs: t) } } ?? false) {
                dueDate = tomorrow
            }
            dueQuickButton(label: s.chipDayAfterTomorrow, active: afterTomorrow.flatMap { t in dueDate.map { cal.isDate($0, inSameDayAs: t) } } ?? false) {
                dueDate = afterTomorrow
            }

            Spacer(minLength: 4)

            if let selected = dueDate {
                DatePicker(
                    "",
                    selection: Binding(
                        get: { selected },
                        set: { dueDate = cal.startOfDay(for: $0) }
                    ),
                    displayedComponents: [.date]
                )
                .labelsHidden()
                .datePickerStyle(.compact)
                .controlSize(.small)
            } else {
                Button {
                    dueDate = today
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: 10))
                        Text(s.dueCustom)
                            .font(.system(size: 10.5, weight: .medium))
                    }
                    .foregroundStyle(palette.inkTertiary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(palette.surfaceSunken, in: Capsule())
                    .contentShape(Capsule())
                }
                .buttonStyle(OrbitPressableButtonStyle())
            }
        }
    }

    private func dueQuickButton(label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 10.5, weight: active ? .semibold : .medium))
                .foregroundStyle(active ? .white : palette.inkSecondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 3.5)
                .background(
                    active ? AnyShapeStyle(palette.orbitGradient) : AnyShapeStyle(palette.surfaceSunken),
                    in: Capsule()
                )
                .contentShape(Capsule())
        }
        .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.95))
    }
}
