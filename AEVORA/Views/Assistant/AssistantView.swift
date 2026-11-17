import SwiftUI

struct AssistantView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Assistant",
                systemImage: "sparkles",
                description: Text("Coming soon")
            )
            .navigationTitle("Assistant")
        }
    }
}

#Preview {
    AssistantView()
}
