import SwiftUI

/// Lets the user choose the language of the app. The choice is saved right away.
struct LanguageView: View {
    let viewModel: ProfileViewModel
    // The navigation bar keeps its title text until this view is drawn again.
    // Reading the locale redraws the view when the user picks another language.
    @Environment(\.locale) private var locale

    var body: some View {
        List {
            ForEach(AppLanguage.allCases) { language in
                CheckmarkRow(title: Text(verbatim: language.nativeName), isSelected: language == viewModel.language) {
                    viewModel.selectLanguage(language)
                }
            }
        }
        .navigationTitle("Language")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("Light") {
    NavigationStack {
        LanguageView(viewModel: ProfileViewModel(settings: PreviewSettingsStore()))
    }
}

#Preview("Dark") {
    NavigationStack {
        LanguageView(viewModel: ProfileViewModel(settings: PreviewSettingsStore(language: .croatian)))
    }
    .preferredColorScheme(.dark)
}
