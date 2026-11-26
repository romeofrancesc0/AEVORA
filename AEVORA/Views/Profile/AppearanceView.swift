import SwiftUI

/// Lets the user choose the mode and the color theme. Each choice is saved right away.
struct AppearanceView: View {
    let viewModel: ProfileViewModel

    var body: some View {
        List {
            Section("Mode") {
                ForEach(AppearanceMode.allCases) { mode in
                    optionRow(mode.title, isSelected: mode == viewModel.appearanceMode) {
                        viewModel.selectAppearanceMode(mode)
                    }
                }
            }

            Section("Theme") {
                ForEach(AppTheme.allCases) { theme in
                    optionRow(theme.title, isSelected: theme == viewModel.theme) {
                        viewModel.selectTheme(theme)
                    }
                }
            }
        }
        .navigationTitle("Appearance")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func optionRow(
        _ title: LocalizedStringResource,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
        // Buttons in a list take the accent color; the option name should look like plain text.
        .tint(.primary)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview("Light") {
    NavigationStack {
        AppearanceView(viewModel: ProfileViewModel(settings: PreviewSettingsStore()))
    }
}

#Preview("Dark") {
    NavigationStack {
        AppearanceView(viewModel: ProfileViewModel(settings: PreviewSettingsStore(mode: .dark, theme: .volcano)))
    }
    .preferredColorScheme(.dark)
}
