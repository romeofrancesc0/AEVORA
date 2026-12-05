import SwiftUI

@main
struct AEVORAApp: App {
    // The Appearance and Language screens save these choices; reading them here
    // makes every screen follow as soon as the user picks something.
    @AppStorage(UserDefaultsSettingsStore.appearanceModeKey)
    private var appearanceModeValue = AppearanceMode.system.rawValue
    @AppStorage(UserDefaultsSettingsStore.themeKey)
    private var themeValue = UserDefaultsSettingsStore.defaultTheme.rawValue
    @AppStorage(UserDefaultsSettingsStore.languageKey)
    private var languageCode: String?

    private var appearanceMode: AppearanceMode {
        AppearanceMode(rawValue: appearanceModeValue) ?? .system
    }

    private var palette: ThemePalette {
        (AppTheme(rawValue: themeValue) ?? UserDefaultsSettingsStore.defaultTheme).palette
    }

    /// The chosen language, or the device one while the user has not picked any.
    private var locale: Locale {
        languageCode.map(Locale.init(identifier:)) ?? .autoupdatingCurrent
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(\.themePalette, palette)
                .tint(palette.brand)
                .preferredColorScheme(appearanceMode.colorScheme)
                .environment(\.locale, locale)
        }
    }
}
