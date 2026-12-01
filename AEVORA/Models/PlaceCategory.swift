import Foundation

/// The kind of a place. Used to filter places inside collections.
enum PlaceCategory: String, Codable, CaseIterable, Identifiable {
    case landmark
    case museum
    case food
    case beach
    case nature
    case nightlife
    case shopping
    case other

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .landmark: "Landmarks"
        case .museum: "Museums"
        case .food: "Food and drink"
        case .beach: "Beaches"
        case .nature: "Nature"
        case .nightlife: "Nightlife"
        case .shopping: "Shopping"
        case .other: "Other"
        }
    }

    var systemImage: String {
        switch self {
        case .landmark: "building.columns"
        case .museum: "paintpalette"
        case .food: "fork.knife"
        case .beach: "beach.umbrella"
        case .nature: "leaf"
        case .nightlife: "moon.stars"
        case .shopping: "bag"
        case .other: "mappin"
        }
    }
}
