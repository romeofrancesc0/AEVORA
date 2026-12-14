import CoreLocation
import Foundation

/// A place saved inside a collection.
///
/// It is a copy of the place's data, so a collection keeps working even
/// when the place is no longer shown on the map.
struct SavedPlace: Identifiable, Codable, Hashable {
    /// Stable identifier of the place. The same place has the same id in every collection.
    let id: String
    var name: String
    var category: PlaceCategory
    var address: String
    var latitude: Double
    var longitude: Double
    /// When the place was added to the collection.
    var addedAt: Date = .now

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    /// Link that opens the place in Apple Maps.
    var mapsURL: URL? {
        var components = URLComponents(string: "https://maps.apple.com/")
        components?.queryItems = [
            URLQueryItem(name: "ll", value: "\(latitude),\(longitude)"),
            URLQueryItem(name: "q", value: name),
        ]
        return components?.url
    }

    /// True when `query` appears in the name or in the address (ignoring case and accents).
    func matches(_ query: String) -> Bool {
        name.localizedStandardContains(query) || address.localizedStandardContains(query)
    }
}

extension SavedPlace {
    /// A place of the catalog, ready to be saved in a collection. It keeps the catalog id.
    init(_ catalogPlace: CatalogPlace) {
        self.init(
            id: catalogPlace.id,
            name: catalogPlace.name,
            category: catalogPlace.category,
            address: catalogPlace.address,
            latitude: catalogPlace.latitude,
            longitude: catalogPlace.longitude
        )
    }

    /// A place of the map, ready to be saved in a collection.
    ///
    /// A catalog place keeps the catalog id. Any other place gets an id made from its name
    /// and position, so saving the same place twice does not add it twice.
    init(_ place: Place) {
        if let catalogPlace = place.catalogPlace {
            self.init(catalogPlace)
            return
        }
        self.init(
            id: "map:\(place.name)@" + String(format: "%.5f,%.5f", place.latitude, place.longitude),
            name: place.name,
            category: place.category ?? .other,
            address: place.address ?? "",
            latitude: place.latitude,
            longitude: place.longitude
        )
    }
}
