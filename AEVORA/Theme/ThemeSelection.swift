import SwiftUI

// What the user picks in Profile > Appearance (`AppTheme`, `AppearanceMode`)
// turned into what SwiftUI needs to draw the app.

extension AppTheme {
    /// The colors of this theme.
    var palette: ThemePalette {
        switch self {
        case .ocean: .ocean
        case .volcano: .volcano
        case .laurelForest: .laurelForest
        }
    }
}

extension AppearanceMode {
    /// The color scheme to force, or `nil` to follow the iOS settings.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
