import SwiftUI

/// Round pin for our own places on the map, like the start point and the search results.
/// It is drawn by us, not by MapKit, so that tapping it can open the details card.
struct PlaceMarker: View {
    enum Kind {
        /// The start point, filled with the theme's main gradient.
        case start
        /// A featured place of the catalog: white, so it stands apart from the start point and the results.
        case featured
        /// A search result, filled with the accent gradient so it never looks like the start point.
        case result
    }

    var kind: Kind = .result
    /// The symbol inside the pin. Featured places show their category.
    var systemImage = "mappin"

    @Environment(\.themePalette) private var theme

    var body: some View {
        Image(systemName: systemImage)
            .font(.headline)
            .foregroundStyle(kind == .featured ? theme.brandSolid : .white)
            .frame(width: 32, height: 32)
            .background(fill, in: Circle())
            .overlay(Circle().stroke(kind == .featured ? theme.brandSolid : .white, lineWidth: 2))
            .shadow(color: .black.opacity(0.25), radius: 3, y: 1)
    }

    private var fill: AnyShapeStyle {
        switch kind {
        case .start: AnyShapeStyle(theme.brandGradient)
        case .featured: AnyShapeStyle(.white)
        case .result: AnyShapeStyle(theme.accentGradient)
        }
    }
}

#Preview {
    HStack(spacing: 24) {
        PlaceMarker(kind: .start)
        PlaceMarker(kind: .featured, systemImage: "beach.umbrella")
        PlaceMarker(kind: .result)
    }
    .padding()
}

#Preview("Volcano") {
    HStack(spacing: 24) {
        PlaceMarker(kind: .start)
        PlaceMarker(kind: .featured, systemImage: "beach.umbrella")
        PlaceMarker(kind: .result)
    }
    .padding()
    .environment(\.themePalette, .volcano)
}
