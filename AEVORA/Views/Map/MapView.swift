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
        Map(position: $viewModel.cameraPosition) {
            Marker("Plaza de España", coordinate: MapViewModel.startCoordinate)

            ForEach(viewModel.places) { place in
                Marker(place.name, systemImage: "mappin", coordinate: place.coordinate)
                    .tint(.red)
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
