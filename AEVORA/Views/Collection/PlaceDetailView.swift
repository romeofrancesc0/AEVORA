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
    @Environment(\.themePalette) private var theme
    @Environment(\.locale) private var locale

    var body: some View {
        Group {
            if let place = viewModel.place(id: route.placeID, in: route.collectionID) {
                content(for: place)
                    .navigationTitle(place.name)
                    .navigationBarTitleDisplayMode(.inline)
            } else {
                ContentUnavailableView("Place not found", systemImage: "mappin.slash")
            }
        }
        .appScreenBackground()
    }

    private func content(for place: SavedPlace) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                map(for: place)
                info(for: place)

                if let catalogPlace = viewModel.catalogPlace(id: place.id) {
                    about(catalogPlace)
                }

                VStack(spacing: 12) {
                    if let url = place.mapsURL {
                        Link(destination: url) {
                            Label("Open in Maps", systemImage: "map.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.appProminent)
                    }

                    Button(role: .destructive) {
                        viewModel.removePlace(id: place.id, from: route.collectionID)
                        dismiss()
                    } label: {
                        Label("Remove from collection", systemImage: "trash")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.appSecondary)
                }
                .padding(.top, 4)
            }
            .padding(16)
        }
    }

    private func info(for place: SavedPlace) -> some View {
        HStack(alignment: .top, spacing: 14) {
            GradientIcon(systemName: place.category.systemImage, size: 52)

            VStack(alignment: .leading, spacing: 6) {
                Text(place.category.title)
                    .font(.rounded(.footnote, weight: .bold))
                    .foregroundStyle(theme.brand)

                Text(place.name)
                    .font(.rounded(.title2, weight: .bold))

                Label(place.address, systemImage: "mappin.and.ellipse")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(18)
        .appCard()
        .accessibilityElement(children: .combine)
    }

    /// The descriptions of a catalog place, in the app language.
    private func about(_ catalogPlace: CatalogPlace) -> some View {
        let language = AppLanguage(locale)
        return VStack(alignment: .leading, spacing: 10) {
            Text("About this place")
                .font(.rounded(.headline, weight: .bold))

            Text(verbatim: catalogPlace.summary(in: language))
                .font(.body.weight(.medium))

            Text(verbatim: catalogPlace.details(in: language))
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .appCard()
    }

    private func map(for place: SavedPlace) -> some View {
        Map(
            initialPosition: .region(
                MKCoordinateRegion(center: place.coordinate, latitudinalMeters: 700, longitudinalMeters: 700)),
            interactionModes: []
        ) {
            Marker(place.name, systemImage: place.category.systemImage, coordinate: place.coordinate)
                .tint(theme.brandSolid)
        }
        .frame(height: 240)
        .appCard(cornerRadius: 28)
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
