import Foundation

public struct CaptureContext: Codable, Equatable, Sendable {
    public var appName: String?
    public var bundleIdentifier: String?
    public var windowTitle: String?
    public var gitRepo: String?
    public var gitBranch: String?
    public var workingDirectory: String?

    public init(
        appName: String? = nil,
        bundleIdentifier: String? = nil,
        windowTitle: String? = nil,
        gitRepo: String? = nil,
        gitBranch: String? = nil,
        workingDirectory: String? = nil
    ) {
        self.appName = appName
        self.bundleIdentifier = bundleIdentifier
        self.windowTitle = windowTitle
        self.gitRepo = gitRepo
        self.gitBranch = gitBranch
        self.workingDirectory = workingDirectory
    }

    public var displayBadge: String? {
        if let repo = nonEmpty(gitRepo) {
            if let branch = nonEmpty(gitBranch) {
                return "\(repo)@\(branch)"
            }
            return repo
        }
        if let app = nonEmpty(appName) {
            if let title = nonEmpty(windowTitle) {
                let trimmed = Self.trimWindowTitle(title, appName: app)
                if !trimmed.isEmpty {
                    return "\(app) · \(trimmed)"
                }
            }
            return app
        }
        if let title = nonEmpty(windowTitle) {
            return Self.trimWindowTitle(title, appName: nil)
        }
        return nil
    }

    public var contextFilterKey: String? {
        if let repo = nonEmpty(gitRepo) { return repo }
        return nonEmpty(appName)
    }

    public var isEmpty: Bool {
        nonEmpty(appName) == nil &&
        nonEmpty(windowTitle) == nil &&
        nonEmpty(gitRepo) == nil &&
        nonEmpty(workingDirectory) == nil
    }

    private func nonEmpty(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else {
            return nil
        }
        return trimmed
    }

    private static func trimWindowTitle(_ title: String, appName: String?) -> String {
        var result = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if let app = appName, result == app {
            return ""
        }
        for sep in [" — ", " - ", " | "] {
            let parts = result.components(separatedBy: sep)
            if parts.count >= 2, let first = parts.first, !first.trimmingCharacters(in: .whitespaces).isEmpty {
                result = first.trimmingCharacters(in: .whitespaces)
                break
            }
        }
        if result.count > 26 {
            let index = result.index(result.startIndex, offsetBy: 25)
            return String(result[..<index]) + "…"
        }
        return result
    }
}
