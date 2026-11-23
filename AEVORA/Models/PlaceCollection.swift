import Foundation

/// A named group of places, like a playlist. There is no limit on the number of places.
struct PlaceCollection: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    /// SF Symbol shown next to the name.
    var symbol: String
    var createdAt: Date = .now
    var places: [SavedPlace] = []
    /// Name of the cover photo file, or nil when the collection has no cover.
    var coverFileName: String?

    /// Icons the user can choose for a collection.
    static let symbols = [
        "star.fill", "heart.fill", "bookmark.fill", "flag.fill",
        "fork.knife", "cup.and.saucer.fill", "beach.umbrella.fill", "leaf.fill",
        "building.columns.fill", "camera.fill", "moon.stars.fill", "bag.fill",
    ]
}
