import SwiftUI

/// One place of a collection, shown as a card: the category icon on a soft
/// theme gradient on top, the name and the address below.
struct PlaceCard: View {
    let place: SavedPlace

    @Environment(\.themePalette) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            LinearGradient(
                colors: [theme.brand.opacity(0.35), theme.accent.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 96)
            .overlay {
                Image(systemName: place.category.systemImage)
                    .font(.system(size: 34, weight: .semibold))
                    // `brand` is lighter in dark mode, so the icon stays readable there.
                    .foregroundStyle(theme.brand)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(place.name)
                    .font(.rounded(.headline, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2, reservesSpace: true)
                Text(place.address)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2, reservesSpace: true)
            }
            .multilineTextAlignment(.leading)
            .padding(12)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .appCard(cornerRadius: 20)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ScrollView {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)], spacing: 16) {
            ForEach(SamplePlaces.all.prefix(4)) { PlaceCard(place: $0) }
        }
        .padding()
    }
    .appScreenBackground()
}
