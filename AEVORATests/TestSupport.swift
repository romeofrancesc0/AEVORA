import CoreLocation
import Foundation
@testable import AEVORA

/// A collection store that can be told to fail, to check how the app reacts.
final class FlakyCollectionStore: CollectionStoring {
    var collections: [PlaceCollection]
    var failsToLoad = false
    var failsToSave = false
    private(set) var saveCount = 0

    init(collections: [PlaceCollection] = []) {
        self.collections = collections
    }

    func load() throws -> [PlaceCollection] {
        if failsToLoad { throw CocoaError(.fileReadCorruptFile) }
        return collections
    }

    func save(_ collections: [PlaceCollection]) throws {
        if failsToSave { throw CocoaError(.fileWriteOutOfSpace) }
        saveCount += 1
        self.collections = collections
    }
}

/// A catalog with a fixed list of places.
struct StubCatalog: PlaceCataloging {
    var places: [CatalogPlace]

    func allPlaces() throws -> [CatalogPlace] { places }
}

/// A location service that answers with a fixed position, or with none.
@MainActor
final class FakeLocationProvider: LocationProviding {
    var position: CLLocationCoordinate2D?
    private(set) var requestCount = 0

    init(position: CLLocationCoordinate2D? = nil) {
        self.position = position
    }

    func currentPosition() async -> CLLocationCoordinate2D? {
        requestCount += 1
        return position
    }
}

extension CatalogPlace {
    /// A catalog place for tests, with English texts only.
    static func sample(
        id: String = "sample-place",
        name: String = "Sample Place",
        category: PlaceCategory = .landmark,
        address: String = "Sample Street 1",
        featured: Bool = false,
        summary: [String: String] = ["en": "A short text."],
        details: [String: String] = ["en": "A longer text about the place."]
    ) -> CatalogPlace {
        CatalogPlace(
            id: id,
            name: name,
            category: category,
            latitude: 28.1,
            longitude: -15.4,
            address: address,
            featured: featured,
            summary: summary,
            details: details
        )
    }
}

extension SavedPlace {
    /// A saved place for tests.
    static func sample(
        id: String = "sample-place",
        name: String = "Sample Place",
        category: PlaceCategory = .landmark,
        address: String = "Sample Street 1"
    ) -> SavedPlace {
        SavedPlace(id: id, name: name, category: category, address: address, latitude: 28.1, longitude: -15.4)
    }
}
