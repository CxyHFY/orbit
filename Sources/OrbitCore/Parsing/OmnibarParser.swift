import Foundation

public struct ParsedCapture: Equatable, Sendable {
    public var kind: OrbitItemKind
    public var title: String
    public var body: String
    public var priority: OrbitPriority
    public var bucket: OrbitBucket
    public var dueDate: Date?
    public var tags: [String]
    public var startFocusImmediately: Bool

    public init(
        kind: OrbitItemKind = .task,
        title: String,
        body: String = "",
        priority: OrbitPriority = .none,
        bucket: OrbitBucket = .today,
        dueDate: Date? = nil,
        tags: [String] = [],
        startFocusImmediately: Bool = false
    ) {
        self.kind = kind
        self.title = title
        self.body = body
        self.priority = priority
        self.bucket = bucket
        self.dueDate = dueDate
        self.tags = tags
        self.startFocusImmediately = startFocusImmediately
    }
}

public enum OmnibarParser {
    public static func parse(
        _ rawInput: String,
        defaultKind: OrbitItemKind? = nil,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> ParsedCapture? {
        let normalized = rawInput.replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        let lines = normalized.components(separatedBy: "\n")
        guard let firstNonEmptyIndex = lines.firstIndex(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) else {
            return nil
        }

        var firstLine = lines[firstNonEmptyIndex].trimmingCharacters(in: .whitespaces)
        let remainingLines = Array(lines[(firstNonEmptyIndex + 1)...])
        var body = remainingLines.joined(separator: "\n").trimmingCharacters(in: .newlines)

        var kind: OrbitItemKind = defaultKind ?? .task
        var explicitKind = (defaultKind != nil)

        // Check code / snippet / note prefixes
        if firstLine.hasPrefix("$ ") {
            kind = .snippet
            explicitKind = true
            firstLine = String(firstLine.dropFirst(2)).trimmingCharacters(in: .whitespaces)
        } else if firstLine.hasPrefix("```") {
            kind = .snippet
            explicitKind = true
            let afterFence = String(firstLine.dropFirst(3)).trimmingCharacters(in: .whitespaces)
            var cleanedBodyLines = remainingLines
            if let lastIdx = cleanedBodyLines.lastIndex(where: { $0.trimmingCharacters(in: .whitespaces) == "```" }) {
                cleanedBodyLines.remove(at: lastIdx)
            }
            if !afterFence.isEmpty && cleanedBodyLines.isEmpty {
                firstLine = afterFence
            } else if let firstCodeLine = cleanedBodyLines.first(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) {
                firstLine = firstCodeLine.trimmingCharacters(in: .whitespaces)
                body = cleanedBodyLines.joined(separator: "\n").trimmingCharacters(in: .newlines)
            }
        } else if firstLine.count >= 2 && firstLine.hasPrefix("`") && firstLine.hasSuffix("`") && !firstLine.dropFirst().dropLast().contains("`") {
            kind = .snippet
            explicitKind = true
            firstLine = String(firstLine.dropFirst().dropLast()).trimmingCharacters(in: .whitespaces)
        } else if firstLine.hasPrefix(". ") {
            kind = .note
            explicitKind = true
            firstLine = String(firstLine.dropFirst(2)).trimmingCharacters(in: .whitespaces)
        } else if let range = firstLine.range(of: #"^(note|n|笔记|筆記)[:：]\s*"#, options: [.regularExpression, .caseInsensitive]) {
            kind = .note
            explicitKind = true
            firstLine = String(firstLine[range.upperBound...]).trimmingCharacters(in: .whitespaces)
        } else if let range = firstLine.range(of: #"^(code|cmd|snip|代码|代碼|命令)[:：]\s*"#, options: [.regularExpression, .caseInsensitive]) {
            kind = .snippet
            explicitKind = true
            firstLine = String(firstLine[range.upperBound...]).trimmingCharacters(in: .whitespaces)
        }

        if !explicitKind && !body.isEmpty && looksLikeCode(firstLine + "\n" + body) {
            kind = .snippet
        }

        var working = firstLine
        var priority: OrbitPriority = .none
        var bucket: OrbitBucket = .today
        var dueDate: Date?
        var startFocusImmediately = false
        var tags: [String] = []

        // 1. Extract hashtags (#tag / ＃标签), supporting no-space CJK input while skipping URL fragments, C#, and hex colors
        tags = extractTags(from: &working)

        // 2. For non-snippets, extract !priority BEFORE @time/@orbit so "!1@明天" strips "!1" cleanly first
        if kind != .snippet {
            let todayStart = calendar.startOfDay(for: now)

            // Priority directives (!1 / ！1 / !! / ！！ / !!! / ！！！ -> high, !2 / ！2 -> medium, !3 / ！3 -> low)
            // Never strips a lone trailing `!` / `！` so normal sentences like "搞定了！" remain untouched.
            if removeMatches(in: &working, pattern: #"(?:[!！]1(?![0-9])|[!！]{2,3})"#) > 0 {
                priority = .high
            }
            if removeMatches(in: &working, pattern: #"[!！]2(?![0-9])"#) > 0, priority < .medium {
                priority = .medium
            }
            if removeMatches(in: &working, pattern: #"[!！]3(?![0-9])"#) > 0, priority == .none {
                priority = .low
            }

            // Focus / now directives
            if removeMatches(
                in: &working,
                pattern: #"(?<![a-zA-Z0-9])[@＠](?:(?:now|focus)(?![a-zA-Z0-9.])|现在|現在|专注|專注|立刻|马上|馬上)"#,
                caseInsensitive: true
            ) > 0 {
                bucket = .today
                startFocusImmediately = true
            }

            // Today directives
            if removeMatches(
                in: &working,
                pattern: #"(?<![a-zA-Z0-9])[@＠](?:today(?![a-zA-Z0-9.])|今天|今日)"#,
                caseInsensitive: true
            ) > 0 {
                bucket = .today
                dueDate = todayStart
            }

            // Tomorrow directives
            if removeMatches(
                in: &working,
                pattern: #"(?<![a-zA-Z0-9])[@＠](?:(?:tmr|tomorrow)(?![a-zA-Z0-9.])|明天|明日)"#,
                caseInsensitive: true
            ) > 0 {
                bucket = .today
                dueDate = calendar.date(byAdding: .day, value: 1, to: todayStart)
            }

            // Day after tomorrow directives
            if removeMatches(
                in: &working,
                pattern: #"(?<![a-zA-Z0-9])[@＠](?:后天|後天)"#,
                caseInsensitive: true
            ) > 0 {
                bucket = .today
                dueDate = calendar.date(byAdding: .day, value: 2, to: todayStart)
            }

            // Float / later directives
            if removeMatches(
                in: &working,
                pattern: #"(?<![a-zA-Z0-9])[@＠](?:(?:float|later|inbox)(?![a-zA-Z0-9.])|稍后|稍後|浮流|以后|以後|待定)"#,
                caseInsensitive: true
            ) > 0 {
                bucket = .float
                startFocusImmediately = false
            }
        }

        // Collapse multiple spaces left behind after directive removal
        let cleanedTitle = working
            .replacingOccurrences(of: #"\s{2,}"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let finalTitle: String
        if !cleanedTitle.isEmpty {
            finalTitle = cleanedTitle
        } else if !body.isEmpty {
            let firstBodyLine = body.components(separatedBy: "\n").first ?? ""
            finalTitle = firstBodyLine.trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            return nil
        }

        return ParsedCapture(
            kind: kind,
            title: finalTitle,
            body: body,
            priority: priority,
            bucket: bucket,
            dueDate: dueDate,
            tags: tags,
            startFocusImmediately: startFocusImmediately
        )
    }

    private static func extractTags(from text: inout String) -> [String] {
        let pattern = #"(?<![a-zA-Z0-9/:.])[#＃]([\p{L}\p{N}_-]+)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let nsRange = NSRange(text.startIndex..., in: text)
        let matches = regex.matches(in: text, range: nsRange)
        guard !matches.isEmpty else { return [] }

        var seen = Set<String>()
        var extracted: [String] = []
        var rangesToRemove: [NSRange] = []

        for match in matches {
            guard let tagRange = Range(match.range(at: 1), in: text) else { continue }
            let rawTag = String(text[tagRange])
            if rawTag.count == 6 && rawTag.allSatisfy({ $0.isHexDigit }) {
                continue
            }
            let normalized = normalizeTag(rawTag)
            if !normalized.isEmpty && seen.insert(normalized).inserted {
                extracted.append(normalized)
            }
            rangesToRemove.append(match.range)
        }

        for r in rangesToRemove.reversed() {
            if let swiftRange = Range(r, in: text) {
                text.replaceSubrange(swiftRange, with: " ")
            }
        }
        return extracted
    }

    @discardableResult
    private static func removeMatches(in text: inout String, pattern: String, caseInsensitive: Bool = false) -> Int {
        let options: NSRegularExpression.Options = caseInsensitive ? [.caseInsensitive] : []
        guard let regex = try? NSRegularExpression(pattern: pattern, options: options) else { return 0 }
        let nsRange = NSRange(text.startIndex..., in: text)
        let matches = regex.matches(in: text, range: nsRange)
        guard !matches.isEmpty else { return 0 }
        for match in matches.reversed() {
            if let swiftRange = Range(match.range, in: text) {
                text.replaceSubrange(swiftRange, with: " ")
            }
        }
        return matches.count
    }

    private static func normalizeTag(_ raw: String) -> String {
        let isASCII = raw.unicodeScalars.allSatisfy { $0.isASCII }
        return isASCII ? raw.lowercased() : raw
    }

    private static func looksLikeCode(_ text: String) -> Bool {
        let indicators = ["func ", "struct ", "class ", "import ", "const ", "let ", "var ", "return ", "SELECT ", "curl ", "docker ", "git ", "=>", "{", "}", "();"]
        let matchCount = indicators.reduce(0) { count, token in
            count + (text.contains(token) ? 1 : 0)
        }
        return matchCount >= 2
    }
}
