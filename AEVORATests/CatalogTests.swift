import Foundation
import Testing
@testable import AEVORA

/// Checks the real catalog that is shipped inside the app, so a mistake in the JSON file shows up here.
struct CatalogTests {
    let places: [CatalogPlace]

    init() throws {
        places = try BundledPlaceCatalog().allPlaces()
    }

    @Test func catalogIsNotEmpty() {
        #expect(!places.isEmpty)
    }

    @Test func idsAreUnique() {
        let ids = places.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func idsUseLowercaseLettersAndHyphens() {
        for place in places {
            #expect(place.id.allSatisfy { $0.isLowercase || $0.isNumber || $0 == "-" }, "\(place.id)")
        }
    }

    @Test func everyPlaceHasSummaryAndDetailsInEveryLanguage() {
        for place in places {
            for language in AppLanguage.allCases {
                let summary = place.summary[language.rawValue] ?? ""
                let details = place.details[language.rawValue] ?? ""
                #expect(!summary.isEmpty, "\(place.id): summary in \(language.rawValue)")
                #expect(!details.isEmpty, "\(place.id): details in \(language.rawValue)")
            }
        }
    }

    @Test func detailsAreLongerThanTheSummary() {
        for place in places {
            for language in AppLanguage.allCases {
                #expect(
                    place.details(in: language).count > place.summary(in: language).count,
                    "\(place.id) in \(language.rawValue)")
            }
        }
    }

    @Test func placesAreOnGranCanaria() {
        for place in places {
            #expect((27.7...28.3).contains(place.latitude), "\(place.id)")
            #expect((-15.9 ... -15.3).contains(place.longitude), "\(place.id)")
        }
    }

    @Test func startPointIsInTheCatalogAndFeatured() throws {
        let start = try #require(places.first { $0.id == "plaza-de-espana" })
        #expect(start.featured)
    }

    @Test func featuredPlacesAreOnlyTheFeaturedOnes() throws {
        let featured = try BundledPlaceCatalog().featuredPlaces()
        #expect(!featured.isEmpty)
        #expect(featured.allSatisfy { $0.featured })
    }

    @Test func searchIgnoresCaseAndAccents() throws {
        let found = try BundledPlaceCatalog().search("plaza de espana")
        #expect(found.contains { $0.id == "plaza-de-espana" })
    }

    @Test func emptySearchFindsNothing() throws {
        #expect(try BundledPlaceCatalog().search("   ").isEmpty)
    }
}

/// The logic of one catalog place, with places made for the test.
struct CatalogPlaceTests {
    @Test func descriptionInTheRequestedLanguage() {
        let place = CatalogPlace.sample(
            summary: ["en": "Short", "it": "Breve"],
            details: ["en": "Long", "it": "Lunga"])
        #expect(place.summary(in: .italian) == "Breve")
        #expect(place.details(in: .italian) == "Lunga")
    }

    @Test func missingLanguageFallsBackToEnglish() {
        let place = CatalogPlace.sample(summary: ["en": "Short"], details: ["en": "Long"])
        #expect(place.summary(in: .croatian) == "Short")
        #expect(place.details(in: .croatian) == "Long")
    }

    @Test func noTextAtAllGivesAnEmptyString() {
        let place = CatalogPlace.sample(summary: [:], details: [:])
        #expect(place.summary(in: .english).isEmpty)
        #expect(place.details(in: .english).isEmpty)
    }

    @Test func matchesNameOrAddress() {
        let place = CatalogPlace.sample(name: "Catedral de Santa Ana", address: "Calle Obispo Codina")
        #expect(place.matches("catedral"))
        #expect(place.matches("OBISPO"))
        #expect(!place.matches("playa"))
    }

    @Test func becomesAPlaceOnTheMap() {
        let catalogPlace = CatalogPlace.sample(name: "Sample Place", category: .beach)
        let place = Place(catalogPlace)
        #expect(place.name == "Sample Place")
        #expect(place.category == .beach)
        #expect(place.catalogPlace == catalogPlace)
    }
}

struct AppLanguageTests {
    @Test func languageOfALocale() {
        #expect(AppLanguage(Locale(identifier: "it")) == .italian)
        #expect(AppLanguage(Locale(identifier: "fr_FR")) == .french)
        #expect(AppLanguage(Locale(identifier: "hr")) == .croatian)
    }

    @Test func unsupportedLanguageGivesTheDeviceOne() {
        #expect(AppLanguage(Locale(identifier: "ja")) == AppLanguage.device)
    }

    @Test func rawValuesAreTheLanguageCodes() {
        #expect(AppLanguage.allCases.map(\.rawValue) == ["en", "it", "fr", "hr", "de", "es"])
    }
}
