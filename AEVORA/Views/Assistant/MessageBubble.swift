import SwiftUI

struct MessageBubble: View {
    let message: ChatMessage

    private var isUser: Bool { message.role == .user }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 48) }

            Text(verbatim: message.text)
                .foregroundStyle(isUser ? Color.white : Color.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    isUser ? Color.accentColor : Color(.secondarySystemBackground),
                    in: RoundedRectangle(cornerRadius: 20, style: .continuous)
                )
                .textSelection(.enabled)

            if !isUser { Spacer(minLength: 48) }
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        MessageBubble(message: ChatMessage(role: .user, text: "What can I visit near Plaza de España?"))
        MessageBubble(message: ChatMessage(role: .assistant, text: "Parque San Telmo and Vegueta are both a short walk away."))
    }
    .padding()
}
