import SwiftUI

/// Le quattro sezioni della barra in basso.
enum AppTab: Hashable, CaseIterable {
    case map
    case collection
    case assistant
    case profile

    var title: LocalizedStringKey {
        switch self {
        case .map: "Map"
        case .collection: "Collection"
        case .assistant: "Assistant"
        case .profile: "Profile"
        }
    }

    var systemImage: String {
        switch self {
        case .map: "map"
        case .collection: "rectangle.stack"
        case .assistant: "sparkles"
        case .profile: "person.crop.circle"
        }
    }
}

struct RootTabView: View {
    @State private var selection: AppTab = .map

    var body: some View {
        TabView(selection: $selection) {
            MapView()
                .tabItem { Label(AppTab.map.title, systemImage: AppTab.map.systemImage) }
                .tag(AppTab.map)

            CollectionView()
                .tabItem { Label(AppTab.collection.title, systemImage: AppTab.collection.systemImage) }
                .tag(AppTab.collection)

            AssistantView()
                .tabItem { Label(AppTab.assistant.title, systemImage: AppTab.assistant.systemImage) }
                .tag(AppTab.assistant)

            ProfileView()
                .tabItem { Label(AppTab.profile.title, systemImage: AppTab.profile.systemImage) }
                .tag(AppTab.profile)
        }
    }
}

#Preview {
    RootTabView()
}
