import SwiftUI

/// Round pin for our own places on the map, like the start point and the search results.
/// It is drawn by us, not by MapKit, so that tapping it can open the details card.
struct PlaceMarker: View {
    enum Kind {
        /// The start point, filled with the theme's main gradient.
        case start
        /// A search result, filled with the accent gradient so it never looks like the start point.
        case result
    }

    var kind: Kind = .result

    @Environment(\.themePalette) private var theme

    var body: some View {
        Image(systemName: "mappin")
            .font(.headline)
            .foregroundStyle(.white)
            .frame(width: 32, height: 32)
            .background(kind == .start ? theme.brandGradient : theme.accentGradient, in: Circle())
            .overlay(Circle().stroke(.white, lineWidth: 2))
            .shadow(color: .black.opacity(0.25), radius: 3, y: 1)
    }
}

#Preview {
    HStack(spacing: 24) {
        PlaceMarker(kind: .start)
        PlaceMarker(kind: .result)
    }
    .padding()
}

#Preview("Volcano") {
    HStack(spacing: 24) {
        PlaceMarker(kind: .start)
        PlaceMarker(kind: .result)
    }
    .padding()
    .environment(\.themePalette, .volcano)
}
