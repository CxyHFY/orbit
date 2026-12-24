import Foundation

public final class OrbitStore: @unchecked Sendable {
    public static let changeNotification = Notification.Name("\(OrbitVersion.bundleIdentifier).storeDidChange")

    public let vaultURL: URL
    public let snapshotURL: URL

    private let fileManager = FileManager.default
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    private let queue = DispatchQueue(label: "\(OrbitVersion.bundleIdentifier).store.io", qos: .utility)

    public init(vaultURL: URL = OrbitStore.defaultVaultURL()) {
        self.vaultURL = vaultURL.standardizedFileURL
        self.snapshotURL = self.vaultURL.appendingPathComponent("orbit.json")

        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        enc.dateEncodingStrategy = .iso8601
        self.encoder = enc

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        self.decoder = dec
    }

    public static func defaultVaultURL() -> URL {
        if let custom = ProcessInfo.processInfo.environment["ORBIT_VAULT_DIR"],
           !custom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let expanded = (custom as NSString).expandingTildeInPath
            return URL(fileURLWithPath: expanded, isDirectory: true).standardizedFileURL
        }
        return FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".orbit", isDirectory: true)
            .standardizedFileURL
    }

    public func loadOrCreate() throws -> OrbitSnapshot {
        try ensureDirectories()
        if fileManager.fileExists(atPath: snapshotURL.path) {
            return try load()
        }
        let seed = OrbitSnapshot.seedWelcome()
        try save(seed, notify: false)
        return seed
    }

    public func load() throws -> OrbitSnapshot {
        let data = try Data(contentsOf: snapshotURL)
        return try decoder.decode(OrbitSnapshot.self, from: data)
    }

    public func save(_ snapshot: OrbitSnapshot, notify: Bool = true, mirrorMarkdown: Bool = true) throws {
        var mutable = snapshot
        mutable.updatedAt = Date()
        let encoded = try encoder.encode(mutable)

        try queue.sync {
            try ensureDirectories()
            try encoded.write(to: snapshotURL, options: .atomic)
            if mirrorMarkdown {
                try writeMarkdownMirrors(for: mutable)
            }
        }

        if notify {
            DistributedNotificationCenter.default().postNotificationName(
                Self.changeNotification,
                object: vaultURL.path,
                userInfo: nil,
                deliverImmediately: true
            )
        }
    }

    private func ensureDirectories() throws {
        try fileManager.createDirectory(at: vaultURL, withIntermediateDirectories: true)
        try fileManager.createDirectory(at: vaultURL.appendingPathComponent("scratch", isDirectory: true), withIntermediateDirectories: true)
        try fileManager.createDirectory(at: vaultURL.appendingPathComponent("daily", isDirectory: true), withIntermediateDirectories: true)
    }

    private func writeMarkdownMirrors(for snapshot: OrbitSnapshot) throws {
        // 1. Unified tasks.md mirror
        let tasksMarkdown = StandupFormatter.formatTasksMirror(snapshot: snapshot)
        try Data(tasksMarkdown.utf8).write(
            to: vaultURL.appendingPathComponent("tasks.md"),
            options: .atomic
        )

        // 2. Scratchpad tabs -> ~/.orbit/scratch/*.md
        let scratchDir = vaultURL.appendingPathComponent("scratch", isDirectory: true)
        var usedNames = Set<String>()
        for tab in snapshot.scratchTabs {
            var fileName = tab.sanitizedFileName
            if !usedNames.insert(fileName).inserted {
                let stem = (fileName as NSString).deletingPathExtension
                fileName = "\(stem)-\(tab.id.uuidString.prefix(4).lowercased()).md"
                usedNames.insert(fileName)
            }
            let targetURL = scratchDir.appendingPathComponent(fileName)
            try Data(tab.content.utf8).write(to: targetURL, options: .atomic)
        }

        // Remove stale scratch markdown files no longer in tabs
        if let existing = try? fileManager.contentsOfDirectory(at: scratchDir, includingPropertiesForKeys: nil) {
            for url in existing where url.pathExtension.lowercased() == "md" {
                if !usedNames.contains(url.lastPathComponent) {
                    try? fileManager.removeItem(at: url)
                }
            }
        }

        // 3. Daily standup log -> ~/.orbit/daily/YYYY-MM-DD.md
        let dayFormatter = DateFormatter()
        dayFormatter.locale = Locale(identifier: "en_US_POSIX")
        dayFormatter.dateFormat = "yyyy-MM-dd"
        let dayName = dayFormatter.string(from: Date())
        let dailyURL = vaultURL.appendingPathComponent("daily", isDirectory: true)
            .appendingPathComponent("\(dayName).md")
        let dailyMarkdown = StandupFormatter.formatDailyMarkdown(snapshot: snapshot, date: Date())
        try Data(dailyMarkdown.utf8).write(to: dailyURL, options: .atomic)
    }
}
