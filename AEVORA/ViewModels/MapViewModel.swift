import MapKit
import Observation
import SwiftUI

/// State of the Map tab: the camera, the search bar and the place search.
@MainActor
@Observable
final class MapViewModel {
    enum SearchState {
        case idle
        case loading
        case results([Place])
        case noResults
        case failed
    }

    /// Plaza de España, Las Palmas de Gran Canaria.
    static let startCoordinate = CLLocationCoordinate2D(latitude: 28.13447, longitude: -15.43509)

    /// The start point as a place, so its marker opens the details sheet like a search result.
    static let startPlace = Place(
        name: "Plaza de España",
        address: "Plaza de España, Las Palmas de Gran Canaria",
        latitude: startCoordinate.latitude,
        longitude: startCoordinate.longitude
    )

    /// Text typed in the search bar. Clearing it also clears the results.
    var searchText = "" {
        didSet {
            if searchText.isEmpty {
                clearSearch()
            }
        }
    }

    var cameraPosition: MapCameraPosition = .region(MapViewModel.startRegion)

    private(set) var searchState: SearchState = .idle

    /// The found place the user tapped. Its details are shown in a sheet.
    var selectedPlace: Place?

    /// The part of the map the user is looking at. Searches look for places here.
    private var visibleRegion = MapViewModel.startRegion
    private var searchTask: Task<Void, Never>?
    private let searcher: PlaceSearching

    private static let startRegion = MKCoordinateRegion(
        center: startCoordinate,
        latitudinalMeters: 1500,
        longitudinalMeters: 1500
    )

    /// Smallest space kept around the results, in metres.
    private static let minimumMarginInMeters: Double = 1000

    init(searcher: PlaceSearching = MapKitPlaceSearcher()) {
        self.searcher = searcher
    }

    /// The places to show as markers, or none when there are no results.
    var places: [Place] {
        if case .results(let places) = searchState {
            return places
        }
        return []
    }

    func updateVisibleRegion(_ region: MKCoordinateRegion) {
        visibleRegion = region
    }

    func submitSearch() {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }

        // A new search replaces the one still running.
        searchTask?.cancel()
        selectedPlace = nil
        searchState = .loading

        searchTask = Task {
            do {
                let places = try await searcher.search(query, in: visibleRegion)
                guard !Task.isCancelled else { return }
                if places.isEmpty {
                    searchState = .noResults
                } else {
                    searchState = .results(places)
                    showOnMap(places)
                }
            } catch {
                guard !Task.isCancelled else { return }
                searchState = .failed
            }
        }
    }

    /// Moves the camera so that every found place is visible.
    private func showOnMap(_ places: [Place]) {
        let area = places
            .map { MKMapRect(origin: MKMapPoint($0.coordinate), size: MKMapSize()) }
            .reduce(MKMapRect.null) { $0.union($1) }
        // Map points are not metres: how many points make a metre depends on the latitude.
        let latitude = MKMapPoint(x: area.midX, y: area.midY).coordinate.latitude
        let minimumMargin = MKMapPointsPerMeterAtLatitude(latitude) * MapViewModel.minimumMarginInMeters
        // Leave room around the markers, and do not zoom in too close on a single place.
        let margin = max(max(area.width, area.height) * 0.2, minimumMargin)
        cameraPosition = .rect(area.insetBy(dx: -margin, dy: -margin))
    }

    private func clearSearch() {
        searchTask?.cancel()
        searchTask = nil
        selectedPlace = nil
        searchState = .idle
    }
}
