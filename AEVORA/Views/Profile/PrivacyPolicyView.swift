import SwiftUI

/// What the app does with the user's data. It only describes what the app really does today.
struct PrivacyPolicyView: View {
    var body: some View {
        List {
            Section {
                Text("AEVORA is a university project. This page explains which data the app uses and where it goes.")
            }

            Section("Account") {
                Text("The app has no user accounts. You never need to sign up or give your name or email address.")
            }

            Section("Map search") {
                Text("When you search for a place, the text you type and the area of the map you are looking at are sent to Apple to find results. Apple handles this data under its own privacy policy.")
            }

            Section("Settings") {
                Text("Your choices in the app are saved only on this iPhone. They are not sent anywhere.")
            }

            Section("Ads and tracking") {
                Text("The app shows no ads, does not track you and does not sell or share your data.")
            }

            Section("Contact") {
                Text("AEVORA is not a commercial app, so there is no contact address. You can find the team in About AEVORA.")
            }
        }
        .appScreenBackground()
        .navigationTitle("Privacy Policy")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("Light") {
    NavigationStack {
        PrivacyPolicyView()
    }
}

#Preview("Dark") {
    NavigationStack {
        PrivacyPolicyView()
    }
    .preferredColorScheme(.dark)
}
