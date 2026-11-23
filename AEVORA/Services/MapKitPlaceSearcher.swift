import MapKit

/// Searches places with Apple Maps (`MKLocalSearch`).
struct MapKitPlaceSearcher: PlaceSearching {
    func search(_ query: String, in region: MKCoordinateRegion) async throws -> [Place] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = region

        let response: MKLocalSearch.Response
        do {
            response = try await MKLocalSearch(request: request).start()
        } catch let error as MKError where error.code == .placemarkNotFound {
            // MapKit reports "nothing found" as an error, but for us it is an empty result.
            return []
        }

        return response.mapItems.compactMap { item in
            // Results without a name cannot be shown as a marker, so skip them.
            guard let name = item.name else { return nil }
            let coordinate = item.placemark.coordinate
            return Place(
                name: name,
                address: item.placemark.title,
                latitude: coordinate.latitude,
                longitude: coordinate.longitude
            )
        }
    }
}
