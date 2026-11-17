import SwiftUI

struct CollectionView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Collection",
                systemImage: "rectangle.stack",
                description: Text("Coming soon")
            )
            .navigationTitle("Collection")
        }
    }
}

#Preview {
    CollectionView()
}
