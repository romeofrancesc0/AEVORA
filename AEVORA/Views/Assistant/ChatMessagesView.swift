import SwiftUI

/// The scrolling conversation, or a short welcome while it is still empty.
struct ChatMessagesView: View {
    let messages: [ChatMessage]
    let isReplying: Bool

    private let bottomID = "bottom"

    var body: some View {
        if messages.isEmpty {
            emptyState
        } else {
            conversation
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "sparkles")
                .font(.system(size: 36))
                .foregroundStyle(.tint)
            Text("Ask me anything")
                .font(.title2.weight(.semibold))
            Text("Places to visit, things to do and local tips.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var conversation: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(messages) { message in
                        MessageBubble(message: message)
                    }
                    if isReplying {
                        HStack {
                            ProgressView()
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(
                                    Color(.secondarySystemBackground),
                                    in: RoundedRectangle(cornerRadius: 20, style: .continuous)
                                )
                            Spacer()
                        }
                    }
                    Color.clear.frame(height: 1).id(bottomID)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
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
    ChatMessagesView(messages: [], isReplying: false)
}

#Preview("Conversation") {
    ChatMessagesView(
        messages: [
            ChatMessage(role: .user, text: "What can I visit near Plaza de España?"),
            ChatMessage(role: .assistant, text: "Parque San Telmo and Vegueta are both a short walk away."),
            ChatMessage(role: .user, text: "And somewhere to eat?")
        ],
        isReplying: true
    )
}
