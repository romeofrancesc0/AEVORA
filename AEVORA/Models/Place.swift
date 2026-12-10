import CoreLocation

/// A place the user can find on the map, for example a museum or a beach.
struct Place: Identifiable, Hashable {
    let id = UUID()
    let name: String
    var address: String?
    /// The kind of place, when Apple Maps knows it.
    var category: PlaceCategory? = nil
    let latitude: Double
    let longitude: Double
    /// The catalog entry, when the place comes from our catalog. It holds the description.
    var catalogPlace: CatalogPlace? = nil

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
