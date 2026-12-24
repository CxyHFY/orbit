import Foundation

public enum FocusMode: String, Codable, Sendable, CaseIterable {
    case pomodoro
    case stopwatch

    public var displayName: String {
        localizedName(in: .zhHans)
    }

    public func localizedName(in lang: AppLanguage) -> String {
        let s = OrbitStrings(lang)
        switch self {
        case .pomodoro: return s.focusModePomodoro
        case .stopwatch: return s.focusModeStopwatch
        }
    }
}

public struct FocusSession: Codable, Equatable, Sendable {
    public var activeItemID: UUID?
    public var mode: FocusMode
    public var targetSeconds: Int
    public var elapsedSeconds: Int
    public var isRunning: Bool
    public var lastTickAt: Date?

    public init(
        activeItemID: UUID? = nil,
        mode: FocusMode = .pomodoro,
        targetSeconds: Int = 25 * 60,
        elapsedSeconds: Int = 0,
        isRunning: Bool = false,
        lastTickAt: Date? = nil
    ) {
        self.activeItemID = activeItemID
        self.mode = mode
        self.targetSeconds = max(60, targetSeconds)
        self.elapsedSeconds = max(0, elapsedSeconds)
        self.isRunning = isRunning
        self.lastTickAt = lastTickAt
    }

    public var remainingSeconds: Int {
        max(0, targetSeconds - elapsedSeconds)
    }

    public var progress: Double {
        switch mode {
        case .pomodoro:
            guard targetSeconds > 0 else { return 0 }
            return min(1.0, max(0.0, Double(elapsedSeconds) / Double(targetSeconds)))
        case .stopwatch:
            // Smooth orbital revolution every 60 seconds in open flow mode
            return Double(elapsedSeconds % 60) / 60.0
        }
    }

    public var formattedClock: String {
        let value = (mode == .pomodoro) ? remainingSeconds : elapsedSeconds
        let hours = value / 3600
        let minutes = (value % 3600) / 60
        let seconds = value % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    public var compactClock: String {
        let value = (mode == .pomodoro) ? remainingSeconds : elapsedSeconds
        let minutes = value / 60
        let seconds = value % 60
        if minutes >= 60 {
            return "\(minutes / 60)h\(minutes % 60)m"
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
