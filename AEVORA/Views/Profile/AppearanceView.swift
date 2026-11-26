import SwiftUI

/// Lets the user choose how the app looks. The choice is saved right away.
struct AppearanceView: View {
    let viewModel: ProfileViewModel

    var body: some View {
        List {
            Section {
                ForEach(AppAppearance.standardModes) { option in
                    optionRow(option)
                }
            }

            Section {
                ForEach(AppAppearance.palettes) { option in
                    optionRow(option)
                }
            }
        }
        .navigationTitle("Appearance")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func optionRow(_ option: AppAppearance) -> some View {
        let isSelected = option == viewModel.appearance

        return Button {
            viewModel.selectAppearance(option)
        } label: {
            HStack {
                Text(option.title)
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
        AppearanceView(viewModel: ProfileViewModel(settings: PreviewSettingsStore(appearance: .dark)))
    }
    .preferredColorScheme(.dark)
}
