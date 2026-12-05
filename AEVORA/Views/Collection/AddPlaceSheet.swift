import SwiftUI

/// Sheet to add places to a collection. Places already in the collection are not listed.
struct AddPlaceSheet: View {
    let collectionID: UUID
    let viewModel: CollectionViewModel

    @Environment(\.dismiss) private var dismiss
    @Environment(\.themePalette) private var theme
    @State private var searchText = ""

    /// How many places the collection has. Changes each time one is added, for the haptic tap.
    private var placeCount: Int {
        viewModel.collection(id: collectionID)?.places.count ?? 0
    }

    var body: some View {
        NavigationStack {
            let places = viewModel.addablePlaces(for: collectionID, matching: searchText)
            Group {
                if places.isEmpty {
                    if searchText.isEmpty {
                        ContentUnavailableView {
                            EmptyStateLabel(title: "Nothing left to add", systemImage: "checkmark")
                        } description: {
                            Text("Every available place is already in this collection.")
                        }
                    } else {
                        ContentUnavailableView.search(text: searchText)
                    }
                } else {
                    List(places) { place in
                        Button {
                            withAnimation(.snappy) {
                                viewModel.add(place, to: collectionID)
                            }
                        } label: {
                            HStack {
                                PlaceRow(place: place)
                                Spacer()
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(theme.brandGradient)
                                    .accessibilityHidden(true)
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Adds the place to this collection")
                    }
                }
            }
            .appScreenBackground()
            .navigationTitle("Add places")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search places")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sensoryFeedback(.success, trigger: placeCount)
        }
    }
}

#Preview {
    let viewModel = CollectionViewModel(
        store: InMemoryCollectionStore(collections: PlaceCollection.previewSamples),
        coverStore: InMemoryCoverImageStore())
    AddPlaceSheet(collectionID: viewModel.collections[0].id, viewModel: viewModel)
}
