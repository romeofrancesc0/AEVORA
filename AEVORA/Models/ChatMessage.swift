import Foundation

/// A single message in an assistant conversation.
struct ChatMessage: Identifiable, Equatable, Sendable {
    enum Role: Sendable {
        case user
        case assistant
    }

    var id = UUID()
    let role: Role
    let text: String
    var date = Date()
}
