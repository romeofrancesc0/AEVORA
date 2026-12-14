import Observation
import SwiftUI

/// State and logic of the Collection tab: the user's collections, searching, filtering and editing.
@MainActor
@Observable
final class CollectionViewModel {
    enum SortOrder: CaseIterable, Identifiable {
        case recent
        case name
        case size

        var id: Self { self }

        var title: LocalizedStringResource {
            switch self {
            case .recent: "Most recent"
            case .name: "Name"
            case .size: "Most places"
            }
        }
    }

    enum StorageProblem: Identifiable {
        case read
        case write
        case cover

        var id: Self { self }

        var message: LocalizedStringResource {
            switch self {
            case .read: "Your saved collections could not be read."
            case .write: "Your changes could not be saved on this device."
            case .cover: "The cover photo could not be saved."
            }
        }
    }

    /// What to do with a collection's cover when it is saved.
    enum CoverChange {
        case keep
        case remove
        /// Use this photo (raw image data, it is shrunk before saving).
        case replace(Data)
    }

    private(set) var collections: [PlaceCollection] = []

    /// Text typed in the search bar. Matches collection names and the places inside them.
    var searchText = ""
    /// When set, only collections that contain a place of this category are shown.
    var categoryFilter: PlaceCategory?
    var sortOrder: SortOrder = .recent
    var storageProblem: StorageProblem?

    private let store: CollectionStoring
    private let coverStore: CoverImageStoring
    /// The places of the catalog, the same ones the map shows. They can be added to a collection.
    private let catalog: [CatalogPlace]

    init(
        store: CollectionStoring = FileCollectionStore(),
        coverStore: CoverImageStoring = FileCoverImageStore(),
        catalog: PlaceCataloging = BundledPlaceCatalog()
    ) {
        self.store = store
        self.coverStore = coverStore
        // Without the catalog the collections still work: there is just nothing to add from it.
        self.catalog = (try? catalog.allPlaces()) ?? []
        reload()
    }

    // MARK: - Reading

    /// Reads the collections again from the device. The map can save places in them too.
    func reload() {
        do {
            collections = try store.load()
        } catch {
            storageProblem = .read
        }
    }

    /// Collections after search, filter and sorting.
    var visibleCollections: [PlaceCollection] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        var result = collections
        if let categoryFilter {
            result = result.filter { $0.places.contains { $0.category == categoryFilter } }
        }
        if !query.isEmpty {
            result = result.filter { collection in
                collection.name.localizedStandardContains(query)
                    || collection.places.contains { $0.matches(query) }
            }
        }
        switch sortOrder {
        case .recent: result.sort { $0.createdAt > $1.createdAt }
        case .name: result.sort { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .size: result.sort { $0.places.count > $1.places.count }
        }
        return result
    }

    var isFiltering: Bool {
        categoryFilter != nil || !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func collection(id: UUID) -> PlaceCollection? {
        collections.first { $0.id == id }
    }

    func place(id placeID: String, in collectionID: UUID) -> SavedPlace? {
        collection(id: collectionID)?.places.first { $0.id == placeID }
    }

    /// The cover photo of a collection, or nil when it has none.
    func coverImage(of collection: PlaceCollection) -> UIImage? {
        collection.coverFileName.flatMap { coverStore.load(fileName: $0) }
    }

    /// Places of one collection after search and category filter, newest first.
    func places(in collectionID: UUID, matching query: String, category: PlaceCategory?) -> [SavedPlace] {
        guard let collection = collection(id: collectionID) else { return [] }
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return collection.places
            .filter { category == nil || $0.category == category }
            .filter { query.isEmpty || $0.matches(query) }
            .sorted { $0.addedAt > $1.addedAt }
    }

    /// The catalog entry of a saved place, with its descriptions. Nil for places found on the map.
    func catalogPlace(id placeID: String) -> CatalogPlace? {
        catalog.first { $0.id == placeID }
    }

    /// Places that can still be added to a collection.
    func addablePlaces(for collectionID: UUID, matching query: String) -> [SavedPlace] {
        guard let collection = collection(id: collectionID) else { return [] }
        let saved = Set(collection.places.map(\.id))
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return catalog
            .filter { !saved.contains($0.id) && (query.isEmpty || $0.matches(query)) }
            .map(SavedPlace.init)
    }

    static func isValid(name: String) -> Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Editing

    func createCollection(name: String, symbol: String, cover: CoverChange = .keep) {
        guard Self.isValid(name: name) else { return }
        collections.append(PlaceCollection(name: name.trimmingCharacters(in: .whitespacesAndNewlines), symbol: symbol))
        apply(cover, toCollectionAt: collections.count - 1)
        persist()
    }

    func updateCollection(id: UUID, name: String, symbol: String, cover: CoverChange = .keep) {
        guard Self.isValid(name: name), let index = index(of: id) else { return }
        collections[index].name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        collections[index].symbol = symbol
        apply(cover, toCollectionAt: index)
        persist()
    }

    func deleteCollection(id: UUID) {
        if let fileName = collection(id: id)?.coverFileName {
            coverStore.delete(fileName: fileName)
        }
        collections.removeAll { $0.id == id }
        persist()
    }

    func add(_ place: SavedPlace, to collectionID: UUID) {
        guard let index = index(of: collectionID),
              !collections[index].places.contains(where: { $0.id == place.id })
        else { return }
        var place = place
        place.addedAt = .now
        collections[index].places.append(place)
        persist()
    }

    func removePlace(id placeID: String, from collectionID: UUID) {
        guard let index = index(of: collectionID) else { return }
        collections[index].places.removeAll { $0.id == placeID }
        persist()
    }

    // MARK: - Private

    private func index(of id: UUID) -> Int? {
        collections.firstIndex { $0.id == id }
    }

    private func apply(_ change: CoverChange, toCollectionAt index: Int) {
        let oldFileName = collections[index].coverFileName
        switch change {
        case .keep:
            return
        case .remove:
            collections[index].coverFileName = nil
        case .replace(let data):
            do {
                collections[index].coverFileName = try coverStore.save(imageData: data)
            } catch {
                storageProblem = .cover
                return
            }
        }
        if let oldFileName {
            coverStore.delete(fileName: oldFileName)
        }
    }

    private func persist() {
        do {
            try store.save(collections)
        } catch {
            storageProblem = .write
        }
    }
}
