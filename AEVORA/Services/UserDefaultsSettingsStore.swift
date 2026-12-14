import Foundation

/// Keeps the settings in `UserDefaults`, so they stay on the device only.
struct UserDefaultsSettingsStore: SettingsStoring {
    /// Keys of the saved settings. The app root can read them with `@AppStorage`
    /// to apply the chosen mode, theme and language to every screen.
    static let appearanceModeKey = "appearanceMode"
    static let themeKey = "theme"
    static let languageKey = "language"

    /// Theme used until the user picks one.
    static let defaultTheme = AppTheme.volcano

    var defaults: UserDefaults = .standard

    func appearanceMode() -> AppearanceMode {
        guard let saved = defaults.string(forKey: Self.appearanceModeKey) else { return .system }
        return AppearanceMode(rawValue: saved) ?? .system
    }

    func setAppearanceMode(_ mode: AppearanceMode) {
        defaults.set(mode.rawValue, forKey: Self.appearanceModeKey)
    }

    func theme() -> AppTheme {
        guard let saved = defaults.string(forKey: Self.themeKey) else { return Self.defaultTheme }
        return AppTheme(rawValue: saved) ?? Self.defaultTheme
    }

    func setTheme(_ theme: AppTheme) {
        defaults.set(theme.rawValue, forKey: Self.themeKey)
    }

    func language() -> AppLanguage? {
        defaults.string(forKey: Self.languageKey).flatMap(AppLanguage.init(rawValue:))
    }

    func setLanguage(_ language: AppLanguage) {
        defaults.set(language.rawValue, forKey: Self.languageKey)
    }
}
