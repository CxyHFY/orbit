import Foundation

public struct GitContext: Equatable, Sendable {
    public let repo: String
    public let branch: String
    public let rootPath: String

    public init(repo: String, branch: String, rootPath: String) {
        self.repo = repo
        self.branch = branch
        self.rootPath = rootPath
    }
}

public enum GitContextDetector {
    public static func detect(at directory: URL) -> GitContext? {
        let fm = FileManager.default
        var current = directory.standardizedFileURL

        while true {
            let dotGit = current.appendingPathComponent(".git")
            var isDir: ObjCBool = false
            if fm.fileExists(atPath: dotGit.path, isDirectory: &isDir) {
                let repoName = current.lastPathComponent
                let headURL: URL
                if isDir.boolValue {
                    headURL = dotGit.appendingPathComponent("HEAD")
                } else if let gitFile = try? String(contentsOf: dotGit, encoding: .utf8),
                          let resolved = resolveGitDir(from: gitFile, relativeTo: current) {
                    headURL = resolved.appendingPathComponent("HEAD")
                } else {
                    return GitContext(repo: repoName, branch: "HEAD", rootPath: current.path)
                }

                let branch = parseBranch(from: headURL) ?? "HEAD"
                return GitContext(repo: repoName, branch: branch, rootPath: current.path)
            }

            let parent = current.deletingLastPathComponent()
            if parent.path == current.path {
                return nil
            }
            current = parent
        }
    }

    private static func resolveGitDir(from content: String, relativeTo base: URL) -> URL? {
        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("gitdir:") {
                let rawPath = trimmed.dropFirst("gitdir:".count).trimmingCharacters(in: .whitespaces)
                if rawPath.hasPrefix("/") {
                    return URL(fileURLWithPath: rawPath).standardizedFileURL
                }
                return base.appendingPathComponent(rawPath).standardizedFileURL
            }
        }
        return nil
    }

    private static func parseBranch(from headURL: URL) -> String? {
        guard let raw = try? String(contentsOf: headURL, encoding: .utf8) else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasPrefix("ref: refs/heads/") {
            return String(trimmed.dropFirst("ref: refs/heads/".count))
        }
        if trimmed.hasPrefix("ref: ") {
            return URL(fileURLWithPath: String(trimmed.dropFirst("ref: ".count))).lastPathComponent
        }
        if trimmed.count >= 7 {
            return String(trimmed.prefix(7))
        }
        return nil
    }
}
