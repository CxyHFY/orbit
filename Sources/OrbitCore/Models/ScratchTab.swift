import Foundation

public struct ScratchTab: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var title: String
    public var content: String
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        title: String,
        content: String = "",
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.updatedAt = updatedAt
    }

    public var sanitizedFileName: String {
        let invalid = CharacterSet(charactersIn: "/\\:?%*|\"<>")
        let parts = title.components(separatedBy: invalid)
        let joined = parts.joined(separator: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "-")
        let fallback = joined.isEmpty ? "scratch-\(id.uuidString.prefix(6).lowercased())" : joined
        return fallback.hasSuffix(".md") ? fallback : "\(fallback).md"
    }
}
