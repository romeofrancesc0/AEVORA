import SwiftUI

/// One message. The user's bubbles are filled with the theme gradient, the
/// assistant's sit on glass. The corner next to the speaker is tighter.
struct MessageBubble: View {
    let message: ChatMessage

    @Environment(\.themePalette) private var theme

    private var isUser: Bool { message.role == .user }

    /// The shape of a bubble: rounded, with a tighter bottom corner on the speaker's side.
    static func shape(isUser: Bool) -> UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            topLeadingRadius: 22,
            bottomLeadingRadius: isUser ? 22 : 6,
            bottomTrailingRadius: isUser ? 6 : 22,
            topTrailingRadius: 22,
            style: .continuous
        )
    }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 48) }
            bubble
            if !isUser { Spacer(minLength: 48) }
        }
        .transition(
            .scale(scale: 0.85, anchor: isUser ? .bottomTrailing : .bottomLeading)
                .combined(with: .opacity)
        )
    }

    @ViewBuilder
    private var bubble: some View {
        // The assistant writes Markdown. The user's own text is shown as typed.
        let content = Text(isUser ? AttributedString(message.text) : ChatMarkdown.attributed(message.text))
            .font(.rounded(.body))
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .textSelection(.enabled)

        if isUser {
            content
                .foregroundStyle(.white)
                .background(theme.brandGradient, in: Self.shape(isUser: true))
                .shadow(color: theme.brandSolid.opacity(0.3), radius: 8, y: 3)
        } else {
            content
                .foregroundStyle(.primary)
                .appGlass(in: Self.shape(isUser: false))
        }
    }
}

#Preview {
    ZStack {
        AppBackground()
        VStack(spacing: 12) {
            MessageBubble(message: ChatMessage(role: .user, text: "What can I visit near Plaza de España?"))
            MessageBubble(message: ChatMessage(role: .assistant, text: "Two places a short walk away:\n\n* **Parque San Telmo**, a quiet park\n* **Vegueta**, the old town"))
        }
        .padding()
    }
}
