import MapKit
import SwiftUI // MapFeature, the tapped place, comes from MapKit for SwiftUI

/// Finds places on the map and their details.
protocol PlaceSearching {
    /// Places that match a text query inside a map region.
    func search(_ query: String, in region: MKCoordinateRegion) async throws -> [Place]

    /// The address of a place the user tapped on the map, like a shop or a museum.
    func address(of feature: MapFeature) async throws -> String?
}
