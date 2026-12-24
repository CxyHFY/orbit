import Foundation
import OrbitCore

@main
struct OrbitCLI {
    static func main() {
        let args = Array(CommandLine.arguments.dropFirst())
        let command = args.first?.lowercased() ?? "ls"
        let rest = Array(args.dropFirst())

        let store = OrbitStore()

        do {
            switch command {
            case "add", "a":
                try runAdd(args: rest, store: store, defaultKind: .task)
            case "note", "n":
                try runAdd(args: rest, store: store, defaultKind: .note)
            case "snip", "s":
                try runAdd(args: rest, store: store, defaultKind: .snippet)
            case "ls", "list":
                try runList(args: rest, store: store)
            case "focus", "f":
                try runFocus(args: rest, store: store)
            case "done", "d", "check":
                try runDone(args: rest, store: store)
            case "standup", "report":
                try runStandup(store: store)
            case "lang", "language":
                try runLang(args: rest, store: store)
            case "path":
                print(store.vaultURL.path)
            case "version", "-v", "--version":
                print("orbit \(OrbitVersion.current)")
            case "help", "-h", "--help":
                let snapshot = try? store.loadOrCreate()
                print(resolveStrings(for: snapshot).cliUsage)
            default:
                let snapshot = try? store.loadOrCreate()
                let s = resolveStrings(for: snapshot)
                fputs("\(s.cliUnknownCommand(command))\n\n", stderr)
                print(s.cliUsage)
                exit(1)
            }
        } catch {
            fputs("orbit error: \(error.localizedDescription)\n", stderr)
            exit(1)
        }
    }

    private static func resolveLanguage(for snapshot: OrbitSnapshot?) -> AppLanguage {
        if let env = ProcessInfo.processInfo.environment["ORBIT_LANG"],
           let parsed = AppLanguage.fromCLI(env) {
            return parsed
        }
        return snapshot?.settings.language ?? .zhHans
    }

    private static func resolveStrings(for snapshot: OrbitSnapshot?) -> OrbitStrings {
        OrbitStrings(resolveLanguage(for: snapshot))
    }

    private static func runAdd(args: [String], store: OrbitStore, defaultKind: OrbitItemKind) throws {
        var input = args.joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)

        if input.isEmpty && isatty(fileno(stdin)) == 0 {
            let data = FileHandle.standardInput.readDataToEndOfFile()
            input = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
        }

        guard let parsed = OmnibarParser.parse(input, defaultKind: defaultKind) else {
            fputs("Usage: orbit \(defaultKind == .task ? "add" : defaultKind.rawValue) <text>\n", stderr)
            exit(1)
        }

        let cwd = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
        let git = GitContextDetector.detect(at: cwd)
        let context = CaptureContext(
            appName: "Terminal",
            bundleIdentifier: "com.apple.Terminal",
            gitRepo: git?.repo,
            gitBranch: git?.branch,
            workingDirectory: cwd.path
        )

        var snapshot = try store.loadOrCreate()
        let lang = resolveLanguage(for: snapshot)
        let s = OrbitStrings(lang)
        let nextOrder = (snapshot.items.map(\.sortOrder).min() ?? 0) - 1
        let now = Date()

        let item = OrbitItem(
            kind: parsed.kind,
            title: parsed.title,
            body: parsed.body,
            priority: parsed.priority,
            bucket: parsed.bucket,
            tags: parsed.tags,
            context: context,
            createdAt: now,
            updatedAt: now,
            dueDate: parsed.dueDate,
            sortOrder: nextOrder
        )

        snapshot.items.insert(item, at: 0)
        if parsed.startFocusImmediately && item.kind == .task {
            snapshot.focusSession.activeItemID = item.id
            snapshot.focusSession.elapsedSeconds = 0
            snapshot.focusSession.isRunning = true
            snapshot.focusSession.lastTickAt = now
        }

        try store.save(snapshot, notify: true)

        let badge = item.context?.displayBadge.map { "  [\($0)]" } ?? ""
        let priority = item.priority.shortTag.map { " [\($0)]" } ?? ""
        print(s.cliAdded(
            kind: item.kind.localizedName(in: lang),
            code: item.shortCode,
            priority: priority,
            title: item.title,
            badge: badge
        ))
        if parsed.startFocusImmediately && item.kind == .task {
            print(s.cliPromotedFocus)
        }
    }

    private static func runList(args: [String], store: OrbitStore) throws {
        let snapshot = try store.loadOrCreate()
        let s = resolveStrings(for: snapshot)
        let showAll = args.contains("--all") || args.contains("-a")
        let showStream = args.contains("--stream") || args.contains("--notes")
        let showDone = args.contains("--done")

        let activeFocusID = snapshot.focusSession.activeItemID

        if showStream {
            let stream = snapshot.items.filter { $0.kind != .task }.sorted { $0.createdAt > $1.createdAt }
            printHeader("\(s.mdStreamHeading) (\(stream.count))")
            for item in stream { printItemRow(item, isFocused: false) }
            if stream.isEmpty { print(s.cliEmpty) }
            return
        }

        if showDone {
            let done = snapshot.items.filter { $0.kind == .task && $0.isCompleted }
                .sorted { ($0.completedAt ?? $0.updatedAt) > ($1.completedAt ?? $1.updatedAt) }
            printHeader("\(s.mdDoneHeading) (\(done.count))")
            for item in done.prefix(50) { printItemRow(item, isFocused: false) }
            if done.isEmpty { print(s.cliEmpty) }
            return
        }

        let today = snapshot.items.filter { $0.kind == .task && !$0.isCompleted && $0.bucket == .today }
            .sorted {
                if $0.id == activeFocusID { return true }
                if $1.id == activeFocusID { return false }
                if $0.priority != $1.priority { return $0.priority > $1.priority }
                return $0.sortOrder < $1.sortOrder
            }
        let floating = snapshot.items.filter { $0.kind == .task && !$0.isCompleted && $0.bucket == .float }
            .sorted { $0.sortOrder < $1.sortOrder }

        printHeader("\(s.mdTodayHeading) (\(today.count))")
        if today.isEmpty {
            print(s.cliQueueClear)
        } else {
            for item in today {
                printItemRow(item, isFocused: item.id == activeFocusID)
            }
        }

        if showAll && !floating.isEmpty {
            print("")
            printHeader("\(s.mdFloatHeading) (\(floating.count))")
            for item in floating {
                printItemRow(item, isFocused: false)
            }
        }

        if showAll {
            let stream = snapshot.items.filter { $0.kind != .task }.sorted { $0.createdAt > $1.createdAt }
            if !stream.isEmpty {
                print("")
                printHeader("\(s.mdStreamHeading) (\(stream.count))")
                for item in stream.prefix(20) {
                    printItemRow(item, isFocused: false)
                }
            }
        }
    }

    private static func runFocus(args: [String], store: OrbitStore) throws {
        var snapshot = try store.loadOrCreate()
        let s = resolveStrings(for: snapshot)
        guard let query = args.first, !query.isEmpty else {
            guard let activeID = snapshot.focusSession.activeItemID,
                  let item = snapshot.items.first(where: { $0.id == activeID }) else {
                print(s.cliNoActiveFocus)
                return
            }
            let status = snapshot.focusSession.isRunning ? s.cliStatusRunning : s.cliStatusPaused
            print("◉ [\(status)] \(item.shortCode)  \(item.title)  (\(snapshot.focusSession.formattedClock))")
            return
        }

        guard let idx = matchItemIndex(in: snapshot.items, query: query, requireTask: true) else {
            fputs("\(s.cliNoMatch(query))\n", stderr)
            exit(1)
        }
        snapshot.items[idx].bucket = .today
        snapshot.items[idx].isCompleted = false
        snapshot.items[idx].updatedAt = Date()
        snapshot.focusSession.activeItemID = snapshot.items[idx].id
        snapshot.focusSession.elapsedSeconds = 0
        snapshot.focusSession.isRunning = true
        snapshot.focusSession.lastTickAt = Date()
        try store.save(snapshot, notify: true)
        print(s.cliFocusing(code: snapshot.items[idx].shortCode, title: snapshot.items[idx].title))
    }

    private static func runDone(args: [String], store: OrbitStore) throws {
        var snapshot = try store.loadOrCreate()
        let s = resolveStrings(for: snapshot)
        guard let query = args.first, !query.isEmpty else {
            fputs("Usage: orbit done <id>\n", stderr)
            exit(1)
        }
        guard let idx = matchItemIndex(in: snapshot.items, query: query, requireTask: true) else {
            fputs("\(s.cliNoMatch(query))\n", stderr)
            exit(1)
        }
        let now = Date()
        snapshot.items[idx].isCompleted = true
        snapshot.items[idx].completedAt = now
        snapshot.items[idx].updatedAt = now
        if snapshot.focusSession.activeItemID == snapshot.items[idx].id {
            snapshot.focusSession.isRunning = false
            snapshot.focusSession.activeItemID = snapshot.items.first(where: {
                $0.kind == .task && !$0.isCompleted && $0.bucket == .today && $0.id != snapshot.items[idx].id
            })?.id
            snapshot.focusSession.elapsedSeconds = 0
        }
        try store.save(snapshot, notify: true)
        print(s.cliCompleted(code: snapshot.items[idx].shortCode, title: snapshot.items[idx].title))
    }

    private static func runStandup(store: OrbitStore) throws {
        let snapshot = try store.loadOrCreate()
        let lang = resolveLanguage(for: snapshot)
        print(StandupFormatter.formatDailyMarkdown(snapshot: snapshot, date: Date(), language: lang), terminator: "")
    }

    private static func runLang(args: [String], store: OrbitStore) throws {
        var snapshot = try store.loadOrCreate()
        let currentStrings = resolveStrings(for: snapshot)
        guard let raw = args.first, !raw.isEmpty else {
            print(currentStrings.cliCurrentLanguage(snapshot.settings.language))
            return
        }
        guard let target = AppLanguage.fromCLI(raw) else {
            fputs("\(currentStrings.cliInvalidLanguage(raw))\n", stderr)
            exit(1)
        }
        snapshot.settings.language = target
        try store.save(snapshot, notify: true)
        print(OrbitStrings(target).cliLanguageSwitched(target))
    }

    private static func matchItemIndex(in items: [OrbitItem], query: String, requireTask: Bool) -> Int? {
        let needle = query.lowercased()
        if let idx = items.firstIndex(where: { item in
            (!requireTask || (item.kind == .task && !item.isCompleted)) &&
            item.shortCode.lowercased().hasPrefix(needle)
        }) {
            return idx
        }
        return items.firstIndex(where: { item in
            (!requireTask || (item.kind == .task && !item.isCompleted)) &&
            item.title.lowercased().contains(needle)
        })
    }

    private static func printHeader(_ title: String) {
        if isatty(fileno(stdout)) != 0 {
            print("\u{001B}[1;36m\(title)\u{001B}[0m")
        } else {
            print(title)
        }
    }

    private static func printItemRow(_ item: OrbitItem, isFocused: Bool) {
        let mark: String
        if item.kind == .snippet {
            mark = "$"
        } else if item.kind == .note {
            mark = "·"
        } else if item.isCompleted {
            mark = "✓"
        } else if isFocused {
            mark = "◉"
        } else {
            mark = "○"
        }

        let priority = item.priority.shortTag.map { " [\($0)]" } ?? ""
        let tags = item.tags.isEmpty ? "" : " " + item.tags.map { "#\($0)" }.joined(separator: " ")
        let badge = item.context?.displayBadge.map { "  (\($0))" } ?? ""
        print("  \(mark) \(item.shortCode)\(priority)  \(item.title)\(tags)\(badge)")
    }
}
