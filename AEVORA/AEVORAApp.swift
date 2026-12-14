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

    /// The intro plays first; the app appears behind it while it zooms into the column.
    private enum LaunchStage {
        case intro, revealing, app
    }

    @State private var launchStage = LaunchStage.intro

    var body: some Scene {
        WindowGroup {
            ZStack {
                // The tabs are created only when they start to appear, so the map does
                // not ask for the user's position while the intro is still playing.
                if launchStage != .intro {
                    RootTabView()
                }
                if launchStage != .app {
                    IntroView {
                        if launchStage == .intro { launchStage = .revealing }
                    } onFinish: {
                        launchStage = .app
                    }
                    .zIndex(1)
                }
            }
            .environment(\.themePalette, palette)
            .tint(palette.brand)
            .preferredColorScheme(appearanceMode.colorScheme)
            .environment(\.locale, locale)
        }
    }
}
