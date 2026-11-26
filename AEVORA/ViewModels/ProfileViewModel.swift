import Foundation
import Observation

/// State of the Profile tab.
///
/// The appearance mode and the theme are saved on the device. The language is
/// still a fixed example value; choosing it comes in a later step.
@MainActor
@Observable
final class ProfileViewModel {
    private(set) var appearanceMode: AppearanceMode
    private(set) var theme: AppTheme

    private let languageCode = "en"
    private let settings: SettingsStoring

    init(settings: SettingsStoring = UserDefaultsSettingsStore()) {
        self.settings = settings
        appearanceMode = settings.appearanceMode()
        theme = settings.theme()
    }

    /// Name of the selected language, written in the language the app is shown in.
    var languageName: String {
        let appLanguage = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
        let name = appLanguage.localizedString(forLanguageCode: languageCode) ?? languageCode
        return name.capitalized(with: appLanguage)
    }

    func selectAppearanceMode(_ mode: AppearanceMode) {
        appearanceMode = mode
        settings.setAppearanceMode(mode)
    }

    func selectTheme(_ newTheme: AppTheme) {
        theme = newTheme
        settings.setTheme(newTheme)
    }
}
