import Foundation

/// Asks a model served by Ollama, on the PC reached through Tailscale.
///
/// This is the only place that knows how the assistant is reached. The reply
/// comes back whole, when the model has finished writing it.
struct OllamaAssistantService: AssistantService {
    enum ServiceError: Error {
        case badResponse
        case emptyReply
    }

    static let systemPrompt = """
        You are AEVORA, a friendly assistant for tourists visiting Las Palmas de Gran Canaria \
        and the Canary Islands. Help with places to see, food, beaches, transport and local tips. \
        Answer in the same language as the user's last message. Keep answers short and practical. \
        Write for a small phone screen: short paragraphs, and when you list things use simple bullet \
        points with **bold** names. Never use tables, headings or code blocks. \
        If you are not sure about something, say so instead of guessing.
        """

    private let connection: AssistantConnection
    private let session: URLSession

    init(connection: AssistantConnection, session: URLSession = .shared) {
        self.connection = connection
        self.session = session
    }

    func reply(to prompt: String, history: [ChatMessage]) async throws -> String {
        let (data, response) = try await session.data(for: request(prompt: prompt, history: history))
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw ServiceError.badResponse
        }
        return try Self.parseReply(data)
    }

    // MARK: - Building the request

    func request(prompt: String, history: [ChatMessage]) throws -> URLRequest {
        var request = URLRequest(url: connection.baseURL.appending(path: "api/chat"))
        request.httpMethod = "POST"
        request.timeoutInterval = 90
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(ChatRequest(
            model: connection.model,
            messages: Self.messages(prompt: prompt, history: history),
            stream: false,
            think: false,
            keepAlive: "30m"
        ))
        return request
    }

    static func messages(prompt: String, history: [ChatMessage]) -> [ChatRequest.Message] {
        var messages = [ChatRequest.Message(role: "system", content: systemPrompt)]
        messages += history.map {
            ChatRequest.Message(role: $0.role == .user ? "user" : "assistant", content: $0.text)
        }
        messages.append(ChatRequest.Message(role: "user", content: prompt))
        return messages
    }

    // MARK: - Reading the reply

    static func parseReply(_ data: Data) throws -> String {
        guard let reply = try? JSONDecoder().decode(ChatResponse.self, from: data) else {
            throw ServiceError.badResponse
        }
        let text = withoutThinking(reply.message.content)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw ServiceError.emptyReply }
        return text
    }

    /// Some models write their reasoning between `<think>` tags even when it is
    /// switched off. The user only needs the answer.
    static func withoutThinking(_ text: String) -> String {
        guard let end = text.range(of: "</think>") else { return text }
        return String(text[end.upperBound...])
    }

    // MARK: - Ollama's messages

    struct ChatRequest: Encodable {
        struct Message: Codable, Equatable {
            let role: String
            let content: String
        }

        let model: String
        let messages: [Message]
        let stream: Bool
        let think: Bool
        let keepAlive: String

        enum CodingKeys: String, CodingKey {
            case model, messages, stream, think
            case keepAlive = "keep_alive"
        }
    }

    struct ChatResponse: Decodable {
        let message: ChatRequest.Message
    }
}
