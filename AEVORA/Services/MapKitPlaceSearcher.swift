import MapKit
import SwiftUI

/// Searches places with Apple Maps (`MKLocalSearch`).
struct MapKitPlaceSearcher: PlaceSearching {
    /// Results are kept at least this close to the searched area, in metres (about the size of Gran Canaria).
    private static let minimumSearchRadius: CLLocationDistance = 25_000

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

        // The region is only a hint for Apple Maps, which can answer with places in another
        // country. Keep only the places near the area the user is looking at.
        let center = CLLocation(latitude: region.center.latitude, longitude: region.center.longitude)
        let corner = CLLocation(
            latitude: region.center.latitude + region.span.latitudeDelta / 2,
            longitude: region.center.longitude + region.span.longitudeDelta / 2
        )
        let maximumDistance = max(center.distance(from: corner) * 2, MapKitPlaceSearcher.minimumSearchRadius)

        return response.mapItems.compactMap { item in
            // Results without a name cannot be shown as a marker, so skip them.
            guard let name = item.name else { return nil }
            let coordinate = item.placemark.coordinate
            let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
            guard location.distance(from: center) <= maximumDistance else { return nil }
            return Place(
                name: name,
                address: item.placemark.title,
                category: PlaceCategory(item.pointOfInterestCategory),
                latitude: coordinate.latitude,
                longitude: coordinate.longitude
            )
        }
    }

    func address(of feature: MapFeature) async throws -> String? {
        let item = try await MKMapItemRequest(feature: feature).mapItem
        return item.placemark.title
    }
}
