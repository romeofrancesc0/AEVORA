import Foundation

/// Keeps the settings in `UserDefaults`, so they stay on the device only.
struct UserDefaultsSettingsStore: SettingsStoring {
    /// Key of the saved appearance. The app root can read it with `@AppStorage`
    /// to apply the chosen appearance to every screen.
    static let appearanceKey = "appearance"

    var defaults: UserDefaults = .standard

    func appearance() -> AppAppearance {
        guard let saved = defaults.string(forKey: Self.appearanceKey) else { return .system }
        return AppAppearance(rawValue: saved) ?? .system
    }

    func setAppearance(_ appearance: AppAppearance) {
        defaults.set(appearance.rawValue, forKey: Self.appearanceKey)
    }
}
