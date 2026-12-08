import Foundation

/// The catalog of places chosen by the team. Injected into ViewModels, so previews and tests can replace it.
protocol PlaceCataloging {
    /// Every place of the catalog.
    func allPlaces() throws -> [CatalogPlace]
}

extension PlaceCataloging {
    /// The places shown on the map before the user searches or filters.
    func featuredPlaces() throws -> [CatalogPlace] {
        try allPlaces().filter(\.featured)
    }

    func places(in category: PlaceCategory) throws -> [CatalogPlace] {
        try allPlaces().filter { $0.category == category }
    }

    /// The places whose name or address contains the text. An empty text finds nothing.
    func search(_ query: String) throws -> [CatalogPlace] {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return [] }
        return try allPlaces().filter { $0.matches(text) }
    }
}
