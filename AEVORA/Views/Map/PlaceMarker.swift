import SwiftUI

/// Round pin for our own places on the map, like the start point and the search results.
/// It is drawn by us, not by MapKit, so that tapping it can open the details card.
struct PlaceMarker: View {
    var tint: Color = .accentColor

    var body: some View {
        Image(systemName: "mappin")
            .font(.headline)
            .foregroundStyle(.white)
            .frame(width: 32, height: 32)
            .background(tint, in: Circle())
            .overlay(Circle().stroke(.white, lineWidth: 2))
            .shadow(color: .black.opacity(0.25), radius: 3, y: 1)
    }
}

#Preview {
    HStack(spacing: 24) {
        PlaceMarker()
        PlaceMarker(tint: .red)
    }
    .padding()
}
