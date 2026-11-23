import SwiftUI

/// The places inside one collection, as cards, with a cover on top, search and category filter.
struct CollectionDetailView: View {
    let collectionID: UUID
    let viewModel: CollectionViewModel

    @State private var searchText = ""
    @State private var categoryFilter: PlaceCategory?
    @State private var showsAddPlace = false
    @State private var showsEditor = false

    private let columns = [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)]

    var body: some View {
        Group {
            if let collection = viewModel.collection(id: collectionID) {
                content(for: collection)
                    .navigationTitle(collection.name)
                    .navigationBarTitleDisplayMode(.inline)
                    .sheet(isPresented: $showsEditor) {
                        CollectionEditorSheet(
                            mode: .edit(collection),
                            existingCover: viewModel.coverImage(of: collection)
                        ) { name, symbol, cover in
                            viewModel.updateCollection(id: collection.id, name: name, symbol: symbol, cover: cover)
                        }
                    }
            } else {
                ContentUnavailableView("Collection not found", systemImage: "questionmark.folder")
            }
        }
        .navigationDestination(for: PlaceRoute.self) { route in
            PlaceDetailView(route: route, viewModel: viewModel)
        }
        .sheet(isPresented: $showsAddPlace) {
            AddPlaceSheet(collectionID: collectionID, viewModel: viewModel)
        }
    }

    /// The cover on top of the page. Without a cover there is no banner.
    @ViewBuilder
    private func banner(for collection: PlaceCollection) -> some View {
        if let cover = viewModel.coverImage(of: collection) {
            CollectionCover(image: cover)
                .frame(height: 200)
        }
    }

    private func content(for collection: PlaceCollection) -> some View {
        let places = viewModel.places(in: collectionID, matching: searchText, category: categoryFilter)
        return ScrollView {
            VStack(spacing: 0) {
                banner(for: collection)

                if collection.places.isEmpty {
                    emptyCollection
                } else if places.isEmpty {
                    noResults
                } else {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(places) { place in
                            NavigationLink(value: PlaceRoute(collectionID: collectionID, placeID: place.id)) {
                                PlaceCard(place: place)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(role: .destructive) {
                                    viewModel.removePlace(id: place.id, from: collectionID)
                                } label: {
                                    Label("Remove from collection", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .automatic),
            prompt: "Search in this collection"
        )
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                CategoryFilterMenu(selection: $categoryFilter)
                Button {
                    showsEditor = true
                } label: {
                    Label("Edit collection", systemImage: "pencil")
                }
                Button {
                    showsAddPlace = true
                } label: {
                    Label("Add places", systemImage: "plus")
                }
            }
        }
    }

    private var emptyCollection: some View {
        ContentUnavailableView {
            Label("No places yet", systemImage: "mappin.slash")
        } description: {
            Text("Add the places you want to remember.")
        } actions: {
            Button("Add places") { showsAddPlace = true }
                .buttonStyle(.borderedProminent)
        }
        .padding(.top, 40)
    }

    @ViewBuilder
    private var noResults: some View {
        Group {
            if searchText.isEmpty {
                ContentUnavailableView(
                    "No places in this category",
                    systemImage: "line.3.horizontal.decrease.circle",
                    description: Text("Try another category.")
                )
            } else {
                ContentUnavailableView.search(text: searchText)
            }
        }
        .padding(.top, 40)
    }
}

#Preview {
    let viewModel = CollectionViewModel(
        store: InMemoryCollectionStore(collections: PlaceCollection.previewSamples),
        coverStore: InMemoryCoverImageStore())
    NavigationStack {
        CollectionDetailView(collectionID: viewModel.collections[1].id, viewModel: viewModel)
    }
}
