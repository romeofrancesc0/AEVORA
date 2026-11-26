import Foundation
import Observation

/// State of the Profile tab.
///
/// The appearance is saved on the device. The language is still a fixed
/// example value; choosing it comes in a later step.
@MainActor
@Observable
final class ProfileViewModel {
    private(set) var appearance: AppAppearance

    private let languageCode = "en"
    private let settings: SettingsStoring

    init(settings: SettingsStoring = UserDefaultsSettingsStore()) {
        self.settings = settings
        appearance = settings.appearance()
    }

    /// Name of the selected language, written in the language the app is shown in.
    var languageName: String {
        let appLanguage = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
        let name = appLanguage.localizedString(forLanguageCode: languageCode) ?? languageCode
        return name.capitalized(with: appLanguage)
    }

    func selectAppearance(_ newAppearance: AppAppearance) {
        appearance = newAppearance
        settings.setAppearance(newAppearance)
    }
}
