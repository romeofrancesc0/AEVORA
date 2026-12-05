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
                            systemImage: "globe.europe.africa.fill",
                            value: Text(verbatim: viewModel.language.nativeName)
                        )
                    }
                    NavigationLink {
                        AppearanceView(viewModel: viewModel)
                    } label: {
                        SettingsRowLabel(
                            title: "Appearance",
                            systemImage: "paintpalette.fill",
                            value: Text("\(Text(viewModel.appearanceMode.title)) · \(Text(viewModel.theme.title))")
                        )
                    }
                }

                Section("About") {
                    NavigationLink {
                        AboutView()
                    } label: {
                        SettingsRowLabel(title: "About AEVORA", systemImage: "info")
                    }
                    NavigationLink {
                        PrivacyPolicyView()
                    } label: {
                        SettingsRowLabel(title: "Privacy Policy", systemImage: "hand.raised.fill")
                    }
                }
            }
            .appScreenBackground()
            .navigationTitle(localizedTitle("Profile", locale: locale))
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
