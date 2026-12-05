import SwiftUI

/// Round pin for our own places on the map, like the start point and the search results.
/// It is drawn by us, not by MapKit, so that tapping it can open the details card.
struct PlaceMarker: View {
    /// The fill color. Without one, the pin uses the theme gradient.
    var tint: Color?

    @Environment(\.themePalette) private var theme

    var body: some View {
        Image(systemName: "mappin")
            .font(.headline)
            .foregroundStyle(.white)
            .frame(width: 32, height: 32)
            .background(tint.map(AnyShapeStyle.init) ?? AnyShapeStyle(theme.brandGradient), in: Circle())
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
