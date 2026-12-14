import MapKit
import SwiftUI

struct MapView: View {
    @State private var viewModel: MapViewModel
    /// The place whose "Save" button was tapped. It opens the sheet with the collections.
    @State private var placeToSave: Place?

    init() {
        self.init(viewModel: MapViewModel())
    }

    init(viewModel: MapViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        // The selection is for the places of Apple Maps. On iOS 17 it cannot also hold our own
        // markers, so they are buttons that open the card themselves.
        Map(position: $viewModel.cameraPosition, selection: $viewModel.selectedFeature) {
            UserAnnotation()

            Annotation("Plaza de España", coordinate: MapViewModel.startCoordinate) {
                markerButton(for: viewModel.startPlace, kind: .start)
            }

            ForEach(viewModel.featuredPlaces) { place in
                Annotation(place.name, coordinate: place.coordinate) {
                    markerButton(for: place, kind: .featured)
                }
            }

            ForEach(viewModel.places) { place in
                Annotation(place.name, coordinate: place.coordinate) {
                    markerButton(for: place, kind: .result)
                }
            }
        }
        .task {
            viewModel.loadCatalog()
            await viewModel.showUserPosition()
        }
        .mapControls {
            MapUserLocationButton()
            MapCompass()
            MapScaleView()
        }
        .onMapCameraChange(frequency: .onEnd) { context in
            viewModel.updateVisibleRegion(context.region)
        }
        .safeAreaInset(edge: .top) {
            VStack(spacing: 8) {
                PlaceSearchBar(text: $viewModel.searchText)
                    .onSubmit { viewModel.submitSearch() }
                SearchStatusView(state: viewModel.searchState)
            }
        }
        // A card instead of a sheet: a sheet would cover the tab bar.
        // An overlay, not a safe area inset: when the card grows, shrinks or closes,
        // an inset would make the map lay itself out again on every frame and stutter.
        .overlay(alignment: .bottom) {
            if let place = viewModel.selectedPlace {
                PlaceDetailsCard(place: place) {
                    placeToSave = place
                } onClose: {
                    viewModel.closeDetails()
                }
                // A new place starts with a small card, even if the last one was pulled up.
                .id(place.id)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.default, value: viewModel.selectedPlace)
        .sheet(item: $placeToSave) { place in
            SaveToCollectionSheet(viewModel: SaveToCollectionViewModel(place: SavedPlace(place)))
        }
    }

    private func markerButton(for place: Place, kind: PlaceMarker.Kind) -> some View {
        Button {
            viewModel.select(place)
        } label: {
            if kind == .featured, let category = place.category {
                PlaceMarker(kind: kind, systemImage: category.systemImage)
            } else {
                PlaceMarker(kind: kind)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: place.name))
    }
}

#Preview("Start") {
    MapView(viewModel: MapViewModel(searcher: PreviewPlaceSearcher()))
}

#Preview("Results") {
    let viewModel = MapViewModel(searcher: PreviewPlaceSearcher())
    viewModel.searchText = "Museum"
    viewModel.submitSearch()
    return MapView(viewModel: viewModel)
}

#Preview("Place details") {
    let viewModel = MapViewModel(searcher: PreviewPlaceSearcher())
    viewModel.select(PreviewPlaceSearcher.samplePlaces[0])
    return MapView(viewModel: viewModel)
}

#Preview("No results") {
    let viewModel = MapViewModel(searcher: PreviewPlaceSearcher(places: []))
    viewModel.searchText = "xyz"
    viewModel.submitSearch()
    return MapView(viewModel: viewModel)
}

#Preview("Failed") {
    let viewModel = MapViewModel(searcher: PreviewPlaceSearcher(shouldFail: true))
    viewModel.searchText = "Museum"
    viewModel.submitSearch()
    return MapView(viewModel: viewModel)
}
