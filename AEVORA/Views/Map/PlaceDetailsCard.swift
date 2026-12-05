import SwiftUI

/// Card at the bottom of the map with the details of the tapped place.
/// It sits inside the Map tab, so the tab bar stays visible under it.
/// Built like the place card in Collection: a gradient icon, then the kind of place,
/// the name and the address.
struct PlaceDetailsCard: View {
    let place: Place
    let onClose: () -> Void

    @Environment(\.themePalette) private var theme

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            GradientIcon(systemName: place.category?.systemImage ?? "mappin", size: 52)

            VStack(alignment: .leading, spacing: 6) {
                if let category = place.category {
                    Text(category.title)
                        .font(.rounded(.footnote, weight: .bold))
                        .foregroundStyle(theme.brand)
                }

                Text(place.name)
                    .font(.rounded(.title2, weight: .bold))

                if let address = place.address {
                    Label(address, systemImage: "mappin.and.ellipse")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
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
        .padding(18)
        .appCard()
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}

#Preview {
    VStack {
        Spacer()
        PlaceDetailsCard(place: PreviewPlaceSearcher.samplePlaces[0]) {}
    }
    .background { AppBackground() }
}

#Preview("Without category") {
    VStack {
        Spacer()
        PlaceDetailsCard(
            place: Place(name: "Autoescuela Alcaravaneras", address: nil, latitude: 28.13, longitude: -15.43)
        ) {}
    }
    .background { AppBackground() }
    .preferredColorScheme(.dark)
}
