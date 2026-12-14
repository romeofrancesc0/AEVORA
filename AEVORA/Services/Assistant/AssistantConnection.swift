import Foundation

/// Where the assistant runs and which model it uses.
///
/// The values come from a local file that git ignores, so no address ever ends
/// up in the repository. `AssistantConnection.example.json` shows the format.
struct AssistantConnection: Equatable, Sendable {
    let baseURL: URL
    let model: String

    /// Name of the local file inside the app (without extension).
    static let fileName = "SecretsAssistant"

    /// Reads the local file. Returns `nil` when it is missing or not valid,
    /// and the app then keeps using the sample reply.
    static func load(from bundle: Bundle = .main) -> AssistantConnection? {
        guard let url = bundle.url(forResource: fileName, withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return decode(data)
    }

    static func decode(_ data: Data) -> AssistantConnection? {
        struct File: Decodable {
            let baseURL: String
            let model: String
        }
        guard let file = try? JSONDecoder().decode(File.self, from: data),
              let url = URL(string: file.baseURL),
              url.scheme == "https",
              url.host() != nil,
              !file.model.isEmpty else { return nil }
        return AssistantConnection(baseURL: url, model: file.model)
    }
}
