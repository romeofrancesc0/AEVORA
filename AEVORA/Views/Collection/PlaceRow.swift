import SwiftUI

/// One place in a list: category icon, name and address.
struct PlaceRow: View {
    let place: SavedPlace

    var body: some View {
        HStack(spacing: 12) {
            GradientIcon(systemName: place.category.systemImage, size: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(place.name)
                    .font(.rounded(.body, weight: .semibold))
                Text(place.address)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    List {
        PlaceRow(place: SamplePlaces.all[0])
        PlaceRow(place: SamplePlaces.all[3])
    }
    .appScreenBackground()
}
