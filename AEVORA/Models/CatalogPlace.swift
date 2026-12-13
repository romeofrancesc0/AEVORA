import CoreLocation
import Foundation

/// A place of our own catalog: a landmark, a museum, a beach... chosen and described by the team.
///
/// The catalog is the file `Resources/CatalogPlaces.json`: a list of these places.
/// To add a place, add an entry to that file with these fields:
/// - `id`: stable identifier in lowercase with hyphens. A saved place in a collection uses the same id.
/// - `name`: the name as written on the street, the same in every language.
/// - `category`: one of the raw values of `PlaceCategory`, like `landmark` or `beach`.
/// - `latitude`, `longitude`: check them on Apple Maps, the pin must land on the place.
/// - `address`: a short address or the neighbourhood.
/// - `featured`: `true` for the few places shown on the map before the user searches or filters.
/// - `summary`: one or two sentences in every app language (`en`, `it`, `fr`, `hr`, `de`, `es`).
/// - `details`: a longer description of three or four sentences, in every app language. It is shown
///   when the user opens the place card on the map and on the place page inside a collection.
struct CatalogPlace: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let category: PlaceCategory
    let latitude: Double
    let longitude: Double
    let address: String
    let featured: Bool
    /// Short description by language code. Use `summary(in:)` to read it.
    let summary: [String: String]
    /// Longer description by language code. Use `details(in:)` to read it.
    let details: [String: String]

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    /// The description in `language`. If it is missing, the English one.
    func summary(in language: AppLanguage) -> String {
        Self.text(summary, in: language)
    }

    /// The longer description in `language`. If it is missing, the English one.
    func details(in language: AppLanguage) -> String {
        Self.text(details, in: language)
    }

    private static func text(_ texts: [String: String], in language: AppLanguage) -> String {
        texts[language.rawValue] ?? texts[AppLanguage.english.rawValue] ?? ""
    }

    /// True when `query` appears in the name or in the address (ignoring case and accents).
    func matches(_ query: String) -> Bool {
        name.localizedStandardContains(query) || address.localizedStandardContains(query)
    }
}

extension Place {
    /// A place of the catalog, ready to be shown on the map.
    init(_ catalogPlace: CatalogPlace) {
        self.init(
            name: catalogPlace.name,
            address: catalogPlace.address,
            category: catalogPlace.category,
            latitude: catalogPlace.latitude,
            longitude: catalogPlace.longitude,
            catalogPlace: catalogPlace
        )
    }
}
