import CoreLocation

/// Reads the user's position with Core Location, only while the app is in use.
/// The position is used to center the map and is never saved or logged.
@MainActor
final class CoreLocationProvider: NSObject, LocationProviding {
    private let manager = CLLocationManager()
    /// Waits for the user's answer to the question of iOS.
    private var answer: CheckedContinuation<Void, Never>?

    override init() {
        super.init()
        manager.delegate = self
    }

    func currentPosition() async -> CLLocationCoordinate2D? {
        guard await requestAccess() else { return nil }
        do {
            // The first update with a position is enough: the map follows the user by itself.
            for try await update in CLLocationUpdate.liveUpdates() {
                if let location = update.location {
                    return location.coordinate
                }
            }
        } catch {
            return nil
        }
        return nil
    }

    /// Asks for access the first time and returns true when the app may use the position.
    private func requestAccess() async -> Bool {
        if manager.authorizationStatus == .notDetermined, answer == nil {
            await withCheckedContinuation { continuation in
                answer = continuation
                manager.requestWhenInUseAuthorization()
            }
        }
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            return true
        default:
            return false
        }
    }

    private func authorizationDidChange() {
        // iOS also reports the status when the manager starts, before the user has answered.
        guard manager.authorizationStatus != .notDetermined else { return }
        answer?.resume()
        answer = nil
    }
}

extension CoreLocationProvider: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            self.authorizationDidChange()
        }
    }
}
