import Foundation

/// How the app looks.
///
/// System, light and dark follow the usual iOS modes. X, Y and Z are placeholders
/// for the color palettes from the shared design branches; they get real names
/// and colors when those palettes are connected.
enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark
    case x
    case y
    case z

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        case .x: "X"
        case .y: "Y"
        case .z: "Z"
        }
    }

    /// The standard iOS modes.
    static let standardModes: [AppAppearance] = [.system, .light, .dark]

    /// The custom color palettes.
    static let palettes: [AppAppearance] = [.x, .y, .z]
}
