import Foundation

/// Where collections are kept. Injected into the ViewModel so previews and tests can replace it.
protocol CollectionStoring {
    func load() throws -> [PlaceCollection]
    func save(_ collections: [PlaceCollection]) throws
}

/// Keeps collections in one JSON file on the device. Nothing leaves the phone.
struct FileCollectionStore: CollectionStoring {
    let fileURL: URL

    init(fileURL: URL = URL.applicationSupportDirectory.appending(path: "collections.json")) {
        self.fileURL = fileURL
    }

    func load() throws -> [PlaceCollection] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
        let data = try Data(contentsOf: fileURL)
        do {
            return try JSONDecoder().decode([PlaceCollection].self, from: data)
        } catch {
            // Keep a copy of the unreadable file, so the next save does not destroy it.
            let backupURL = fileURL.deletingLastPathComponent().appending(path: "collections-unreadable.json")
            try? FileManager.default.removeItem(at: backupURL)
            try? FileManager.default.copyItem(at: fileURL, to: backupURL)
            throw error
        }
    }

    func save(_ collections: [PlaceCollection]) throws {
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(collections)
        try data.write(to: fileURL, options: .atomic)
    }
}

/// Keeps collections in memory only. For previews and tests.
final class InMemoryCollectionStore: CollectionStoring {
    private var collections: [PlaceCollection]

    init(collections: [PlaceCollection] = []) {
        self.collections = collections
    }

    func load() throws -> [PlaceCollection] { collections }

    func save(_ collections: [PlaceCollection]) throws {
        self.collections = collections
    }
}
