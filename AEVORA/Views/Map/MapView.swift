import MapKit
import SwiftUI

struct MapView: View {
    @State private var viewModel: MapViewModel

    init() {
        self.init(viewModel: MapViewModel())
    }

    init(viewModel: MapViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Map(position: $viewModel.cameraPosition, selection: $viewModel.selectedPlace) {
            Marker("Plaza de España", coordinate: MapViewModel.startCoordinate)
                .tag(MapViewModel.startPlace)

            ForEach(viewModel.places) { place in
                Marker(place.name, systemImage: "mappin", coordinate: place.coordinate)
                    .tint(.red)
                    .tag(place)
            }
        }
        .mapControls {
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
        .safeAreaInset(edge: .bottom) {
            if let place = viewModel.selectedPlace {
                PlaceDetailsCard(place: place) {
                    viewModel.selectedPlace = nil
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.default, value: viewModel.selectedPlace)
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
    viewModel.selectedPlace = PreviewPlaceSearcher.samplePlaces[0]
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
