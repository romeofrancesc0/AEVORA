import MapKit
import Observation
import SwiftUI

/// Stato della sezione Map: per ora solo la posizione iniziale della mappa.
@MainActor
@Observable
final class MapViewModel {
    /// Plaza de España, Las Palmas de Gran Canaria.
    static let startCoordinate = CLLocationCoordinate2D(latitude: 28.13447, longitude: -15.43509)

    /// Testo scritto nella barra di ricerca.
    var searchText = ""

    var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: MapViewModel.startCoordinate,
            latitudinalMeters: 1500,
            longitudinalMeters: 1500
        )
    )
}
