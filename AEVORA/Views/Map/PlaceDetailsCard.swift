import SwiftUI

/// Card at the bottom of the map with the details of the tapped place.
/// It sits inside the Map tab, so the tab bar stays visible under it.
///
/// Pull it up, or tap "Read more", to see the longer description and more actions.
/// Pull it down to make it small again, and once more to close it.
struct PlaceDetailsCard: View {
    let place: Place
    let onSave: () -> Void
    let onClose: () -> Void

    @State private var isExpanded = false

    @Environment(\.themePalette) private var theme
    @Environment(\.locale) private var locale

    /// How far the card must be pulled before it changes size, in points.
    private static let dragThreshold: CGFloat = 40
    /// The tallest the open card gets before its text scrolls, in points.
    private static let expandedMaxHeight: CGFloat = 440

    /// The longer description, for the places of our catalog.
    private var details: String? {
        guard let details = place.catalogPlace?.details(in: AppLanguage(locale)), !details.isEmpty else { return nil }
        return details
    }

    var body: some View {
        VStack(spacing: 4) {
            grabber

            if isExpanded {
                ScrollView {
                    content
                }
                .scrollBounceBehavior(.basedOnSize)
                .frame(maxHeight: Self.expandedMaxHeight)
            } else {
                content
            }
        }
        .padding([.horizontal, .bottom], 16)
        .padding(.top, 6)
        .appCard(cornerRadius: 24)
        .contentShape(Rectangle())
        .gesture(pull)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    /// The small bar on top that shows the card can be pulled. Tapping it does the same.
    private var grabber: some View {
        Button {
            setExpanded(!isExpanded)
        } label: {
            Capsule()
                .fill(.secondary.opacity(0.4))
                .frame(width: 40, height: 5)
                .frame(maxWidth: .infinity, minHeight: 16)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isExpanded ? Text("Show less") : Text("Read more"))
    }

    private var content: some View {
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

                if let summary = place.catalogPlace?.summary(in: AppLanguage(locale)), !summary.isEmpty {
                    Text(verbatim: summary)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if isExpanded {
                    expandedPart
                } else if details != nil {
                    Button("Read more") { setExpanded(true) }
                        .font(.rounded(.subheadline, weight: .semibold))
                        .foregroundStyle(theme.brand)
                }

                actions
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
    }

    /// What the card shows only when it is pulled up.
    @ViewBuilder
    private var expandedPart: some View {
        if let details {
            Text("About this place")
                .font(.rounded(.headline, weight: .bold))
                .padding(.top, 8)
            Text(verbatim: details)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var actions: some View {
        // Side by side when there is room, one under the other at the largest text sizes.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) { actionButtons }
            VStack(alignment: .leading, spacing: 10) { actionButtons }
        }
    }

    @ViewBuilder
    private var actionButtons: some View {
        Button(action: onSave) {
            Label("Save", systemImage: "bookmark")
        }
        .buttonStyle(.appSecondary)
        .accessibilityHint("Saves the place in one of your collections")

        if isExpanded, let url = SavedPlace(place).mapsURL {
            Link(destination: url) {
                Label("Open in Maps", systemImage: "map.fill")
            }
            .buttonStyle(.appSecondary)
        }
    }

    /// Up opens the card, down makes it small and then closes it.
    private var pull: some Gesture {
        DragGesture(minimumDistance: 12)
            .onEnded { value in
                let distance = value.translation.height
                if distance < -Self.dragThreshold {
                    setExpanded(true)
                } else if distance > Self.dragThreshold {
                    if isExpanded {
                        setExpanded(false)
                    } else {
                        onClose()
                    }
                }
            }
    }

    private func setExpanded(_ expanded: Bool) {
        withAnimation(.snappy) {
            isExpanded = expanded
        }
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
