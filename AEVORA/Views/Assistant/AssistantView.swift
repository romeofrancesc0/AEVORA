import SwiftUI

struct AssistantView: View {
    @State private var viewModel = AssistantViewModel()
    @FocusState private var isInputFocused: Bool

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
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
        }
        .toolbar(viewModel.isHistoryOpen ? .hidden : .automatic, for: .tabBar)
        .onDisappear { viewModel.stopDictation() }
    }

    private var chat: some View {
        ChatMessagesView(messages: viewModel.currentMessages, isReplying: viewModel.isReplying)
            .safeAreaInset(edge: .top, spacing: 0) {
                ChatHeader(title: viewModel.currentTitle) {
                    viewModel.stopDictation()
                    isInputFocused = false
                    viewModel.isHistoryOpen = true
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: 0) {
                    if let failure = viewModel.failure {
                        failureBanner(failure)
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
            }
    }

    private func failureBanner(_ failure: AssistantViewModel.Failure) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(message(for: failure))
                .font(.footnote)
            Spacer(minLength: 0)
            Button(action: viewModel.dismissFailure) {
                Image(systemName: "xmark")
            }
            .accessibilityLabel("Dismiss")
        }
        .foregroundStyle(.red)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.bar)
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
