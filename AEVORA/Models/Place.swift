import CoreLocation

/// A place the user can find on the map, for example a museum or a beach.
struct Place: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let address: String?
    let latitude: Double
    let longitude: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
