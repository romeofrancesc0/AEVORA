import MapKit

/// Finds places that match a text query inside a map region.
protocol PlaceSearching {
    func search(_ query: String, in region: MKCoordinateRegion) async throws -> [Place]
}
