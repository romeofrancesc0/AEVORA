import SwiftUI

/// One collection in the list: the cover on top, then the icon, the name,
/// the number of places and the kinds of places inside it.
struct CollectionCard: View {
    let collection: PlaceCollection
    let cover: UIImage?

    @Environment(\.themePalette) private var theme

    /// The categories of the places, in the order they first appear, at most four.
    private var categories: [PlaceCategory] {
        var seen: [PlaceCategory] = []
        for place in collection.places where !seen.contains(place.category) {
            seen.append(place.category)
        }
        return Array(seen.prefix(4))
    }

    var body: some View {
        VStack(spacing: 0) {
            CollectionCover(image: cover, symbol: collection.symbol)
                .frame(height: 170)

            HStack(spacing: 14) {
                GradientIcon(systemName: collection.symbol, size: 46)

                VStack(alignment: .leading, spacing: 3) {
                    Text(collection.name)
                        .font(.rounded(.title3, weight: .bold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Text("^[\(collection.places.count) place](inflect: true)")
                        .font(.rounded(.subheadline))
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                categoryIcons
            }
            .padding(16)
        }
        .appCard()
        .accessibilityElement(children: .combine)
    }

    /// Small overlapping circles with the icon of each kind of place.
    private var categoryIcons: some View {
        HStack(spacing: -8) {
            ForEach(categories) { category in
                Image(systemName: category.systemImage)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.brand)
                    .frame(width: 30, height: 30)
                    .background {
                        // Opaque first, so the circles behind do not show through.
                        Circle().fill(.background)
                        Circle().fill(theme.brand.opacity(0.15))
                    }
                    .overlay { Circle().strokeBorder(.background, lineWidth: 2) }
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 18) {
            ForEach(PlaceCollection.previewSamples) { CollectionCard(collection: $0, cover: nil) }
        }
        .padding()
    }
    .appScreenBackground()
}
