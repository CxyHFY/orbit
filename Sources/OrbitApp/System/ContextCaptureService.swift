import AppKit
import CoreGraphics
import OrbitCore

@MainActor
enum ContextCaptureService {
    static func captureFrontmostContext() -> CaptureContext? {
        guard let app = NSWorkspace.shared.frontmostApplication else { return nil }
        let myBundle = Bundle.main.bundleIdentifier
        if let myBundle, app.bundleIdentifier == myBundle {
            return nil
        }

        let appName = app.localizedName
        let bundleID = app.bundleIdentifier
        let pid = app.processIdentifier
        let windowTitle = fetchFrontWindowTitle(for: pid)

        let ctx = CaptureContext(
            appName: appName,
            bundleIdentifier: bundleID,
            windowTitle: windowTitle
        )
        return ctx.isEmpty ? nil : ctx
    }

    private static func fetchFrontWindowTitle(for pid: pid_t) -> String? {
        guard let list = CGWindowListCopyWindowInfo(
            [.optionOnScreenOnly, .excludeDesktopElements],
            kCGNullWindowID
        ) as? [[String: Any]] else {
            return nil
        }

        for entry in list {
            guard let ownerPID = entry[kCGWindowOwnerPID as String] as? pid_t,
                  ownerPID == pid,
                  let layer = entry[kCGWindowLayer as String] as? Int,
                  layer == 0 else {
                continue
            }
            if let name = entry[kCGWindowName as String] as? String {
                let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    return trimmed
                }
            }
        }
        return nil
    }
}
