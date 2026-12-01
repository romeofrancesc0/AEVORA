import SwiftUI
import UIKit

/// The colors and gradients of one look of the app. The user picks one of
/// the three themes in the settings; every screen reads the current one
/// from the environment (`@Environment(\.themePalette)`).
struct ThemePalette: Identifiable, Equatable {
    enum ID: String, CaseIterable, Identifiable {
        case ocean
        case volcano
        case laurisilva

        var id: Self { self }

        /// Name shown in the settings.
        var title: LocalizedStringResource {
            switch self {
            case .ocean: "Ocean"
            case .volcano: "Volcano"
            case .laurisilva: "Laurel Forest"
            }
        }

        var theme: ThemePalette {
            switch self {
            case .ocean: .ocean
            case .volcano: .volcano
            case .laurisilva: .laurisilva
            }
        }
    }

    /// The seven colors of the soft background, from top to bottom.
    struct Background: Equatable {
        let top: Color
        let topSoft: Color
        let middle: Color
        let middleWarm: Color
        let bottom: Color
        let bottomGlow: Color
        let bottomEnd: Color
    }

    let id: ID
    /// Main color, used for tints and highlights. Adapts to light and dark mode.
    let brand: Color
    /// Same color in light and dark mode: for fills that carry white text or icons.
    let brandSolid: Color
    /// Second color, used for "live" states such as dictation and for warnings.
    let accent: Color
    /// Fill for prominent surfaces. Reads well with white text in light and dark mode.
    let brandGradient: LinearGradient
    let accentGradient: LinearGradient
    let background: Background
}

// MARK: - The three themes

extension ThemePalette {
    /// "Oceano e tramonto": the Atlantic teal of Las Palmas against a warm sunset coral.
    static let ocean = ThemePalette(
        id: .ocean,
        brand: Color(light: 0x0B8A99, dark: 0x35C6D4),
        brandSolid: Color(hex: 0x0B8A99),
        accent: Color(light: 0xFF7A59, dark: 0xFF9473),
        brandGradient: .diagonal(0x0B8A99, 0x2563EB),
        accentGradient: .diagonal(0xFF8A5C, 0xF0507A),
        background: Background(
            top: Color(light: 0xD6F1F3, dark: 0x0A2A33),
            topSoft: Color(light: 0xE3F6F7, dark: 0x0C3340),
            middle: Color(light: 0xF6FBFA, dark: 0x101C34),
            middleWarm: Color(light: 0xFFEFE4, dark: 0x1D1B3A),
            bottom: Color(light: 0xFFF1E3, dark: 0x14172B),
            bottomGlow: Color(light: 0xFFDCCB, dark: 0x2B1B35),
            bottomEnd: Color(light: 0xFFE9D6, dark: 0x3A2030)
        )
    )

    /// "Volcán y Calima": glowing lava against the golden haze of the calima
    /// by day and a deep basalt night by night.
    static let volcano = ThemePalette(
        id: .volcano,
        brand: Color(light: 0xD63A1E, dark: 0xFF7A4D),
        brandSolid: Color(hex: 0xC7341C),
        accent: Color(light: 0xB45309, dark: 0xFBBF24),
        brandGradient: .diagonal(0xD63A1E, 0x9C1048),
        accentGradient: .diagonal(0xFBBF24, 0xF97316),
        background: Background(
            top: Color(light: 0xFFF3DC, dark: 0x0E0B1F),
            topSoft: Color(light: 0xFDE7C2, dark: 0x17102E),
            middle: Color(light: 0xFFF8EE, dark: 0x120E16),
            middleWarm: Color(light: 0xFCE0D6, dark: 0x241024),
            bottom: Color(light: 0xF3E3F1, dark: 0x1E0C14),
            bottomGlow: Color(light: 0xFAD2C4, dark: 0x4A140F),
            bottomEnd: Color(light: 0xE9DCF3, dark: 0x2E0C1E)
        )
    )

    /// "Laurisilva y Buganvilla": the deep green of the Canary laurel forest
    /// in its mist, with the bright bougainvillea of the island walls.
    static let laurisilva = ThemePalette(
        id: .laurisilva,
        brand: Color(light: 0x0E7A55, dark: 0x34D399),
        brandSolid: Color(hex: 0x0E7A55),
        accent: Color(light: 0xBE185D, dark: 0xF472B6),
        brandGradient: .diagonal(0x0E7A55, 0x134E4A),
        accentGradient: .diagonal(0xEC4899, 0xA21CAF),
        background: Background(
            top: Color(light: 0xE3F1E8, dark: 0x071612),
            topSoft: Color(light: 0xEDF6F0, dark: 0x0B1F18),
            middle: Color(light: 0xF8FBF8, dark: 0x0C1411),
            middleWarm: Color(light: 0xF4EEF3, dark: 0x1A1220),
            bottom: Color(light: 0xFBEFF4, dark: 0x0E1512),
            bottomGlow: Color(light: 0xF9D9E8, dark: 0x3A1030),
            bottomEnd: Color(light: 0xEEF3E6, dark: 0x10231B)
        )
    )

    static func == (lhs: ThemePalette, rhs: ThemePalette) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Environment

private struct ThemePaletteKey: EnvironmentKey {
    static let defaultValue = ThemePalette.ocean
}

extension EnvironmentValues {
    /// The theme chosen by the user. Set once at the root of the app.
    var themePalette: ThemePalette {
        get { self[ThemePaletteKey.self] }
        set { self[ThemePaletteKey.self] = newValue }
    }
}

// MARK: - Helpers

extension Font {
    /// Rounded system font: friendlier than the default, still fully Dynamic Type.
    static func rounded(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .rounded, weight: weight)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(UIColor(hex: hex))
    }

    /// A color that switches between two values with light and dark mode.
    init(light: UInt32, dark: UInt32) {
        self.init(UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }
}

private extension LinearGradient {
    /// Two-color gradient from the top-left to the bottom-right corner.
    static func diagonal(_ start: UInt32, _ end: UInt32) -> LinearGradient {
        LinearGradient(
            colors: [Color(hex: start), Color(hex: end)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
