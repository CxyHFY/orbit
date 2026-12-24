import Foundation

public enum StandupFormatter {
    public static func formatDailyMarkdown(
        snapshot: OrbitSnapshot,
        date: Date = Date(),
        calendar: Calendar = .current,
        language: AppLanguage? = nil
    ) -> String {
        let s = OrbitStrings(language ?? snapshot.settings.language)
        let dayFormatter = DateFormatter()
        dayFormatter.locale = Locale(identifier: "en_US_POSIX")
        dayFormatter.dateFormat = "yyyy-MM-dd"
        let dayLabel = dayFormatter.string(from: date)

        let completedToday = snapshot.items.filter { item in
            guard item.isCompleted, let completedAt = item.completedAt else { return false }
            return calendar.isDate(completedAt, inSameDayAs: date)
        }
        .sorted { ($0.completedAt ?? .distantPast) < ($1.completedAt ?? .distantPast) }

        let activeTasks = snapshot.items.filter { item in
            item.kind == .task && !item.isCompleted && item.bucket == .today
        }
        .sorted {
            if $0.id == snapshot.focusSession.activeItemID { return true }
            if $1.id == snapshot.focusSession.activeItemID { return false }
            if $0.priority != $1.priority { return $0.priority > $1.priority }
            return $0.sortOrder < $1.sortOrder
        }

        let notesToday = snapshot.items.filter { item in
            (item.kind == .note || item.kind == .snippet) && calendar.isDate(item.createdAt, inSameDayAs: date)
        }

        let totalFocusSeconds = completedToday.reduce(0) { $0 + $1.focusSeconds }
            + activeTasks.reduce(0) { $0 + $1.focusSeconds }

        var lines: [String] = []
        lines.append(s.standupHeader(dayLabel))
        lines.append("")
        lines.append("- **\(s.mdCompletedLabel):** \(completedToday.count)")
        lines.append("- **\(s.mdInProgressLabel):** \(activeTasks.count)")
        lines.append("- **\(s.mdTotalFocusLabel):** \(formatDuration(totalFocusSeconds))")
        lines.append("")

        lines.append("## \(s.mdDoneHeading)")
        if completedToday.isEmpty {
            lines.append(s.mdDoneEmpty)
        } else {
            for item in completedToday {
                lines.append(formatItemBullet(item, checked: true, isFocused: false))
            }
        }
        lines.append("")

        lines.append("## \(s.mdNextHeading)")
        if activeTasks.isEmpty {
            lines.append(s.mdNextEmpty)
        } else {
            for item in activeTasks {
                let isFocused = item.id == snapshot.focusSession.activeItemID
                lines.append(formatItemBullet(item, checked: false, isFocused: isFocused))
            }
        }

        if !notesToday.isEmpty {
            lines.append("")
            lines.append("## \(s.mdCapturedHeading)")
            for item in notesToday {
                let prefix = item.kind == .snippet ? "`snippet`" : "`note`"
                var meta = ""
                if let badge = item.context?.displayBadge {
                    meta = " _(\(badge))_"
                }
                lines.append("- \(prefix) \(item.title)\(meta)")
            }
        }

        return lines.joined(separator: "\n") + "\n"
    }

    public static func formatTasksMirror(
        snapshot: OrbitSnapshot,
        language: AppLanguage? = nil
    ) -> String {
        let s = OrbitStrings(language ?? snapshot.settings.language)
        let activeFocus = snapshot.items.filter { $0.kind == .task && !$0.isCompleted && $0.bucket == .today }
            .sorted { $0.sortOrder < $1.sortOrder }
        let floating = snapshot.items.filter { $0.kind == .task && !$0.isCompleted && $0.bucket == .float }
            .sorted { $0.sortOrder < $1.sortOrder }
        let stream = snapshot.items.filter { $0.kind != .task }
            .sorted { $0.createdAt > $1.createdAt }
        let completed = snapshot.items.filter { $0.kind == .task && $0.isCompleted }
            .sorted { ($0.completedAt ?? $0.updatedAt) > ($1.completedAt ?? $1.updatedAt) }

        var out: [String] = [s.mdVaultTitle, ""]

        out.append("## \(s.mdTodayHeading)")
        for item in activeFocus {
            out.append(formatItemBullet(item, checked: false, isFocused: item.id == snapshot.focusSession.activeItemID))
        }
        out.append("")

        out.append("## \(s.mdFloatHeading)")
        for item in floating {
            out.append(formatItemBullet(item, checked: false, isFocused: false))
        }
        out.append("")

        out.append("## \(s.mdStreamHeading)")
        for item in stream {
            let kindLabel = item.kind == .snippet ? "[snippet]" : "[note]"
            out.append("- \(kindLabel) \(item.title)")
            if !item.body.isEmpty {
                out.append("  ```")
                for bodyLine in item.body.components(separatedBy: "\n") {
                    out.append("  \(bodyLine)")
                }
                out.append("  ```")
            }
        }
        out.append("")

        out.append("## \(s.mdDoneHeading)")
        for item in completed.prefix(100) {
            out.append(formatItemBullet(item, checked: true, isFocused: false))
        }

        return out.joined(separator: "\n") + "\n"
    }

    public static func formatDuration(_ seconds: Int) -> String {
        let clamped = max(0, seconds)
        let h = clamped / 3600
        let m = (clamped % 3600) / 60
        let s = clamped % 60
        if h > 0 { return "\(h)h \(m)m" }
        if m > 0 { return "\(m)m" }
        if s > 0 { return "\(s)s" }
        return "0m"
    }

    private static func formatItemBullet(_ item: OrbitItem, checked: Bool, isFocused: Bool) -> String {
        let box = checked ? "[x]" : "[ ]"
        var parts: [String] = ["- \(box)"]
        if isFocused { parts.append("◉") }
        if let pTag = item.priority.shortTag { parts.append("[\(pTag)]") }
        parts.append(item.title)

        var suffixes: [String] = []
        if item.focusSeconds > 0 {
            suffixes.append(item.formattedFocusDuration)
        }
        if let badge = item.context?.displayBadge {
            suffixes.append(badge)
        }
        if !item.tags.isEmpty {
            suffixes.append(item.tags.map { "#\($0)" }.joined(separator: " "))
        }
        if !suffixes.isEmpty {
            parts.append("— _\(suffixes.joined(separator: " · "))_")
        }
        return parts.joined(separator: " ")
    }
}
