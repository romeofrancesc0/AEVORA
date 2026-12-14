import Foundation
import Testing
@testable import AEVORA

@MainActor
struct SaveToCollectionViewModelTests {
    let store = FlakyCollectionStore()
    let place = SavedPlace.sample(id: "plaza-de-espana", name: "Plaza de España")

    private func makeViewModel() -> SaveToCollectionViewModel {
        SaveToCollectionViewModel(place: place, store: store)
    }

    @Test func placeIsAddedToACollectionAndTakenOutAgain() throws {
        let collection = PlaceCollection(name: "Trip", symbol: "star.fill")
        store.collections = [collection]
        let viewModel = makeViewModel()

        viewModel.toggle(collection.id)
        #expect(viewModel.savedCount == 1)
        #expect(store.collections.first?.places.map(\.id) == ["plaza-de-espana"])

        viewModel.toggle(collection.id)
        #expect(viewModel.savedCount == 0)
        #expect(store.collections.first?.places.isEmpty == true)
    }

    @Test func savedCountIsTheNumberOfCollectionsThatHoldThePlace() {
        let first = PlaceCollection(name: "One", symbol: "star.fill", places: [place])
        let second = PlaceCollection(name: "Two", symbol: "star.fill")
        store.collections = [first, second]
        let viewModel = makeViewModel()
        #expect(viewModel.savedCount == 1)
        #expect(viewModel.contains(first))
        #expect(!viewModel.contains(second))
    }

    @Test func newCollectionAlreadyHoldsThePlace() throws {
        let viewModel = makeViewModel()
        viewModel.createCollection(named: "  Favourites ")
        let created = try #require(store.collections.first)
        #expect(created.name == "Favourites")
        #expect(created.symbol == PlaceCollection.symbols[0])
        #expect(created.places.map(\.id) == ["plaza-de-espana"])
    }

    @Test func emptyNameDoesNotCreateACollection() {
        let viewModel = makeViewModel()
        viewModel.createCollection(named: "  ")
        #expect(viewModel.collections.isEmpty)
        #expect(store.saveCount == 0)
    }

    @Test func collectionsAreSortedNewestFirst() {
        store.collections = [
            PlaceCollection(name: "Old", symbol: "star.fill", createdAt: Date(timeIntervalSince1970: 1)),
            PlaceCollection(name: "New", symbol: "star.fill", createdAt: Date(timeIntervalSince1970: 2)),
        ]
        #expect(makeViewModel().sortedCollections.map(\.name) == ["New", "Old"])
    }

    @Test func unreadableCollectionsAreNeverOverwritten() {
        let collection = PlaceCollection(name: "Trip", symbol: "star.fill")
        store.collections = [collection]
        store.failsToLoad = true
        let viewModel = makeViewModel()

        viewModel.toggle(collection.id)
        viewModel.createCollection(named: "Another")

        #expect(viewModel.storageProblem == .read)
        #expect(store.saveCount == 0)
        #expect(store.collections.count == 1)
    }

    @Test func failedSaveIsReported() {
        let collection = PlaceCollection(name: "Trip", symbol: "star.fill")
        store.collections = [collection]
        let viewModel = makeViewModel()
        store.failsToSave = true
        viewModel.toggle(collection.id)
        #expect(viewModel.storageProblem == .write)
    }

    @Test func placeSavedFromTheMapShowsUpInTheCollectionTab() throws {
        let collectionViewModel = CollectionViewModel(
            store: store, coverStore: InMemoryCoverImageStore(), catalog: StubCatalog(places: []))
        #expect(collectionViewModel.collections.isEmpty)

        makeViewModel().createCollection(named: "Sea")
        collectionViewModel.reload()

        let collection = try #require(collectionViewModel.collections.first)
        #expect(collection.name == "Sea")
        #expect(collection.places.map(\.id) == ["plaza-de-espana"])
    }
}
