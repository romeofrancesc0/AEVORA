import SwiftUI

/// Card at the bottom of the map with the details of the tapped place.
/// It sits inside the Map tab, so the tab bar stays visible under it.
struct PlaceDetailsCard: View {
    let place: Place
    let onSave: () -> Void
    let onClose: () -> Void

    @Environment(\.themePalette) private var theme
    @Environment(\.locale) private var locale

    /// The language chosen in the app, for the descriptions of the catalog.
    private var language: AppLanguage {
        locale.language.languageCode.flatMap { AppLanguage(rawValue: $0.identifier) } ?? .device
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            GradientIcon(systemName: place.category?.systemImage ?? "mappin", size: 52)

            VStack(alignment: .leading, spacing: 6) {
                Text(place.name)
                    .font(.rounded(.title2, weight: .bold))

                // Text only: the big icon on the left already shows the category.
                if let category = place.category {
                    Text(category.title)
                        .font(.rounded(.subheadline, weight: .semibold))
                        .foregroundStyle(theme.brand)
                }

                if let address = place.address {
                    Label(address, systemImage: "mappin.and.ellipse")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if let summary = place.catalogPlace?.summary(in: language), !summary.isEmpty {
                    Text(verbatim: summary)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Button(action: onSave) {
                    Label("Save", systemImage: "bookmark")
                }
                .buttonStyle(.appSecondary)
                .accessibilityHint("Saves the place in one of your collections")
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: onClose) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")
        }
        .padding(16)
        .appCard(cornerRadius: 24)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}

#Preview {
    VStack {
        Spacer()
        PlaceDetailsCard(place: PreviewPlaceSearcher.samplePlaces[0]) {} onClose: {}
    }
    .background { AppBackground() }
}

#Preview("From the catalog") {
    let beach = CatalogPlace(
        id: "playa-de-las-canteras",
        name: "Playa de Las Canteras",
        category: .beach,
        latitude: 28.1393,
        longitude: -15.4364,
        address: "Paseo de Las Canteras",
        featured: true,
        summary: ["en": "The city beach, about three kilometres of golden sand protected by a natural reef."],
        details: ["en": "La Barra, a natural rock reef, keeps the water calm in the middle of the beach, which makes it good for swimming and snorkelling at low tide. The southern end is popular with surfers."]
    )
    VStack {
        Spacer()
        PlaceDetailsCard(place: Place(beach)) {} onClose: {}
    }
    .background { AppBackground() }
}

#Preview("Without category") {
    VStack {
        Spacer()
        PlaceDetailsCard(
            place: Place(name: "Autoescuela Alcaravaneras", address: nil, latitude: 28.13, longitude: -15.43)
        ) {} onClose: {}
    }
    .background { AppBackground() }
    .preferredColorScheme(.dark)
}
