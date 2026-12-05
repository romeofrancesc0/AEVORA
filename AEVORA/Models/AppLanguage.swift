import Foundation

/// A language the app can be shown in.
enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case italian = "it"
    case french = "fr"
    case croatian = "hr"
    case german = "de"
    case spanish = "es"

    var id: String { rawValue }

    /// The name written in the language itself, like "Hrvatski", so everyone finds their own.
    var nativeName: String {
        let locale = Locale(identifier: rawValue)
        let name = locale.localizedString(forLanguageCode: rawValue) ?? rawValue
        return name.capitalized(with: locale)
    }

    /// The language iOS picked for the app from the device settings.
    static var device: AppLanguage {
        Bundle.main.preferredLocalizations.lazy.compactMap(AppLanguage.init(rawValue:)).first ?? .english
    }
}
