import SwiftUI

/// Card at the bottom of the map with the details of the tapped place.
/// It sits inside the Map tab, so the tab bar stays visible under it.
struct PlaceDetailsCard: View {
    let place: Place
    let onClose: () -> Void

    @Environment(\.themePalette) private var theme

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            GradientIcon(systemName: place.category?.systemImage ?? "mappin", size: 52)

            VStack(alignment: .leading, spacing: 6) {
                Text(place.name)
                    .font(.rounded(.title2, weight: .bold))

                if let category = place.category {
                    Label {
                        Text(category.title)
                    } icon: {
                        Image(systemName: category.systemImage)
                    }
                    .font(.rounded(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.brand)
                }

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
        .padding(16)
        .appCard(cornerRadius: 24)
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
