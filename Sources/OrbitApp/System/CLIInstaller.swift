import Foundation

enum CLIInstaller {
    enum InstallerError: LocalizedError {
        case bundledBinaryMissing

        var errorDescription: String? {
            switch self {
            case .bundledBinaryMissing:
                return "Bundled orbit CLI binary not found"
            }
        }
    }

    static var installURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".local/bin/orbit", isDirectory: false)
    }

    static var bundledCLIURL: URL? {
        let fm = FileManager.default
        let inHelpers = Bundle.main.bundleURL
            .appendingPathComponent("Contents/Helpers/orbit", isDirectory: false)
        if fm.isExecutableFile(atPath: inHelpers.path) {
            return inHelpers
        }

        if let exeURL = Bundle.main.executableURL {
            let sibling = exeURL.deletingLastPathComponent()
                .appendingPathComponent("orbit", isDirectory: false)
            if fm.isExecutableFile(atPath: sibling.path) {
                return sibling
            }
        }
        return nil
    }

    static var isInstalled: Bool {
        let fm = FileManager.default
        let target = installURL.path
        guard fm.isExecutableFile(atPath: target) else { return false }
        let resolved = installURL.resolvingSymlinksInPath().standardizedFileURL.path
        if let bundled = bundledCLIURL?.standardizedFileURL.path {
            return resolved == bundled
        }
        return true
    }

    @discardableResult
    static func install() throws -> URL {
        guard let source = bundledCLIURL else {
            throw InstallerError.bundledBinaryMissing
        }
        let fm = FileManager.default
        let dest = installURL
        let binDir = dest.deletingLastPathComponent()
        try fm.createDirectory(at: binDir, withIntermediateDirectories: true)

        if (try? fm.attributesOfItem(atPath: dest.path)) != nil {
            try fm.removeItem(at: dest)
        }
        try fm.createSymbolicLink(at: dest, withDestinationURL: source)
        return dest
    }
}
