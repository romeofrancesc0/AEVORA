import AVFoundation
import Foundation
import Speech

/// Dictation built on Apple's Speech framework, using the device language.
@MainActor
final class SpeechDictationService: DictationService {
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var isTapInstalled = false
    /// Changes on every stop, so late callbacks of an old session are ignored.
    private var generation = 0

    func start(
        onTranscript: @escaping @MainActor (String) -> Void,
        onEnd: @escaping @MainActor () -> Void
    ) async throws {
        teardown()

        // Asking for a permission without its usage description would crash the app.
        guard Self.hasUsageDescriptions else { throw DictationError.unavailable }
        guard await Self.requestPermissions() else { throw DictationError.notAuthorized }
        try Task.checkCancellation()

        guard let recognizer = SFSpeechRecognizer(locale: .current) ?? SFSpeechRecognizer(),
              recognizer.isAvailable else {
            throw DictationError.unavailable
        }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)

            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            self.request = request

            Self.installTap(on: audioEngine.inputNode, request: request)
            isTapInstalled = true
            audioEngine.prepare()
            try audioEngine.start()

            let currentGeneration = generation
            task = Self.makeTask(recognizer: recognizer, request: request) { [weak self] text, finished in
                guard let self, self.generation == currentGeneration else { return }
                if let text { onTranscript(text) }
                if finished {
                    self.teardown()
                    onEnd()
                }
            }
        } catch {
            teardown()
            throw DictationError.unavailable
        }
    }

    func stop() {
        teardown()
    }

    private func teardown() {
        generation += 1
        if audioEngine.isRunning { audioEngine.stop() }
        if isTapInstalled {
            audioEngine.inputNode.removeTap(onBus: 0)
            isTapInstalled = false
        }
        request?.endAudio()
        request = nil
        task?.cancel()
        task = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    // MARK: - Helpers that run off the main actor

    private static var hasUsageDescriptions: Bool {
        ["NSMicrophoneUsageDescription", "NSSpeechRecognitionUsageDescription"].allSatisfy {
            Bundle.main.object(forInfoDictionaryKey: $0) != nil
        }
    }

    private nonisolated static func requestPermissions() async -> Bool {
        let speechAllowed = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
        guard speechAllowed else { return false }
        return await AVAudioApplication.requestRecordPermission()
    }

    /// The audio tap is called on a real-time audio thread, so it must not be main-actor code.
    private nonisolated static func installTap(
        on input: AVAudioInputNode,
        request: SFSpeechAudioBufferRecognitionRequest
    ) {
        let format = input.outputFormat(forBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }
    }

    /// The recognition handler is called on an arbitrary queue; results are hopped to the main actor.
    private nonisolated static func makeTask(
        recognizer: SFSpeechRecognizer,
        request: SFSpeechAudioBufferRecognitionRequest,
        onResult: @escaping @MainActor (String?, Bool) -> Void
    ) -> SFSpeechRecognitionTask {
        recognizer.recognitionTask(with: request) { result, error in
            let text = result?.bestTranscription.formattedString
            let finished = error != nil || (result?.isFinal ?? false)
            Task { @MainActor in onResult(text, finished) }
        }
    }
}
