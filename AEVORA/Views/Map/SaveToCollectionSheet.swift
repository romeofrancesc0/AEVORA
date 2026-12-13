import SwiftUI

/// Sheet opened from the place card: saves the place in one or more of the user's collections.
struct SaveToCollectionSheet: View {
    @State private var viewModel: SaveToCollectionViewModel
    @State private var showsNewCollection = false
    @State private var newName = ""

    @Environment(\.dismiss) private var dismiss
    @Environment(\.themePalette) private var theme

    init(viewModel: SaveToCollectionViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            content
                .appScreenBackground()
                .navigationTitle("Save to collection")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
                .sensoryFeedback(.success, trigger: viewModel.savedCount)
        }
        .alert("New collection", isPresented: $showsNewCollection) {
            TextField("Collection name", text: $newName)
            Button("Cancel", role: .cancel) { newName = "" }
            Button("Save") {
                withAnimation(.snappy) {
                    viewModel.createCollection(named: newName)
                }
                newName = ""
            }
            .disabled(!CollectionViewModel.isValid(name: newName))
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
        if viewModel.collections.isEmpty {
            ContentUnavailableView {
                EmptyStateLabel(title: "No collections yet", systemImage: "rectangle.stack.fill")
            } description: {
                Text("Create a collection to group the places you like.")
            } actions: {
                Button("New collection") { showsNewCollection = true }
                    .buttonStyle(.appProminent)
                    .padding(.top, 8)
            }
        } else {
            List {
                Section {
                    PlaceRow(place: viewModel.place)
                }

                Section {
                    ForEach(viewModel.sortedCollections) { collection in
                        row(for: collection)
                    }
                    Button {
                        showsNewCollection = true
                    } label: {
                        Label("New collection", systemImage: "plus")
                    }
                }
            }
        }
    }

    private func row(for collection: PlaceCollection) -> some View {
        let isSaved = viewModel.contains(collection)
        return Button {
            withAnimation(.snappy) {
                viewModel.toggle(collection.id)
            }
        } label: {
            HStack(spacing: 12) {
                GradientIcon(systemName: collection.symbol, size: 40)

                VStack(alignment: .leading, spacing: 2) {
                    Text(collection.name)
                        .font(.rounded(.body, weight: .semibold))
                    Text("^[\(collection.places.count) place](inflect: true)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: isSaved ? "checkmark.circle.fill" : "plus.circle")
                    .font(.title2)
                    .foregroundStyle(theme.brandGradient)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSaved ? .isSelected : [])
    }
}

#Preview {
    SaveToCollectionSheet(
        viewModel: SaveToCollectionViewModel(
            place: SamplePlaces.all[1],
            store: InMemoryCollectionStore(collections: PlaceCollection.previewSamples)))
}

#Preview("No collections") {
    SaveToCollectionSheet(
        viewModel: SaveToCollectionViewModel(place: SamplePlaces.all[1], store: InMemoryCollectionStore()))
}
