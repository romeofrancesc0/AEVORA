import Foundation

/// Reads the catalog from `CatalogPlaces.json`, which is inside the app. It works offline and nothing leaves the phone.
struct BundledPlaceCatalog: PlaceCataloging {
    enum LoadError: Error {
        case fileNotFound
    }

    var bundle: Bundle = .main

    func allPlaces() throws -> [CatalogPlace] {
        guard let url = bundle.url(forResource: "CatalogPlaces", withExtension: "json") else {
            throw LoadError.fileNotFound
        }
        return try JSONDecoder().decode([CatalogPlace].self, from: Data(contentsOf: url))
    }
}
