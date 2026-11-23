import SwiftUI

/// One place of a collection, shown as a card: category icon on top, name and address below.
struct PlaceCard: View {
    let place: SavedPlace

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.accentColor.opacity(0.12)
                .frame(height: 96)
                .overlay {
                    Image(systemName: place.category.systemImage)
                        .font(.system(size: 34))
                        .foregroundStyle(.tint)
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(place.name)
                    .font(.headline)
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
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(.rect(cornerRadius: 16))
        .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
        ForEach(SamplePlaces.all.prefix(4)) { PlaceCard(place: $0) }
    }
    .padding()
    .background(Color(uiColor: .systemGroupedBackground))
}
