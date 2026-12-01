import SwiftUI

/// The cover photo of a collection. Fills the size it is given.
/// Without a photo it is plain white (in dark mode, the normal card color).
struct CollectionCover: View {
    let image: UIImage?
    /// Shows a small photo icon on the empty cover. Used in the editor, where the cover must be visible.
    var showsEmptyHint = false

    var body: some View {
        Color(uiColor: .secondarySystemGroupedBackground)
            .overlay {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else if showsEmptyHint {
                    Image(systemName: "photo")
                        .font(.largeTitle)
                        .foregroundStyle(.tertiary)
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }
}

#Preview {
    VStack {
        CollectionCover(image: nil, showsEmptyHint: true)
            .frame(height: 160)
            .border(.separator)
        CollectionCover(image: nil)
            .frame(height: 160)
            .border(.separator)
    }
    .padding()
}
