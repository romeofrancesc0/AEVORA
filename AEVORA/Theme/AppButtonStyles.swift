import SwiftUI

/// The main action of a screen: white text on the theme gradient, in a capsule.
struct AppProminentButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        StyledLabel(configuration: configuration)
    }

    private struct StyledLabel: View {
        let configuration: ButtonStyleConfiguration
        @Environment(\.themePalette) private var theme
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .font(.rounded(.headline, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 22)
                .padding(.vertical, 14)
                .background(theme.brandGradient, in: Capsule())
                .shadow(color: theme.brandSolid.opacity(0.35), radius: 10, y: 5)
                .opacity(isEnabled ? 1 : 0.5)
                .scaleEffect(configuration.isPressed ? 0.96 : 1)
                .animation(.snappy(duration: 0.2), value: configuration.isPressed)
        }
    }
}

/// A second action next to the main one: colored text on glass, in a capsule.
/// Destructive buttons are red.
struct AppSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        StyledLabel(configuration: configuration)
    }

    private struct StyledLabel: View {
        let configuration: ButtonStyleConfiguration
        @Environment(\.themePalette) private var theme
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .font(.rounded(.headline, weight: .semibold))
                .foregroundStyle(configuration.role == .destructive ? Color.red : theme.brand)
                .padding(.horizontal, 22)
                .padding(.vertical, 14)
                .appGlass(in: Capsule())
                .opacity(isEnabled ? 1 : 0.5)
                .scaleEffect(configuration.isPressed ? 0.96 : 1)
                .animation(.snappy(duration: 0.2), value: configuration.isPressed)
        }
    }
}

extension ButtonStyle where Self == AppProminentButtonStyle {
    static var appProminent: AppProminentButtonStyle { AppProminentButtonStyle() }
}

extension ButtonStyle where Self == AppSecondaryButtonStyle {
    static var appSecondary: AppSecondaryButtonStyle { AppSecondaryButtonStyle() }
}

#Preview {
    ZStack {
        AppBackground()
        VStack(spacing: 16) {
            Button {} label: {
                Label {
                    Text(verbatim: "Open in Maps")
                } icon: {
                    Image(systemName: "map")
                }
            }
            .buttonStyle(.appProminent)

            Button(role: .destructive) {} label: {
                Text(verbatim: "Remove")
            }
            .buttonStyle(.appSecondary)

            Button {} label: {
                Text(verbatim: "Disabled")
            }
            .buttonStyle(.appSecondary)
            .disabled(true)
        }
    }
}
