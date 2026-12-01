import MapKit
import SwiftUI

/// Where to go when the user taps a place inside a collection.
struct PlaceRoute: Hashable {
    let collectionID: UUID
    let placeID: String
}

/// All the information about one saved place, with its position on a small map.
struct PlaceDetailView: View {
    let route: PlaceRoute
    let viewModel: CollectionViewModel

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if let place = viewModel.place(id: route.placeID, in: route.collectionID) {
            content(for: place)
                .navigationTitle(place.name)
                .navigationBarTitleDisplayMode(.inline)
        } else {
            ContentUnavailableView("Place not found", systemImage: "mappin.slash")
        }
    }

    private func content(for place: SavedPlace) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                map(for: place)

                VStack(alignment: .leading, spacing: 8) {
                    Label {
                        Text(place.category.title)
                    } icon: {
                        Image(systemName: place.category.systemImage)
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.tint)

                    Text(place.name)
                        .font(.title.bold())

                    Text(place.address)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 12) {
                    if let url = place.mapsURL {
                        Link(destination: url) {
                            Label("Open in Maps", systemImage: "map")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }

                    Button(role: .destructive) {
                        viewModel.removePlace(id: place.id, from: route.collectionID)
                        dismiss()
                    } label: {
                        Label("Remove from collection", systemImage: "trash")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
                .controlSize(.large)
            }
            .padding(16)
        }
    }

    private func map(for place: SavedPlace) -> some View {
        Map(
            initialPosition: .region(
                MKCoordinateRegion(center: place.coordinate, latitudinalMeters: 700, longitudinalMeters: 700)),
            interactionModes: []
        ) {
            Marker(place.name, systemImage: place.category.systemImage, coordinate: place.coordinate)
        }
        .frame(height: 220)
        .clipShape(.rect(cornerRadius: 16))
        .accessibilityHidden(true)
    }
}

#Preview {
    let viewModel = CollectionViewModel(
        store: InMemoryCollectionStore(collections: PlaceCollection.previewSamples),
        coverStore: InMemoryCoverImageStore())
    let collection = viewModel.collections[1]
    NavigationStack {
        PlaceDetailView(
            route: PlaceRoute(collectionID: collection.id, placeID: collection.places[0].id),
            viewModel: viewModel)
    }
}
