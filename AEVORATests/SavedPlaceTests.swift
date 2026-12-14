import Foundation
import Testing
@testable import AEVORA

struct SavedPlaceTests {
    @Test func catalogPlaceKeepsItsCatalogId() {
        let saved = SavedPlace(CatalogPlace.sample(id: "casa-de-colon", name: "Casa de Colón", category: .museum))
        #expect(saved.id == "casa-de-colon")
        #expect(saved.name == "Casa de Colón")
        #expect(saved.category == .museum)
    }

    @Test func mapPlaceFromTheCatalogKeepsItsCatalogId() {
        let place = Place(CatalogPlace.sample(id: "playa-de-las-canteras"))
        #expect(SavedPlace(place).id == "playa-de-las-canteras")
    }

    @Test func otherMapPlaceGetsAnIdFromNameAndPosition() {
        let place = Place(name: "Bar Sol", address: "Calle Mayor 1", category: .food, latitude: 28.1, longitude: -15.4)
        let saved = SavedPlace(place)
        #expect(saved.id == "map:Bar Sol@28.10000,-15.40000")
        #expect(saved.address == "Calle Mayor 1")
        #expect(saved.category == .food)
    }

    @Test func samePlaceFoundTwiceHasTheSameId() {
        let first = Place(name: "Bar Sol", address: nil, latitude: 28.1, longitude: -15.4)
        let second = Place(name: "Bar Sol", address: "Calle Mayor 1", latitude: 28.1, longitude: -15.4)
        #expect(first.id != second.id)
        #expect(SavedPlace(first).id == SavedPlace(second).id)
    }

    @Test func missingCategoryAndAddressGetDefaults() {
        let saved = SavedPlace(Place(name: "Kiosk", address: nil, latitude: 28.1, longitude: -15.4))
        #expect(saved.category == .other)
        #expect(saved.address.isEmpty)
    }

    @Test func mapsLinkHasThePositionAndTheName() throws {
        let url = try #require(SavedPlace.sample(name: "Casa de Colón").mapsURL)
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
        #expect(url.host() == "maps.apple.com")
        #expect(items?.first { $0.name == "ll" }?.value == "28.1,-15.4")
        #expect(items?.first { $0.name == "q" }?.value == "Casa de Colón")
    }
}
