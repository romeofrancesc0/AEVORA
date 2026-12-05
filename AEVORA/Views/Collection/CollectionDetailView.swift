import SwiftUI

/// The places inside one collection, as cards, with the cover on top, search and category filter.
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
        .appScreenBackground()
        .navigationDestination(for: PlaceRoute.self) { route in
            PlaceDetailView(route: route, viewModel: viewModel)
        }
        .sheet(isPresented: $showsAddPlace) {
            AddPlaceSheet(collectionID: collectionID, viewModel: viewModel)
        }
    }

    /// The card on top of the page: the cover, the icon, the name and the number of places.
    private func header(for collection: PlaceCollection) -> some View {
        VStack(spacing: 0) {
            CollectionCover(image: viewModel.coverImage(of: collection), symbol: collection.symbol)
                .frame(height: 190)

            HStack(spacing: 14) {
                GradientIcon(systemName: collection.symbol, size: 52)

                VStack(alignment: .leading, spacing: 2) {
                    Text(collection.name)
                        .font(.rounded(.title2, weight: .bold))
                        .lineLimit(2)
                    Text("^[\(collection.places.count) place](inflect: true)")
                        .font(.rounded(.subheadline))
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)
            }
            .padding(16)
        }
        .appCard(cornerRadius: 28)
        .accessibilityElement(children: .combine)
    }

    private func content(for collection: PlaceCollection) -> some View {
        let places = viewModel.places(in: collectionID, matching: searchText, category: categoryFilter)
        return ScrollView {
            VStack(spacing: 20) {
                header(for: collection)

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
                                    withAnimation(.snappy) {
                                        viewModel.removePlace(id: place.id, from: collectionID)
                                    }
                                } label: {
                                    Label("Remove from collection", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .animation(.snappy, value: places.map(\.id))
                }
            }
            .padding(16)
        }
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
            EmptyStateLabel(title: "No places yet", systemImage: "mappin.and.ellipse")
        } description: {
            Text("Add the places you want to remember.")
        } actions: {
            Button("Add places") { showsAddPlace = true }
                .buttonStyle(.appProminent)
                .padding(.top, 8)
        }
    }

    @ViewBuilder
    private var noResults: some View {
        if searchText.isEmpty {
            ContentUnavailableView {
                EmptyStateLabel(title: "No places in this category", systemImage: "line.3.horizontal.decrease")
            } description: {
                Text("Try another category.")
            }
        } else {
            ContentUnavailableView.search(text: searchText)
        }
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

#Preview("Empty collection") {
    let viewModel = CollectionViewModel(
        store: InMemoryCollectionStore(collections: PlaceCollection.previewSamples),
        coverStore: InMemoryCoverImageStore())
    NavigationStack {
        CollectionDetailView(collectionID: viewModel.collections[2].id, viewModel: viewModel)
    }
}
