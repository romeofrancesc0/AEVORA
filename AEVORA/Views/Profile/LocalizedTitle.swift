import Foundation

/// A screen title in the given language, as plain text.
///
/// The navigation bar keeps a localized title in the old language after a language change.
/// It does update when the title text itself changes, so the screens on the Profile stack
/// pass their title through this function.
func localizedTitle(_ title: LocalizedStringResource, locale: Locale) -> String {
    var title = title
    title.locale = locale
    return String(localized: title)
}
