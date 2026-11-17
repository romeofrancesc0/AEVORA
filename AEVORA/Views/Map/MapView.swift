import MapKit
import SwiftUI

struct MapView: View {
    @State private var viewModel = MapViewModel()

    var body: some View {
        Map(position: $viewModel.cameraPosition) {
            Marker("Plaza de España", coordinate: MapViewModel.startCoordinate)
        }
        .mapControls {
            MapCompass()
            MapScaleView()
        }
        .safeAreaInset(edge: .top) {
            PlaceSearchBar(text: $viewModel.searchText)
        }
    }
}

#Preview {
    MapView()
}
