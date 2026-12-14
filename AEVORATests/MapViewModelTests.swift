import CoreLocation
import Foundation
import MapKit
import SwiftUI
import Testing
@testable import AEVORA

@MainActor
struct MapViewModelTests {
    let palermo = CLLocationCoordinate2D(latitude: 38.1157, longitude: 13.3615)

    private func makeViewModel(
        position: CLLocationCoordinate2D? = nil,
        searcher: PlaceSearching = PreviewPlaceSearcher(),
        catalog: [CatalogPlace] = []
    ) -> (viewModel: MapViewModel, location: FakeLocationProvider) {
        let location = FakeLocationProvider(position: position)
        let viewModel = MapViewModel(
            searcher: searcher, catalog: StubCatalog(places: catalog), locationProvider: location)
        return (viewModel, location)
    }

    /// Waits until the search started by the view model has finished.
    private func waitForSearch(_ viewModel: MapViewModel) async {
        for _ in 0..<200 {
            if case .loading = viewModel.searchState {
                try? await Task.sleep(for: .milliseconds(10))
            } else {
                return
            }
        }
    }

    // MARK: - The user's position

    @Test func mapStartsOnPlazaDeEspana() {
        let (viewModel, _) = makeViewModel()
        #expect(!viewModel.cameraPosition.followsUserLocation)
        #expect(viewModel.cameraPosition.region?.center.latitude == MapViewModel.startCoordinate.latitude)
        #expect(viewModel.cameraPosition.region?.center.longitude == MapViewModel.startCoordinate.longitude)
    }

    @Test func mapMovesToTheUserWhenThePositionIsKnown() async {
        let (viewModel, _) = makeViewModel(position: palermo)
        await viewModel.showUserPosition()
        #expect(viewModel.cameraPosition.followsUserLocation)
    }

    @Test func mapStaysOnPlazaDeEspanaWithoutAPosition() async {
        let (viewModel, _) = makeViewModel(position: nil)
        await viewModel.showUserPosition()
        #expect(!viewModel.cameraPosition.followsUserLocation)
        #expect(viewModel.cameraPosition.region?.center.latitude == MapViewModel.startCoordinate.latitude)
    }

    @Test func positionIsAskedOnlyOnce() async {
        let (viewModel, location) = makeViewModel(position: palermo)
        await viewModel.showUserPosition()
        await viewModel.showUserPosition()
        #expect(location.requestCount == 1)
    }

    @Test func mapDoesNotJumpAwayFromASearchInProgress() async {
        let (viewModel, _) = makeViewModel(position: palermo)
        viewModel.searchText = "museum"
        viewModel.submitSearch()
        await viewModel.showUserPosition()
        #expect(!viewModel.cameraPosition.followsUserLocation)
    }

    // MARK: - The catalog on the map

    @Test func startPointComesFromTheCatalog() {
        let plaza = CatalogPlace.sample(id: "plaza-de-espana", name: "Plaza de España", featured: true)
        let (viewModel, _) = makeViewModel(catalog: [plaza])
        viewModel.loadCatalog()
        #expect(viewModel.startPlace.catalogPlace == plaza)
    }

    @Test func featuredPinsAreTheFeaturedPlacesWithoutTheStartPoint() {
        let (viewModel, _) = makeViewModel(catalog: [
            .sample(id: "plaza-de-espana", featured: true),
            .sample(id: "cathedral", name: "Cathedral", featured: true),
            .sample(id: "market", name: "Market", featured: false),
        ])
        viewModel.loadCatalog()
        #expect(viewModel.featuredPlaces.map(\.name) == ["Cathedral"])
    }

    @Test func mapWorksWithoutTheCatalog() {
        let (viewModel, _) = makeViewModel(catalog: [])
        viewModel.loadCatalog()
        #expect(viewModel.featuredPlaces.isEmpty)
        #expect(viewModel.startPlace.name == "Plaza de España")
    }

    // MARK: - Search

    @Test func searchShowsTheResults() async {
        let (viewModel, _) = makeViewModel()
        viewModel.searchText = "museum"
        viewModel.submitSearch()
        await waitForSearch(viewModel)
        #expect(viewModel.places.count == PreviewPlaceSearcher.samplePlaces.count)
        #expect(viewModel.featuredPlaces.isEmpty)
    }

    @Test func searchWithNoResultsIsReported() async {
        let (viewModel, _) = makeViewModel(searcher: PreviewPlaceSearcher(places: []))
        viewModel.searchText = "nothing"
        viewModel.submitSearch()
        await waitForSearch(viewModel)
        guard case .noResults = viewModel.searchState else {
            Issue.record("Expected no results, got \(viewModel.searchState)")
            return
        }
    }

    @Test func failedSearchIsReported() async {
        let (viewModel, _) = makeViewModel(searcher: PreviewPlaceSearcher(shouldFail: true))
        viewModel.searchText = "museum"
        viewModel.submitSearch()
        await waitForSearch(viewModel)
        guard case .failed = viewModel.searchState else {
            Issue.record("Expected a failed search, got \(viewModel.searchState)")
            return
        }
    }

    @Test func blankSearchDoesNothing() {
        let (viewModel, _) = makeViewModel()
        viewModel.searchText = "   "
        viewModel.submitSearch()
        guard case .idle = viewModel.searchState else {
            Issue.record("Expected idle, got \(viewModel.searchState)")
            return
        }
    }

    @Test func clearingTheSearchTextClearsTheResults() async {
        let (viewModel, _) = makeViewModel()
        viewModel.searchText = "museum"
        viewModel.submitSearch()
        await waitForSearch(viewModel)
        viewModel.searchText = ""
        #expect(viewModel.places.isEmpty)
        guard case .idle = viewModel.searchState else {
            Issue.record("Expected idle, got \(viewModel.searchState)")
            return
        }
    }

    // MARK: - The place card

    @Test func selectingAMarkerOpensTheCardAndClosingItClearsIt() {
        let (viewModel, _) = makeViewModel()
        let place = PreviewPlaceSearcher.samplePlaces[0]
        viewModel.select(place)
        #expect(viewModel.selectedPlace == place)
        viewModel.closeDetails()
        #expect(viewModel.selectedPlace == nil)
    }
}
