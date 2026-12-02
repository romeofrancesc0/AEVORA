import MapKit

extension PlaceCategory {
    /// The category of an Apple Maps place, or nil when it fits none of ours.
    init?(_ category: MKPointOfInterestCategory?) {
        guard let category else { return nil }
        switch category {
        case .museum:
            self = .museum
        case .beach:
            self = .beach
        case .restaurant, .cafe, .bakery, .brewery, .winery, .foodMarket:
            self = .food
        case .nightlife:
            self = .nightlife
        case .store:
            self = .shopping
        case .park, .nationalPark, .campground:
            self = .nature
        default:
            // Castles, monuments and landmarks only got their own categories in iOS 18.
            // Their raw values can be compared on iOS 17 as well.
            guard PlaceCategory.landmarkRawValues.contains(category.rawValue) else { return nil }
            self = .landmark
        }
    }

    private static let landmarkRawValues: Set<String> = [
        "MKPOICategoryLandmark",
        "MKPOICategoryCastle",
        "MKPOICategoryFortress",
        "MKPOICategoryNationalMonument",
    ]
}
