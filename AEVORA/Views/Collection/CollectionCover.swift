import SwiftUI

/// The cover of a collection. Fills the size it is given.
/// Without a photo it shows the theme gradient with the collection's icon drawn large,
/// so a collection never looks empty.
struct CollectionCover: View {
    let image: UIImage?
    /// The collection's icon, used for the artwork when there is no photo.
    let symbol: String

    @Environment(\.themePalette) private var theme

    var body: some View {
        Rectangle()
            .fill(theme.brandGradient)
            .overlay {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    artwork
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }

    private var artwork: some View {
        ZStack {
            // A warm glow in one corner, like the sunset in the background.
            Circle()
                .fill(theme.accentGradient)
                .frame(width: 220, height: 220)
                .blur(radius: 60)
                .opacity(0.75)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .offset(x: 60, y: -90)

            Image(systemName: symbol)
                .font(.system(size: 120, weight: .bold))
                .foregroundStyle(.white.opacity(0.22))
                .rotationEffect(.degrees(-12))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .offset(x: 18, y: 26)
        }
    }
}

#Preview {
    VStack {
        CollectionCover(image: nil, symbol: "beach.umbrella.fill")
            .frame(height: 170)
            .clipShape(.rect(cornerRadius: 24))
        CollectionCover(image: nil, symbol: "fork.knife")
            .frame(height: 170)
            .clipShape(.rect(cornerRadius: 24))
            .environment(\.themePalette, .volcano)
    }
    .padding()
}
