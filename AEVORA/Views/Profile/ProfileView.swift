import SwiftUI

struct ProfileView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Profile",
                systemImage: "person.crop.circle",
                description: Text("Coming soon")
            )
            .navigationTitle("Profile")
        }
    }
}

#Preview {
    ProfileView()
}
