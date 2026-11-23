import SwiftUI

/// One place in a list: category icon, name and address.
struct PlaceRow: View {
    let place: SavedPlace

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: place.category.systemImage)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 40, height: 40)
                .background(.tint.opacity(0.12), in: .circle)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(place.name)
                    .font(.body)
                Text(place.address)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    List {
        PlaceRow(place: SamplePlaces.all[0])
        PlaceRow(place: SamplePlaces.all[3])
    }
}
