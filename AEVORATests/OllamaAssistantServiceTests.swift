import Foundation
import Testing
@testable import AEVORA

/// Answers every request of a test session with a prepared response,
/// so no test ever uses the network.
final class StubURLProtocol: URLProtocol {
    nonisolated(unsafe) static var handler: (@Sendable (URLRequest) throws -> (Int, Data))?
    nonisolated(unsafe) static var lastBody: Data?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.lastBody = request.httpBody ?? request.httpBodyStream.map(Self.readAll)
        do {
            guard let handler = Self.handler else { throw URLError(.cannotConnectToHost) }
            let (status, data) = try handler(request)
            let response = HTTPURLResponse(
                url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}

    private static func readAll(_ stream: InputStream) -> Data {
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 4096)
        while stream.hasBytesAvailable {
            let count = stream.read(&buffer, maxLength: buffer.count)
            if count <= 0 { break }
            data.append(buffer, count: count)
        }
        return data
    }
}

@Suite(.serialized)
struct OllamaAssistantServiceTests {
    private let connection = AssistantConnection(
        baseURL: URL(string: "https://pc.example.ts.net")!, model: "qwen3:8b")

    private func makeService() -> OllamaAssistantService {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return OllamaAssistantService(
            connection: connection, session: URLSession(configuration: configuration))
    }

    private func reply(_ content: String) -> Data {
        Data(#"{"message":{"role":"assistant","content":\#(jsonString(content))}}"#.utf8)
    }

    private func jsonString(_ text: String) -> String {
        String(data: try! JSONEncoder().encode(text), encoding: .utf8)!
    }

    @Test func returnsTheTextOfTheReply() async throws {
        StubURLProtocol.handler = { _ in (200, reply("  Visit Vegueta.\n")) }
        let text = try await makeService().reply(to: "What to see?", history: [])
        #expect(text == "Visit Vegueta.")
    }

    @Test func sendsSystemPromptHistoryAndQuestionInOrder() async throws {
        StubURLProtocol.handler = { _ in (200, reply("ok")) }
        let history = [
            ChatMessage(role: .user, text: "Hi"),
            ChatMessage(role: .assistant, text: "Hello!"),
        ]
        _ = try await makeService().reply(to: "Where is the beach?", history: history)

        let body = try #require(StubURLProtocol.lastBody)
        let json = try #require(try JSONSerialization.jsonObject(with: body) as? [String: Any])
        let messages = try #require(json["messages"] as? [[String: String]])
        #expect(messages.map { $0["role"] } == ["system", "user", "assistant", "user"])
        #expect(messages.last?["content"] == "Where is the beach?")
        #expect(json["model"] as? String == "qwen3:8b")
        #expect(json["stream"] as? Bool == false)
        #expect(json["think"] as? Bool == false)
    }

    @Test func callsTheChatEndpointOfTheConfiguredAddress() async throws {
        StubURLProtocol.handler = { request in
            #expect(request.url?.absoluteString == "https://pc.example.ts.net/api/chat")
            #expect(request.httpMethod == "POST")
            return (200, reply("ok"))
        }
        _ = try await makeService().reply(to: "Hi", history: [])
    }

    @Test func removesThinkingFromTheReply() async throws {
        StubURLProtocol.handler = { _ in (200, reply("<think>hmm, beaches</think>\n\nGo to Las Canteras.")) }
        let text = try await makeService().reply(to: "Beach?", history: [])
        #expect(text == "Go to Las Canteras.")
    }

    @Test func failsOnServerError() async {
        StubURLProtocol.handler = { _ in (500, Data()) }
        await #expect(throws: OllamaAssistantService.ServiceError.self) {
            _ = try await makeService().reply(to: "Hi", history: [])
        }
    }

    @Test func failsOnUnreadableReply() async {
        StubURLProtocol.handler = { _ in (200, Data("not json".utf8)) }
        await #expect(throws: OllamaAssistantService.ServiceError.self) {
            _ = try await makeService().reply(to: "Hi", history: [])
        }
    }

    @Test func failsOnEmptyReply() async {
        StubURLProtocol.handler = { _ in (200, reply("  ")) }
        await #expect(throws: OllamaAssistantService.ServiceError.self) {
            _ = try await makeService().reply(to: "Hi", history: [])
        }
    }

    @Test func failsWhenThePCCannotBeReached() async {
        StubURLProtocol.handler = { _ in throw URLError(.cannotConnectToHost) }
        await #expect(throws: URLError.self) {
            _ = try await makeService().reply(to: "Hi", history: [])
        }
    }
}

struct AssistantConnectionTests {
    private func decode(_ json: String) -> AssistantConnection? {
        AssistantConnection.decode(Data(json.utf8))
    }

    @Test func readsAddressAndModel() {
        let connection = decode(#"{"baseURL":"https://pc.example.ts.net","model":"qwen3:8b"}"#)
        #expect(connection?.baseURL.absoluteString == "https://pc.example.ts.net")
        #expect(connection?.model == "qwen3:8b")
    }

    @Test func rejectsAddressWithoutHTTPS() {
        #expect(decode(#"{"baseURL":"http://pc.example.ts.net","model":"qwen3:8b"}"#) == nil)
    }

    @Test func rejectsMissingOrEmptyValues() {
        #expect(decode(#"{"baseURL":"https://pc.example.ts.net"}"#) == nil)
        #expect(decode(#"{"baseURL":"https://pc.example.ts.net","model":""}"#) == nil)
        #expect(decode("nonsense") == nil)
    }

    @Test func theExampleFileIsValid() throws {
        let url = try #require(Bundle.main.url(forResource: "AssistantConnection.example", withExtension: "json"))
        #expect(AssistantConnection.decode(try Data(contentsOf: url)) != nil)
    }
}
