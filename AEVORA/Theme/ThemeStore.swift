import Foundation
import Observation

/// Remembers which theme the user picked. The choice is kept on the device only.
///
/// One instance lives at the root of the app and is shared through the
/// environment, so the settings can change it and every screen follows.
@MainActor
@Observable
final class ThemeStore {
    private static let defaultsKey = "appTheme"

    var selection: ThemePalette.ID {
        didSet { defaults.set(selection.rawValue, forKey: Self.defaultsKey) }
    }

    var theme: ThemePalette { selection.theme }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let saved = defaults.string(forKey: Self.defaultsKey).flatMap(ThemePalette.ID.init(rawValue:))
        self.selection = saved ?? .ocean
    }
}
