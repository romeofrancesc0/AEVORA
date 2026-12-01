import Foundation

/// Stand-in used until the real assistant on the PC is connected.
/// It waits a moment and returns a fixed reply.
struct MockAssistantService: AssistantService {
    func reply(to prompt: String, history: [ChatMessage]) async throws -> String {
        try await Task.sleep(for: .seconds(1))
        return "This is a placeholder reply. The real assistant is not connected yet."
    }
}
