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

            Section("Your position") {
                Text("The map asks for your position the first time you open it, to show where you are. It is used only while the app is open and the app does not save it. If you do not allow it, the map starts in Las Palmas de Gran Canaria.")
            }

            Section("Map search") {
                Text("When you search for a place, the text you type and the area of the map you are looking at are sent to Apple to find results. Apple handles this data under its own privacy policy.")
                Text("When you tap a place on the map, the app asks Apple for its address.")
            }

            Section("Collection") {
                Text("Your collections and the cover photos you choose are saved only on this iPhone. The app can only see the photos you pick yourself.")
            }

            Section("Assistant") {
                Text("The assistant runs on a computer of the AEVORA team, reached through a private, encrypted connection. To get an answer, your questions and the earlier messages of the conversation are sent there. They are not saved on that computer and are not used for anything else. On the phone, conversations are kept only while the app is open.")
                Text("Dictation asks for access to the microphone and to speech recognition the first time you use it. Apple turns your voice into text and may receive the recording to do so. The app does not keep it.")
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
