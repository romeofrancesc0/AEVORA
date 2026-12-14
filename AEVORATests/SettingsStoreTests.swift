import Foundation
import Testing
@testable import AEVORA

struct SettingsDefaultsTests {
    @Test func newUsersGetVolcanoFollowingTheSystemAppearance() throws {
        let defaults = try #require(UserDefaults(suiteName: "SettingsDefaultsTests"))
        defaults.removePersistentDomain(forName: "SettingsDefaultsTests")
        let store = UserDefaultsSettingsStore(defaults: defaults)
        #expect(store.theme() == .volcano)
        #expect(store.appearanceMode() == .system)
    }
}
