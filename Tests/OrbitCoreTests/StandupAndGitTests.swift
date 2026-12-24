import Foundation
import Testing
@testable import OrbitCore

struct StandupAndGitTests {
    @Test func detectsStandardGitRepositoryAndBranch() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("orbit-git-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let repoDir = tempDir.appendingPathComponent("awesome-api", isDirectory: true)
        let subDir = repoDir.appendingPathComponent("Sources/Core", isDirectory: true)
        let gitDir = repoDir.appendingPathComponent(".git", isDirectory: true)
        try FileManager.default.createDirectory(at: subDir, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: gitDir, withIntermediateDirectories: true)
        try Data("ref: refs/heads/feat/liquid-glass\n".utf8).write(to: gitDir.appendingPathComponent("HEAD"))

        let detected = GitContextDetector.detect(at: subDir)
        #expect(detected?.repo == "awesome-api")
        #expect(detected?.branch == "feat/liquid-glass")
    }

    @Test func formatsDailyStandupWithFocusTimeAndCompletedItems() {
        let now = Date()
        let doneTask = OrbitItem(
            kind: .task,
            title: "Ship Liquid Glass panel",
            priority: .high,
            bucket: .today,
            tags: ["ui"],
            context: CaptureContext(appName: "Cursor", gitRepo: "orbit", gitBranch: "main"),
            isCompleted: true,
            createdAt: now,
            updatedAt: now,
            completedAt: now,
            focusSeconds: 1800
        )
        let activeTask = OrbitItem(
            kind: .task,
            title: "Wire Carbon hotkey",
            priority: .medium,
            bucket: .today,
            createdAt: now,
            updatedAt: now,
            focusSeconds: 600
        )
        let snapshot = OrbitSnapshot(
            items: [doneTask, activeTask],
            focusSession: FocusSession(activeItemID: activeTask.id)
        )

        let md = StandupFormatter.formatDailyMarkdown(snapshot: snapshot, date: now, language: .en)
        #expect(md.contains("**Completed:** 1"))
        #expect(md.contains("**Total Focus:** 40m"))
        #expect(md.contains("[x] [P1] Ship Liquid Glass panel"))
        #expect(md.contains("orbit@main"))
        #expect(md.contains("◉ [P2] Wire Carbon hotkey"))

        let zhMD = StandupFormatter.formatDailyMarkdown(snapshot: snapshot, date: now)
        #expect(zhMD.contains("# Orbit 每日站会记录"))
        #expect(zhMD.contains("**已完成:** 1"))
        #expect(zhMD.contains("**累计专注:** 40m"))
    }
}
