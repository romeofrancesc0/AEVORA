import Foundation
import Observation

/// State of the sheet that saves a place of the map in the user's collections.
@MainActor
@Observable
final class SaveToCollectionViewModel {
    /// The place to save.
    let place: SavedPlace

    private(set) var collections: [PlaceCollection] = []
    var storageProblem: CollectionViewModel.StorageProblem?

    private let store: CollectionStoring
    /// False when the saved collections could not be read: saving then would overwrite them.
    private var isLoaded = false

    init(place: SavedPlace, store: CollectionStoring = FileCollectionStore()) {
        self.place = place
        self.store = store
        do {
            collections = try store.load()
            isLoaded = true
        } catch {
            storageProblem = .read
        }
    }

    /// The collections, newest first, like in the Collection tab.
    var sortedCollections: [PlaceCollection] {
        collections.sorted { $0.createdAt > $1.createdAt }
    }

    /// How many collections already hold the place.
    var savedCount: Int {
        collections.filter(contains).count
    }

    func contains(_ collection: PlaceCollection) -> Bool {
        collection.places.contains { $0.id == place.id }
    }

    /// Adds the place to the collection, or takes it out when it is already there.
    func toggle(_ collectionID: UUID) {
        guard isLoaded, let index = collections.firstIndex(where: { $0.id == collectionID }) else { return }
        if contains(collections[index]) {
            collections[index].places.removeAll { $0.id == place.id }
        } else {
            collections[index].places.append(placeAddedNow)
        }
        persist()
    }

    /// Creates a collection that already holds the place.
    func createCollection(named name: String) {
        guard isLoaded, CollectionViewModel.isValid(name: name) else { return }
        collections.append(
            PlaceCollection(
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                symbol: PlaceCollection.symbols[0],
                places: [placeAddedNow]
            )
        )
        persist()
    }

    private var placeAddedNow: SavedPlace {
        var place = place
        place.addedAt = .now
        return place
    }

    private func persist() {
        do {
            try store.save(collections)
        } catch {
            storageProblem = .write
        }
    }
}
