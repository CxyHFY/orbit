import Foundation

public enum OrbitItemKind: String, Codable, Sendable, CaseIterable {
    case task
    case note
    case snippet

    public var displayName: String {
        localizedName(in: .zhHans)
    }

    public func localizedName(in lang: AppLanguage) -> String {
        let s = OrbitStrings(lang)
        switch self {
        case .task: return s.kindTask
        case .note: return s.kindNote
        case .snippet: return s.kindSnippet
        }
    }

    public var symbolName: String {
        switch self {
        case .task: return "circle"
        case .note: return "note.text"
        case .snippet: return "chevron.left.forwardslash.chevron.right"
        }
    }
}

public enum OrbitPriority: Int, Codable, Sendable, CaseIterable, Comparable {
    case none = 0
    case low = 1
    case medium = 2
    case high = 3

    public static func < (lhs: OrbitPriority, rhs: OrbitPriority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    public var displayName: String {
        localizedName(in: .zhHans)
    }

    public func localizedName(in lang: AppLanguage) -> String {
        let s = OrbitStrings(lang)
        switch self {
        case .none: return s.priorityNone
        case .low: return s.priorityLow
        case .medium: return s.priorityMedium
        case .high: return s.priorityHigh
        }
    }

    public var shortTag: String? {
        switch self {
        case .none: return nil
        case .low: return "P3"
        case .medium: return "P2"
        case .high: return "P1"
        }
    }
}

public enum OrbitBucket: String, Codable, Sendable, CaseIterable {
    case today
    case float
    case archived

    public var displayName: String {
        localizedName(in: .zhHans)
    }

    public func localizedName(in lang: AppLanguage) -> String {
        let s = OrbitStrings(lang)
        switch self {
        case .today: return s.bucketToday
        case .float: return s.bucketFloat
        case .archived: return s.bucketArchived
        }
    }
}

public struct OrbitItem: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var kind: OrbitItemKind
    public var title: String
    public var body: String
    public var priority: OrbitPriority
    public var bucket: OrbitBucket
    public var tags: [String]
    public var context: CaptureContext?
    public var isCompleted: Bool
    public var isPinned: Bool
    public var createdAt: Date
    public var updatedAt: Date
    public var completedAt: Date?
    public var dueDate: Date?
    public var focusSeconds: Int
    public var sortOrder: Int

    public init(
        id: UUID = UUID(),
        kind: OrbitItemKind = .task,
        title: String,
        body: String = "",
        priority: OrbitPriority = .none,
        bucket: OrbitBucket = .today,
        tags: [String] = [],
        context: CaptureContext? = nil,
        isCompleted: Bool = false,
        isPinned: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        completedAt: Date? = nil,
        dueDate: Date? = nil,
        focusSeconds: Int = 0,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.body = body
        self.priority = priority
        self.bucket = bucket
        self.tags = tags
        self.context = context
        self.isCompleted = isCompleted
        self.isPinned = isPinned
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.completedAt = completedAt
        self.dueDate = dueDate
        self.focusSeconds = focusSeconds
        self.sortOrder = sortOrder
    }

    public var shortCode: String {
        let raw = id.uuidString.replacingOccurrences(of: "-", with: "")
        return String(raw.prefix(6)).uppercased()
    }

    public func isRolledOver(relativeTo now: Date = Date(), calendar: Calendar = .current) -> Bool {
        guard kind == .task, !isCompleted, bucket == .today else { return false }
        let startOfToday = calendar.startOfDay(for: now)
        if let due = dueDate, calendar.startOfDay(for: due) > startOfToday {
            return false
        }
        return createdAt < startOfToday
    }

    public var isRolledOver: Bool {
        isRolledOver(relativeTo: Date())
    }

    public var formattedFocusDuration: String {
        let total = max(0, focusSeconds)
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        if minutes > 0 {
            return "\(minutes)m"
        }
        if seconds > 0 {
            return "\(seconds)s"
        }
        return "0m"
    }
}
