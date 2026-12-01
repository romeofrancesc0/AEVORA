import SwiftUI

struct ProfileView: View {
    @State private var viewModel = ProfileViewModel()

    var body: some View {
        NavigationStack {
            List {
                Section("Settings") {
                    SettingsRow(title: "Language", systemImage: "globe", value: Text(viewModel.languageName))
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
