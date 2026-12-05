import SwiftUI

/// The scrolling conversation or, while it is still empty, a welcome with
/// ready-made questions.
struct ChatMessagesView: View {
    let messages: [ChatMessage]
    let isReplying: Bool
    let onSuggestion: (String) -> Void

    private let bottomID = "bottom"

    var body: some View {
        if messages.isEmpty {
            emptyState
        } else {
            conversation
        }
    }

    private var emptyState: some View {
        // Scrollable, so the welcome still fits on small screens and with large text.
        ScrollView {
            VStack(spacing: 14) {
                AssistantOrb()
                    .padding(.bottom, 10)

                Text("Ask me anything")
                    .font(.rounded(.title, weight: .bold))

                Text("Places to visit, things to do and local tips.")
                    .font(.rounded(.subheadline))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                SuggestionChips(onSelect: onSuggestion)
                    .padding(.top, 14)
            }
            .padding(32)
            .frame(maxWidth: .infinity)
            .containerRelativeFrame(.vertical)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .transition(.opacity)
    }

    private var conversation: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(messages) { message in
                        MessageBubble(message: message)
                    }
                    if isReplying {
                        TypingIndicator()
                    }
                    Color.clear.frame(height: 1).id(bottomID)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .animation(.spring(duration: 0.35), value: messages.count)
                .animation(.spring(duration: 0.35), value: isReplying)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: messages.count) { scrollToBottom(proxy) }
            .onChange(of: isReplying) { scrollToBottom(proxy) }
            .onAppear { proxy.scrollTo(bottomID, anchor: .bottom) }
        }
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        withAnimation { proxy.scrollTo(bottomID, anchor: .bottom) }
    }
}

#Preview("Empty") {
    ZStack {
        AppBackground()
        ChatMessagesView(messages: [], isReplying: false, onSuggestion: { _ in })
    }
}

#Preview("Conversation") {
    ZStack {
        AppBackground()
        ChatMessagesView(
            messages: [
                ChatMessage(role: .user, text: "What can I visit near Plaza de España?"),
                ChatMessage(role: .assistant, text: "Parque San Telmo and Vegueta are both a short walk away."),
                ChatMessage(role: .user, text: "And somewhere to eat?"),
            ],
            isReplying: true,
            onSuggestion: { _ in }
        )
    }
}
