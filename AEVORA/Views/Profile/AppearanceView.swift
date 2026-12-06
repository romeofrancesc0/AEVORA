import SwiftUI

/// Lets the user choose the mode and the color theme. Each choice is saved right away.
struct AppearanceView: View {
    let viewModel: ProfileViewModel

    var body: some View {
        List {
            Section("Mode") {
                ForEach(AppearanceMode.allCases) { mode in
                    CheckmarkRow(title: Text(mode.title), isSelected: mode == viewModel.appearanceMode) {
                        viewModel.selectAppearanceMode(mode)
                    }
                }
            }

            Section("Theme") {
                ForEach(AppTheme.allCases) { theme in
                    CheckmarkRow(title: Text(theme.title), isSelected: theme == viewModel.theme) {
                        viewModel.selectTheme(theme)
                    }
                }
            }
        }
        .appScreenBackground()
        .navigationTitle("Appearance")
        .navigationBarTitleDisplayMode(.inline)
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
