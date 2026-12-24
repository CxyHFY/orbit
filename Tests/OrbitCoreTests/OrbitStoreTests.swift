import Foundation
import Testing
@testable import OrbitCore

struct OrbitStoreTests {
    @Test func seedsLoadsPersistsAndMirrorsMarkdown() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("orbit-test-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let store = OrbitStore(vaultURL: tempDir)
        var snapshot = try store.loadOrCreate()
        #expect(!snapshot.items.isEmpty)
        #expect(!snapshot.scratchTabs.isEmpty)

        let newItem = OrbitItem(
            kind: .task,
            title: "Verify atomic write",
            priority: .high,
            bucket: .today,
            tags: ["core"]
        )
        snapshot.items.append(newItem)
        try store.save(snapshot, notify: false)

        let reloaded = try store.load()
        #expect(reloaded.items.contains(where: { $0.id == newItem.id }))

        let tasksMD = try String(contentsOf: tempDir.appendingPathComponent("tasks.md"), encoding: .utf8)
        #expect(tasksMD.contains("Verify atomic write"))
        #expect(tasksMD.contains("#core"))

        let mainScratchMD = try String(contentsOf: tempDir.appendingPathComponent("scratch/主草稿.md"), encoding: .utf8)
        #expect(!mainScratchMD.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        #expect(mainScratchMD.contains("今日排查与随手记"))

        let dailyFiles = try FileManager.default.contentsOfDirectory(
            at: tempDir.appendingPathComponent("daily"),
            includingPropertiesForKeys: nil
        )
        #expect(dailyFiles.count == 1)
    }
}
