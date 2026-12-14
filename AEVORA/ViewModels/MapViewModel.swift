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

    /// Plaza de España, Las Palmas de Gran Canaria. The map opens here when the user's position is unknown.
    static let startCoordinate = CLLocationCoordinate2D(latitude: 28.13447, longitude: -15.43509)

    /// Used for the start point until the catalog is read, or if it cannot be read.
    private static let plainStartPlace = Place(
        name: "Plaza de España",
        address: "Plaza de España, Las Palmas de Gran Canaria",
        latitude: startCoordinate.latitude,
        longitude: startCoordinate.longitude
    )

    /// The catalog id of the start point, which already has its own marker.
    private static let startPlaceID = "plaza-de-espana"

    /// Text typed in the search bar. Clearing it also clears the results.
    var searchText = "" {
        didSet {
            if searchText.isEmpty {
                clearSearch()
            }
        }
    }

    /// The start point as a place, so its marker opens the details card like a search result.
    private(set) var startPlace = MapViewModel.plainStartPlace

    /// Starts on Plaza de España and moves to the user as soon as their position is known.
    var cameraPosition: MapCameraPosition = .region(MapViewModel.startRegion)

    private(set) var searchState: SearchState = .idle

    /// The place whose details are shown in a card: one of our markers or a place of Apple Maps.
    private(set) var selectedPlace: Place?

    /// The Apple Maps place the user tapped, like a shop, a museum or a beach.
    var selectedFeature: MapFeature? {
        didSet {
            if selectedFeature != oldValue {
                showDetails(of: selectedFeature)
            }
        }
    }

    /// The part of the map the user is looking at. Searches look for places here.
    private var visibleRegion = MapViewModel.startRegion
    private var searchTask: Task<Void, Never>?
    private var addressTask: Task<Void, Never>?
    private let searcher: PlaceSearching
    private let catalog: PlaceCataloging
    private let locationProvider: LocationProviding
    private var didLocateUser = false
    private var catalogPins: [Place] = []

    /// How much of the city the map shows when it opens, in metres.
    private static let startSpanInMeters: Double = 1500

    private static let startRegion = MKCoordinateRegion(
        center: startCoordinate,
        latitudinalMeters: startSpanInMeters,
        longitudinalMeters: startSpanInMeters
    )

    /// Smallest space kept around the results, in metres.
    private static let minimumMarginInMeters: Double = 1000

    init(
        searcher: PlaceSearching = MapKitPlaceSearcher(),
        catalog: PlaceCataloging = BundledPlaceCatalog(),
        locationProvider: LocationProviding? = nil
    ) {
        self.searcher = searcher
        self.catalog = catalog
        self.locationProvider = locationProvider ?? CoreLocationProvider()
    }

    /// Moves the map to the user once, the first time the map appears.
    /// Without their position the map stays on Plaza de España and keeps working.
    func showUserPosition() async {
        guard !didLocateUser else { return }
        didLocateUser = true
        guard let position = await locationProvider.currentPosition() else { return }
        // Do not move the map away from the results of a search made in the meantime.
        guard case .idle = searchState else { return }
        let regionAroundUser = MKCoordinateRegion(
            center: position,
            latitudinalMeters: MapViewModel.startSpanInMeters,
            longitudinalMeters: MapViewModel.startSpanInMeters
        )
        cameraPosition = .userLocation(fallback: .region(regionAroundUser))
    }

    /// The featured places of the catalog. They are shown until the user searches.
    var featuredPlaces: [Place] {
        if case .idle = searchState {
            return catalogPins
        }
        return []
    }

    /// The places to show as markers, or none when there are no results.
    var places: [Place] {
        if case .results(let places) = searchState {
            return places
        }
        return []
    }

    /// Reads the catalog the first time the map appears. The map also works without it.
    func loadCatalog() {
        guard catalogPins.isEmpty, let places = try? catalog.allPlaces() else { return }
        if let start = places.first(where: { $0.id == MapViewModel.startPlaceID }) {
            startPlace = Place(start)
        }
        catalogPins = places
            .filter { $0.featured && $0.id != MapViewModel.startPlaceID }
            .map { Place($0) }
    }

    func updateVisibleRegion(_ region: MKCoordinateRegion) {
        visibleRegion = region
    }

    func submitSearch() {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }

        // A new search replaces the one still running.
        searchTask?.cancel()
        closeDetails()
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

    /// Shows the details of one of our markers.
    func select(_ place: Place) {
        selectedFeature = nil
        selectedPlace = place
    }

    /// Closes the card and clears the tapped place on the map.
    func closeDetails() {
        selectedFeature = nil
        selectedPlace = nil
    }

    /// Shows the name of the tapped place right away. The address comes from Apple Maps a moment later.
    private func showDetails(of feature: MapFeature?) {
        addressTask?.cancel()
        guard let feature, let name = feature.title else {
            selectedPlace = nil
            return
        }

        let place = Place(
            name: name,
            address: nil,
            category: PlaceCategory(feature.pointOfInterestCategory),
            latitude: feature.coordinate.latitude,
            longitude: feature.coordinate.longitude
        )
        selectedPlace = place

        addressTask = Task {
            // Without the address the card still shows the name, so a failed lookup is not an error.
            guard let address = try? await searcher.address(of: feature),
                  !Task.isCancelled,
                  selectedPlace?.id == place.id
            else { return }
            selectedPlace?.address = address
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
        closeDetails()
        searchState = .idle
    }
}
