import Foundation

/// Anything that can answer the user's questions. The rest of the app only
/// knows this protocol, never where or how the assistant actually runs.
protocol AssistantService: Sendable {
    /// Returns the assistant's reply to `prompt`, given the earlier messages
    /// of the same session (not including `prompt` itself).
    func reply(to prompt: String, history: [ChatMessage]) async throws -> String
}
