import SwiftUI

extension View {
    /// Puts the view on a card: a frosted surface with a fine light edge and a
    /// soft shadow, so it stands out from the gradient background.
    /// The content (a photo, a map) is clipped to the rounded corners.
    func appCard(cornerRadius: CGFloat = 24) -> some View {
        modifier(AppCard(cornerRadius: cornerRadius))
    }
}

private struct AppCard: ViewModifier {
    let cornerRadius: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(.regularMaterial)
            .clipShape(shape)
            .overlay {
                shape.strokeBorder(.white.opacity(colorScheme == .dark ? 0.12 : 0.6), lineWidth: 1)
            }
            .contentShape(.contextMenuPreview, shape)
            .shadow(color: .black.opacity(colorScheme == .dark ? 0.35 : 0.08), radius: 16, y: 8)
    }
}

#Preview {
    ZStack {
        AppBackground()
        Text(verbatim: "Card")
            .font(.rounded(.title2, weight: .bold))
            .frame(maxWidth: .infinity, minHeight: 160)
            .appCard()
            .padding()
    }
}
