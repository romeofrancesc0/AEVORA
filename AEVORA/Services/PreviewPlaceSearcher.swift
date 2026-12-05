import MapKit
import SwiftUI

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

    func address(of feature: MapFeature) async throws -> String? {
        if shouldFail {
            throw URLError(.notConnectedToInternet)
        }
        return "Calle Mayor de Triana 1, Las Palmas"
    }

    static let samplePlaces = [
        Place(name: "Catedral de Santa Ana", address: "Plaza de Santa Ana, Las Palmas", category: .landmark, latitude: 28.1007, longitude: -15.4148),
        Place(name: "Casa de Colón", address: "Calle Colón 1, Las Palmas", category: .museum, latitude: 28.1014, longitude: -15.4140),
        Place(name: "Playa de Las Canteras", address: "Las Canteras, Las Palmas", category: .beach, latitude: 28.1405, longitude: -15.4370),
    ]
}
