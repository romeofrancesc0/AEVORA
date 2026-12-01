import Foundation

/// Color palette of the app. It is chosen separately from the mode,
/// so every theme can be used in light and in dark mode.
enum AppTheme: String, CaseIterable, Identifiable {
    case ocean
    case volcano
    case laurelForest

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .ocean: "Ocean"
        case .volcano: "Volcano"
        case .laurelForest: "Laurel Forest"
        }
    }
}
