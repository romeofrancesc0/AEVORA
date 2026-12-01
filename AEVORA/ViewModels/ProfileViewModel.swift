import Foundation
import Observation

/// State of the Profile tab.
///
/// The appearance mode, the theme and the language are saved on the device.
@MainActor
@Observable
final class ProfileViewModel {
    private(set) var appearanceMode: AppearanceMode
    private(set) var theme: AppTheme
    private(set) var language: AppLanguage

    private let settings: SettingsStoring

    init(settings: SettingsStoring = UserDefaultsSettingsStore()) {
        self.settings = settings
        appearanceMode = settings.appearanceMode()
        theme = settings.theme()
        language = settings.language() ?? .device
    }

    func selectAppearanceMode(_ mode: AppearanceMode) {
        appearanceMode = mode
        settings.setAppearanceMode(mode)
    }

    func selectTheme(_ newTheme: AppTheme) {
        theme = newTheme
        settings.setTheme(newTheme)
    }

    func selectLanguage(_ newLanguage: AppLanguage) {
        language = newLanguage
        settings.setLanguage(newLanguage)
    }
}
