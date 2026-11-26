import Foundation
import Observation

/// State of the Profile tab.
///
/// For now it only holds fixed example values, so the screen can be designed.
/// Saving the language and the appearance comes in a later step.
@MainActor
@Observable
final class ProfileViewModel {
    let appearanceName: LocalizedStringResource = "System"

    private let languageCode = "en"

    /// Name of the selected language, written in the language the app is shown in.
    var languageName: String {
        let appLanguage = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
        let name = appLanguage.localizedString(forLanguageCode: languageCode) ?? languageCode
        return name.capitalized(with: appLanguage)
    }
}
