import SwiftUI

@main
struct AEVORAApp: App {
    @State private var themeStore = ThemeStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(themeStore)
                .environment(\.themePalette, themeStore.theme)
                .tint(themeStore.theme.brand)
        }
    }
}
