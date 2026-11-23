import MapKit

/// A fake place search with fixed results, used by previews and tests.
struct PreviewPlaceSearcher: PlaceSearching {
    var places: [Place] = PreviewPlaceSearcher.samplePlaces
    var shouldFail = false

    func search(_ query: String, in region: MKCoordinateRegion) async throws -> [Place] {
        if shouldFail {
            throw URLError(.notConnectedToInternet)
        }
        return places
    }

    static let samplePlaces = [
        Place(name: "Catedral de Santa Ana", address: "Plaza de Santa Ana, Las Palmas", latitude: 28.1007, longitude: -15.4148),
        Place(name: "Casa de Colón", address: "Calle Colón 1, Las Palmas", latitude: 28.1014, longitude: -15.4140),
        Place(name: "Playa de Las Canteras", address: "Las Canteras, Las Palmas", latitude: 28.1405, longitude: -15.4370),
    ]
}
