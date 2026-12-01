import Foundation
import Observation

/// State of the About AEVORA screen: the app version and the team.
@MainActor
@Observable
final class AboutViewModel {
    let teamMembers = ["Francesco Romeo", "Marko Jelčić"]

    /// Version shown to the user, for example "1.0 (1)".
    let version: String

    init(bundle: Bundle = .main) {
        let release = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
        let build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
        version = "\(release) (\(build))"
    }
}
