import SwiftUI

/// An SF Symbol in white on the theme gradient, in a rounded square.
/// Used as the "face" of a collection, a place or an empty screen.
struct GradientIcon: View {
    let systemName: String
    var size: CGFloat = 44

    @Environment(\.themePalette) private var theme

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size * 0.44, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(theme.brandGradient, in: RoundedRectangle(cornerRadius: size * 0.3, style: .continuous))
            .shadow(color: theme.brandSolid.opacity(0.3), radius: size * 0.15, y: size * 0.08)
            .accessibilityHidden(true)
    }
}

/// Label for `ContentUnavailableView`: a large gradient icon above a rounded title.
struct EmptyStateLabel: View {
    let title: LocalizedStringKey
    let systemImage: String

    var body: some View {
        VStack(spacing: 16) {
            GradientIcon(systemName: systemImage, size: 76)
            Text(title)
                .font(.rounded(.title2, weight: .bold))
        }
    }
}

#Preview {
    ZStack {
        AppBackground()
        VStack(spacing: 40) {
            HStack(spacing: 16) {
                GradientIcon(systemName: "beach.umbrella.fill")
                GradientIcon(systemName: "fork.knife", size: 56)
            }
            ContentUnavailableView {
                EmptyStateLabel(title: "No collections yet", systemImage: "rectangle.stack")
            } description: {
                Text("Create a collection to group the places you like.")
            }
        }
    }
}
