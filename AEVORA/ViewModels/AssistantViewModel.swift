import Foundation
import Observation

/// State and logic of the Assistant tab: the current conversation, the
/// session history, the text being written and voice dictation.
@MainActor
@Observable
final class AssistantViewModel {
    /// Something that went wrong and should be shown to the user.
    enum Failure {
        case assistantUnavailable
        case dictationNotAuthorized
        case dictationUnavailable
    }

    var sessions: [ChatSession]
    private(set) var currentSessionID: UUID

    /// Text in the input field.
    var draft = ""
    var isHistoryOpen = false
    private(set) var isDictating = false
    private(set) var failure: Failure?

    private var pendingSessionIDs: Set<UUID> = []
    private var dictationBaseText = ""
    private var dictationTask: Task<Void, Never>?

    private let service: AssistantService
    private let dictation: DictationService

    init(service: AssistantService? = nil, dictation: DictationService? = nil) {
        let first = ChatSession()
        self.sessions = [first]
        self.currentSessionID = first.id
        self.service = service ?? Self.makeDefaultService()
        self.dictation = dictation ?? SpeechDictationService()
    }

    /// The assistant on the PC when its connection file is present,
    /// the sample reply otherwise.
    private static func makeDefaultService() -> AssistantService {
        guard let connection = AssistantConnection.load() else { return MockAssistantService() }
        return OllamaAssistantService(connection: connection)
    }

    // MARK: - Reading state

    var currentMessages: [ChatMessage] {
        sessions.first { $0.id == currentSessionID }?.messages ?? []
    }

    var currentTitle: String? {
        sessions.first { $0.id == currentSessionID }?.title
    }

    /// Previous sessions, most recent first. Sessions without messages are not listed.
    var history: [ChatSession] {
        sessions
            .filter { !$0.messages.isEmpty }
            .sorted { $0.updatedAt > $1.updatedAt }
    }

    /// True while the assistant is preparing a reply in the current session.
    var isReplying: Bool {
        pendingSessionIDs.contains(currentSessionID)
    }

    var canSend: Bool {
        !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isReplying
    }

    // MARK: - Sessions

    func startNewSession() {
        stopDictation()
        draft = ""
        isHistoryOpen = false
        guard !currentMessages.isEmpty else { return }

        let session = ChatSession()
        sessions.insert(session, at: 0)
        currentSessionID = session.id
    }

    func select(_ id: UUID) {
        isHistoryOpen = false
        guard id != currentSessionID else { return }

        stopDictation()
        draft = ""
        // Do not keep an unused empty session around.
        if currentMessages.isEmpty {
            sessions.removeAll { $0.id == currentSessionID }
        }
        currentSessionID = id
    }

    // MARK: - Sending

    /// Asks `question` right away, as if the user had typed it and tapped send.
    /// Used by the ready-made questions on the empty screen.
    func ask(_ question: String) {
        draft = question
        send()
    }

    func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard canSend else { return }

        stopDictation()
        failure = nil
        draft = ""

        let sessionID = currentSessionID
        let history = currentMessages
        append(ChatMessage(role: .user, text: text), to: sessionID)
        pendingSessionIDs.insert(sessionID)

        Task {
            do {
                let reply = try await service.reply(to: text, history: history)
                append(ChatMessage(role: .assistant, text: reply), to: sessionID)
            } catch {
                if sessionID == currentSessionID { failure = .assistantUnavailable }
            }
            pendingSessionIDs.remove(sessionID)
        }
    }

    private func append(_ message: ChatMessage, to sessionID: UUID) {
        guard let index = sessions.firstIndex(where: { $0.id == sessionID }) else { return }
        sessions[index].messages.append(message)
        sessions[index].updatedAt = message.date
    }

    // MARK: - Dictation

    func toggleDictation() {
        isDictating ? stopDictation() : startDictation()
    }

    func stopDictation() {
        dictationTask?.cancel()
        dictationTask = nil
        dictation.stop()
        isDictating = false
    }

    func dismissFailure() {
        failure = nil
    }

    private func startDictation() {
        failure = nil
        dictationBaseText = draft
        isDictating = true

        let onTranscript: @MainActor (String) -> Void = { [weak self] transcript in
            self?.applyTranscript(transcript)
        }
        let onEnd: @MainActor () -> Void = { [weak self] in
            self?.isDictating = false
        }

        dictationTask = Task {
            do {
                try await dictation.start(onTranscript: onTranscript, onEnd: onEnd)
            } catch is CancellationError {
                // Stopped by the user before listening began.
            } catch DictationError.notAuthorized {
                failure = .dictationNotAuthorized
                isDictating = false
            } catch {
                failure = .dictationUnavailable
                isDictating = false
            }
        }
    }

    /// Shows what was dictated after the text that was already in the field.
    private func applyTranscript(_ transcript: String) {
        guard isDictating else { return }
        draft = dictationBaseText.isEmpty ? transcript : dictationBaseText + " " + transcript
    }
}
