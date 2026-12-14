import CoreLocation

/// Where the user is. Injected into ViewModels so previews and tests can replace it.
@MainActor
protocol LocationProviding {
    /// Asks for access while the app is in use (iOS asks only the first time) and waits for the
    /// user's position. Returns nil when the app may not use it.
    func currentPosition() async -> CLLocationCoordinate2D?
}
