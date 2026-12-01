import SwiftUI

struct ProfileView: View {
    @State private var viewModel = ProfileViewModel()
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            List {
                Section("Settings") {
                    NavigationLink {
                        LanguageView(viewModel: viewModel)
                    } label: {
                        SettingsRowLabel(
                            title: "Language",
                            systemImage: "globe",
                            value: Text(verbatim: viewModel.language.nativeName)
                        )
                    }
                    NavigationLink {
                        AppearanceView(viewModel: viewModel)
                    } label: {
                        SettingsRowLabel(
                            title: "Appearance",
                            systemImage: "circle.lefthalf.filled",
                            value: Text("\(Text(viewModel.appearanceMode.title)) · \(Text(viewModel.theme.title))")
                        )
                    }
                }

                Section("About") {
                    NavigationLink {
                        AboutView()
                    } label: {
                        Label("About AEVORA", systemImage: "info.circle")
                    }
                    NavigationLink {
                        PrivacyPolicyView()
                    } label: {
                        Label("Privacy Policy", systemImage: "hand.raised")
                    }
                }
            }
            // The navigation bar keeps its old title after a language change,
            // so the list is rebuilt for each language.
            .id(locale.identifier)
            .navigationTitle("Profile")
        }
    }
}

#Preview("Light") {
    ProfileView()
}

#Preview("Dark") {
    ProfileView()
        .preferredColorScheme(.dark)
}
