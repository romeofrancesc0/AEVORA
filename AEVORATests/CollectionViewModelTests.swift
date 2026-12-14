import Foundation
import Testing
@testable import AEVORA

@MainActor
struct CollectionViewModelTests {
    let store = FlakyCollectionStore()

    private func makeViewModel(catalog: [CatalogPlace] = []) -> CollectionViewModel {
        CollectionViewModel(
            store: store, coverStore: InMemoryCoverImageStore(), catalog: StubCatalog(places: catalog))
    }

    // MARK: - Creating and editing

    @Test func createdCollectionIsTrimmedAndSaved() {
        let viewModel = makeViewModel()
        viewModel.createCollection(name: "  Beaches  ", symbol: "star.fill")
        #expect(viewModel.collections.map(\.name) == ["Beaches"])
        #expect(store.collections.map(\.name) == ["Beaches"])
    }

    @Test func emptyNameIsIgnored() {
        let viewModel = makeViewModel()
        viewModel.createCollection(name: "   ", symbol: "star.fill")
        #expect(viewModel.collections.isEmpty)
        #expect(store.saveCount == 0)
    }

    @Test func collectionCanBeRenamed() throws {
        let viewModel = makeViewModel()
        viewModel.createCollection(name: "Old", symbol: "star.fill")
        let id = try #require(viewModel.collections.first?.id)
        viewModel.updateCollection(id: id, name: "New", symbol: "heart.fill")
        #expect(viewModel.collection(id: id)?.name == "New")
        #expect(viewModel.collection(id: id)?.symbol == "heart.fill")
    }

    @Test func deletedCollectionIsGone() throws {
        let viewModel = makeViewModel()
        viewModel.createCollection(name: "Temporary", symbol: "star.fill")
        let id = try #require(viewModel.collections.first?.id)
        viewModel.deleteCollection(id: id)
        #expect(viewModel.collections.isEmpty)
        #expect(store.collections.isEmpty)
    }

    // MARK: - Places

    @Test func placeIsAddedOnlyOnce() throws {
        let viewModel = makeViewModel()
        viewModel.createCollection(name: "Trip", symbol: "star.fill")
        let id = try #require(viewModel.collections.first?.id)
        viewModel.add(.sample(), to: id)
        viewModel.add(.sample(), to: id)
        #expect(viewModel.collection(id: id)?.places.count == 1)
    }

    @Test func placeCanBeRemoved() throws {
        let viewModel = makeViewModel()
        viewModel.createCollection(name: "Trip", symbol: "star.fill")
        let id = try #require(viewModel.collections.first?.id)
        viewModel.add(.sample(id: "a"), to: id)
        viewModel.add(.sample(id: "b"), to: id)
        viewModel.removePlace(id: "a", from: id)
        #expect(viewModel.collection(id: id)?.places.map(\.id) == ["b"])
        #expect(viewModel.place(id: "a", in: id) == nil)
    }

    @Test func addablePlacesAreTheCatalogOnesNotSavedYet() throws {
        let viewModel = makeViewModel(catalog: [.sample(id: "a", name: "Alpha"), .sample(id: "b", name: "Beta")])
        viewModel.createCollection(name: "Trip", symbol: "star.fill")
        let id = try #require(viewModel.collections.first?.id)
        viewModel.add(.sample(id: "a", name: "Alpha"), to: id)
        #expect(viewModel.addablePlaces(for: id, matching: "").map(\.id) == ["b"])
    }

    @Test func addablePlacesCanBeSearched() throws {
        let viewModel = makeViewModel(catalog: [.sample(id: "a", name: "Alpha"), .sample(id: "b", name: "Beta")])
        viewModel.createCollection(name: "Trip", symbol: "star.fill")
        let id = try #require(viewModel.collections.first?.id)
        #expect(viewModel.addablePlaces(for: id, matching: "bet").map(\.id) == ["b"])
    }

    @Test func catalogPlaceIsFoundById() {
        let viewModel = makeViewModel(catalog: [.sample(id: "a", details: ["en": "Long text"])])
        #expect(viewModel.catalogPlace(id: "a")?.details(in: .english) == "Long text")
        #expect(viewModel.catalogPlace(id: "map:somewhere") == nil)
    }

    // MARK: - Search, filter, sort

    private func viewModelWithTwoCollections() -> CollectionViewModel {
        store.collections = [
            PlaceCollection(
                name: "Sea", symbol: "star.fill", createdAt: Date(timeIntervalSince1970: 100),
                places: [.sample(id: "canteras", name: "Playa de Las Canteras", category: .beach)]),
            PlaceCollection(
                name: "History", symbol: "star.fill", createdAt: Date(timeIntervalSince1970: 200),
                places: [
                    .sample(id: "cathedral", name: "Catedral", category: .landmark),
                    .sample(id: "museum", name: "Museo Canario", category: .museum),
                ]),
        ]
        return makeViewModel()
    }

    @Test func newestCollectionComesFirstByDefault() {
        #expect(viewModelWithTwoCollections().visibleCollections.map(\.name) == ["History", "Sea"])
    }

    @Test func collectionsCanBeSortedByNameAndSize() {
        let viewModel = viewModelWithTwoCollections()
        viewModel.sortOrder = .name
        #expect(viewModel.visibleCollections.map(\.name) == ["History", "Sea"])
        viewModel.sortOrder = .size
        #expect(viewModel.visibleCollections.map(\.name) == ["History", "Sea"])
        viewModel.sortOrder = .recent
        #expect(viewModel.visibleCollections.first?.name == "History")
    }

    @Test func searchFindsCollectionNamesAndPlaces() {
        let viewModel = viewModelWithTwoCollections()
        viewModel.searchText = "canteras"
        #expect(viewModel.visibleCollections.map(\.name) == ["Sea"])
        viewModel.searchText = "hist"
        #expect(viewModel.visibleCollections.map(\.name) == ["History"])
        #expect(viewModel.isFiltering)
    }

    @Test func categoryFilterKeepsCollectionsWithThatCategory() {
        let viewModel = viewModelWithTwoCollections()
        viewModel.categoryFilter = .beach
        #expect(viewModel.visibleCollections.map(\.name) == ["Sea"])
    }

    @Test func placesOfACollectionCanBeFiltered() throws {
        let viewModel = viewModelWithTwoCollections()
        let id = try #require(viewModel.collections.first { $0.name == "History" }?.id)
        #expect(viewModel.places(in: id, matching: "", category: nil).count == 2)
        #expect(viewModel.places(in: id, matching: "", category: .museum).map(\.id) == ["museum"])
        #expect(viewModel.places(in: id, matching: "catedral", category: nil).map(\.id) == ["cathedral"])
    }

    // MARK: - Problems with the storage

    @Test func unreadableStorageIsReported() {
        store.failsToLoad = true
        #expect(makeViewModel().storageProblem == .read)
    }

    @Test func failedSaveIsReported() {
        let viewModel = makeViewModel()
        store.failsToSave = true
        viewModel.createCollection(name: "Trip", symbol: "star.fill")
        #expect(viewModel.storageProblem == .write)
    }

    @Test func reloadShowsWhatAnotherPartOfTheAppSaved() {
        let viewModel = makeViewModel()
        #expect(viewModel.collections.isEmpty)
        store.collections = [PlaceCollection(name: "From the map", symbol: "star.fill")]
        viewModel.reload()
        #expect(viewModel.collections.map(\.name) == ["From the map"])
    }
}
