import Foundation

/// One conversation with the assistant, shown in the session history.
struct ChatSession: Identifiable, Equatable {
    var id = UUID()
    var messages: [ChatMessage] = []
    var updatedAt = Date()

    /// The first thing the user asked. `nil` while the session is still empty.
    var title: String? {
        messages
            .first { $0.role == .user }?
            .text
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
