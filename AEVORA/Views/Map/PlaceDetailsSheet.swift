import SwiftUI

/// Bottom sheet with the details of a place tapped on the map.
struct PlaceDetailsSheet: View {
    let place: Place

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(place.name)
                .font(.title2.bold())

            if let address = place.address {
                Label(address, systemImage: "mappin.and.ellipse")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.horizontal, 20)
        .padding(.top, 24)
    }
}

#Preview {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            PlaceDetailsSheet(place: PreviewPlaceSearcher.samplePlaces[0])
                .presentationDetents([.fraction(0.25), .medium])
        }
}
