import SwiftUI

/// One collection in the list: a large cover photo with the name and number of places below it.
struct CollectionCard: View {
    let collection: PlaceCollection
    let cover: UIImage?

    var body: some View {
        VStack(spacing: 0) {
            CollectionCover(image: cover)
                .frame(height: 200)

            HStack(spacing: 12) {
                Image(systemName: collection.symbol)
                    .font(.title3)
                    .foregroundStyle(.tint)
                    .frame(width: 28)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(collection.name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text("^[\(collection.places.count) place](inflect: true)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(.rect(cornerRadius: 20))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 16) {
            ForEach(PlaceCollection.previewSamples) { CollectionCard(collection: $0, cover: nil) }
        }
        .padding()
    }
    .background(Color(uiColor: .systemGroupedBackground))
}
