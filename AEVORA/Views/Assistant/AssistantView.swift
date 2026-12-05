import SwiftUI

struct AssistantView: View {
    @State private var viewModel = AssistantViewModel()
    @FocusState private var isInputFocused: Bool

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                AppBackground()

                chat

                if viewModel.isHistoryOpen {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                        .onTapGesture { viewModel.isHistoryOpen = false }
                        .transition(.opacity)

                    SessionHistoryDrawer(
                        sessions: viewModel.history,
                        currentSessionID: viewModel.currentSessionID,
                        onNewSession: viewModel.startNewSession,
                        onSelect: viewModel.select
                    )
                    .frame(width: min(proxy.size.width * 0.82, 340))
                    .gesture(
                        DragGesture().onEnded { value in
                            if value.translation.width < -40 { viewModel.isHistoryOpen = false }
                        }
                    )
                    .transition(.move(edge: .leading))
                }
            }
            .animation(.easeInOut(duration: 0.25), value: viewModel.isHistoryOpen)
            .animation(.easeInOut(duration: 0.25), value: viewModel.currentSessionID)
        }
        .toolbar(viewModel.isHistoryOpen ? .hidden : .automatic, for: .tabBar)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: messageProgress) { old, new in
            // Only for a new message in the same session, not when switching sessions.
            old.sessionID == new.sessionID && new.count > old.count
        }
        .sensoryFeedback(.selection, trigger: viewModel.isDictating)
        .onDisappear { viewModel.stopDictation() }
    }

    /// Which session is shown and how many messages it has, to tell a new message from a session switch.
    private struct MessageProgress: Equatable {
        let sessionID: UUID
        let count: Int
    }

    private var messageProgress: MessageProgress {
        MessageProgress(sessionID: viewModel.currentSessionID, count: viewModel.currentMessages.count)
    }

    private var chat: some View {
        ChatMessagesView(
            messages: viewModel.currentMessages,
            isReplying: viewModel.isReplying,
            onSuggestion: viewModel.ask
        )
        .safeAreaInset(edge: .top, spacing: 0) {
            ChatHeader(
                title: viewModel.currentTitle,
                canStartNewSession: !viewModel.currentMessages.isEmpty,
                onShowHistory: {
                    viewModel.stopDictation()
                    isInputFocused = false
                    viewModel.isHistoryOpen = true
                },
                onNewSession: viewModel.startNewSession
            )
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 4) {
                if let failure = viewModel.failure {
                    failureBanner(failure)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                ChatComposer(
                    text: $viewModel.draft,
                    isFocused: $isInputFocused,
                    isDictating: viewModel.isDictating,
                    canSend: viewModel.canSend,
                    onSend: viewModel.send,
                    onToggleDictation: viewModel.toggleDictation
                )
            }
            .animation(.snappy, value: viewModel.failure)
            .chatBarBackground(edge: .bottom)
        }
    }

    private func failureBanner(_ failure: AssistantViewModel.Failure) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(message(for: failure))
                .font(.rounded(.footnote, weight: .medium))
            Spacer(minLength: 0)
            Button(action: viewModel.dismissFailure) {
                Image(systemName: "xmark")
                    .fontWeight(.semibold)
            }
            .accessibilityLabel("Dismiss")
        }
        // Red in every theme, so it always reads as an error.
        .foregroundStyle(.red)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .appGlass(in: Capsule())
        .padding(.horizontal, 12)
    }

    private func message(for failure: AssistantViewModel.Failure) -> LocalizedStringKey {
        switch failure {
        case .assistantUnavailable:
            "The assistant is not available right now. Please try again later."
        case .dictationNotAuthorized:
            "Allow microphone and speech recognition access in Settings to dictate."
        case .dictationUnavailable:
            "Dictation is not available right now."
        }
    }
}

#Preview {
    AssistantView()
}

#Preview("Dark, Laurel Forest") {
    AssistantView()
        .environment(\.themePalette, .laurelForest)
        .tint(ThemePalette.laurelForest.brand)
        .preferredColorScheme(.dark)
}
