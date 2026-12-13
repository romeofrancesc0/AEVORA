import SwiftUI

/// The Collection tab: the user's collections of places, like playlists.
struct CollectionView: View {
    @State private var viewModel: CollectionViewModel
    @State private var editorMode: CollectionEditorSheet.Mode?
    @State private var collectionToDelete: PlaceCollection?

    /// Pass a ViewModel to use other data (previews, tests). By default it uses the saved collections.
    @MainActor
    init(viewModel: CollectionViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? CollectionViewModel())
    }

    var body: some View {
        NavigationStack {
            content
                .appScreenBackground()
                .navigationTitle("Collection")
                .navigationDestination(for: UUID.self) { id in
                    CollectionDetailView(collectionID: id, viewModel: viewModel)
                }
                .searchable(
                    text: Bindable(viewModel).searchText,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search collections and places"
                )
                .toolbar {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        sortMenu
                        CategoryFilterMenu(selection: Bindable(viewModel).categoryFilter)
                        Button {
                            editorMode = .create
                        } label: {
                            Label("New collection", systemImage: "plus")
                        }
                    }
                }
        }
        // The map can add places while this tab is hidden, so read them again each time it shows.
        .onAppear { viewModel.reload() }
        .sheet(item: $editorMode) { mode in
            switch mode {
            case .create:
                CollectionEditorSheet(mode: mode) { name, symbol, cover in
                    viewModel.createCollection(name: name, symbol: symbol, cover: cover)
                }
            case .edit(let collection):
                CollectionEditorSheet(mode: mode, existingCover: viewModel.coverImage(of: collection)) { name, symbol, cover in
                    viewModel.updateCollection(id: collection.id, name: name, symbol: symbol, cover: cover)
                }
            }
        }
        .confirmationDialog(
            "Delete this collection?",
            isPresented: Binding(
                get: { collectionToDelete != nil },
                set: { if !$0 { collectionToDelete = nil } }
            ),
            titleVisibility: .visible,
            presenting: collectionToDelete
        ) { collection in
            Button("Delete", role: .destructive) {
                withAnimation(.snappy) {
                    viewModel.deleteCollection(id: collection.id)
                }
            }
        } message: { collection in
            Text("“\(collection.name)” and its list of places will be removed from this device.")
        }
        .alert(
            "Something went wrong",
            isPresented: Binding(
                get: { viewModel.storageProblem != nil },
                set: { if !$0 { viewModel.storageProblem = nil } }
            ),
            presenting: viewModel.storageProblem
        ) { _ in
            Button("OK") {}
        } message: { problem in
            Text(problem.message)
        }
    }

    @ViewBuilder
    private var content: some View {
        let collections = viewModel.visibleCollections
        if viewModel.collections.isEmpty {
            ContentUnavailableView {
                EmptyStateLabel(title: "No collections yet", systemImage: "rectangle.stack.fill")
            } description: {
                Text("Create a collection to group the places you like.")
            } actions: {
                Button("New collection") { editorMode = .create }
                    .buttonStyle(.appProminent)
                    .padding(.top, 8)
            }
        } else if collections.isEmpty {
            if viewModel.searchText.isEmpty {
                ContentUnavailableView {
                    EmptyStateLabel(
                        title: "No matching collections",
                        systemImage: "line.3.horizontal.decrease"
                    )
                } description: {
                    Text("No collection has places in this category.")
                }
            } else {
                ContentUnavailableView.search(text: viewModel.searchText)
            }
        } else {
            ScrollView {
                LazyVStack(spacing: 18) {
                    ForEach(collections) { collection in
                        NavigationLink(value: collection.id) {
                            CollectionCard(collection: collection, cover: viewModel.coverImage(of: collection))
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button {
                                editorMode = .edit(collection)
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            Button(role: .destructive) {
                                collectionToDelete = collection
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        // Cards shrink a little as they scroll in and out of view.
                        .scrollTransition { card, phase in
                            card
                                .scaleEffect(phase.isIdentity ? 1 : 0.95)
                                .opacity(phase.isIdentity ? 1 : 0.7)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .animation(.snappy, value: collections.map(\.id))
            }
        }
    }

    private var sortMenu: some View {
        Menu {
            Picker("Sort by", selection: Bindable(viewModel).sortOrder) {
                ForEach(CollectionViewModel.SortOrder.allCases) { order in
                    Text(order.title).tag(order)
                }
            }
        } label: {
            Label("Sort", systemImage: "arrow.up.arrow.down")
        }
    }
}

#Preview {
    CollectionView(
        viewModel: CollectionViewModel(
            store: InMemoryCollectionStore(collections: PlaceCollection.previewSamples),
            coverStore: InMemoryCoverImageStore()))
}

#Preview("Empty") {
    CollectionView(
        viewModel: CollectionViewModel(
            store: InMemoryCollectionStore(), coverStore: InMemoryCoverImageStore()))
}

#Preview("Dark, Volcano") {
    CollectionView(
        viewModel: CollectionViewModel(
            store: InMemoryCollectionStore(collections: PlaceCollection.previewSamples),
            coverStore: InMemoryCoverImageStore()))
        .environment(\.themePalette, .volcano)
        .tint(ThemePalette.volcano.brand)
        .preferredColorScheme(.dark)
}
