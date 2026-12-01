import SwiftUI

@main
struct AEVORAApp: App {
    // The Appearance screen saves these two choices; reading them here makes
    // every screen follow as soon as the user picks something.
    @AppStorage(UserDefaultsSettingsStore.appearanceModeKey)
    private var appearanceModeValue = AppearanceMode.system.rawValue
    @AppStorage(UserDefaultsSettingsStore.themeKey)
    private var themeValue = UserDefaultsSettingsStore.defaultTheme.rawValue

    private var appearanceMode: AppearanceMode {
        AppearanceMode(rawValue: appearanceModeValue) ?? .system
    }

    private var palette: ThemePalette {
        (AppTheme(rawValue: themeValue) ?? UserDefaultsSettingsStore.defaultTheme).palette
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(\.themePalette, palette)
                .tint(palette.brand)
                .preferredColorScheme(appearanceMode.colorScheme)
        }
    }
}
