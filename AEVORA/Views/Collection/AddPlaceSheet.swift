import SwiftUI

/// Sheet to add places to a collection. Places already in the collection are not listed.
struct AddPlaceSheet: View {
    let collectionID: UUID
    let viewModel: CollectionViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            let places = viewModel.addablePlaces(for: collectionID, matching: searchText)
            Group {
                if places.isEmpty {
                    if searchText.isEmpty {
                        ContentUnavailableView(
                            "Nothing left to add",
                            systemImage: "checkmark.circle",
                            description: Text("Every available place is already in this collection.")
                        )
                    } else {
                        ContentUnavailableView.search(text: searchText)
                    }
                } else {
                    List(places) { place in
                        Button {
                            viewModel.add(place, to: collectionID)
                        } label: {
                            HStack {
                                PlaceRow(place: place)
                                Spacer()
                                Image(systemName: "plus.circle.fill")
                                    .foregroundStyle(.tint)
                                    .accessibilityHidden(true)
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Adds the place to this collection")
                    }
                }
            }
            .navigationTitle("Add places")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search places")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    let viewModel = CollectionViewModel(
        store: InMemoryCollectionStore(collections: PlaceCollection.previewSamples),
        coverStore: InMemoryCoverImageStore())
    AddPlaceSheet(collectionID: viewModel.collections[0].id, viewModel: viewModel)
}
