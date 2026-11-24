import Foundation

enum DictationError: Error {
    /// The user denied microphone or speech recognition access.
    case notAuthorized
    /// Speech recognition cannot run right now (no recognizer, missing setup, audio error).
    case unavailable
}

/// Turns the user's voice into text while they speak.
@MainActor
protocol DictationService: AnyObject {
    /// Starts listening. `onTranscript` receives the full text recognized so
    /// far each time it changes. `onEnd` is called when listening stops on its own.
    func start(
        onTranscript: @escaping @MainActor (String) -> Void,
        onEnd: @escaping @MainActor () -> Void
    ) async throws

    func stop()
}
