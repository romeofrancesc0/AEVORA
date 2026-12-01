import SwiftUI

/// The bar at the bottom: text field with a dictation button, and the send button.
struct ChatComposer: View {
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    let isDictating: Bool
    let canSend: Bool
    let onSend: () -> Void
    let onToggleDictation: () -> Void

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            HStack(alignment: .bottom, spacing: 0) {
                TextField("Ask the assistant", text: $text, axis: .vertical)
                    .focused(isFocused)
                    .lineLimit(1...5)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, 16)
                    .padding(.vertical, 12)

                Button(action: onToggleDictation) {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(isDictating ? Color.red : Color.secondary)
                        .symbolEffect(.pulse, isActive: isDictating)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(isDictating ? Text("Stop dictation") : Text("Dictate"))
            }
            .background(
                Color(.secondarySystemBackground),
                in: RoundedRectangle(cornerRadius: 22, style: .continuous)
            )

            Button(action: onSend) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(canSend ? Color.accentColor : Color.gray.opacity(0.4), in: Circle())
            }
            .disabled(!canSend)
            .accessibilityLabel("Send")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.bar)
    }
}

private struct ChatComposerPreview: View {
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack {
            Spacer()
            ChatComposer(
                text: .constant(""),
                isFocused: $isFocused,
                isDictating: false,
                canSend: false,
                onSend: {},
                onToggleDictation: {}
            )
            ChatComposer(
                text: .constant("Where can I find the best tapas?"),
                isFocused: $isFocused,
                isDictating: true,
                canSend: true,
                onSend: {},
                onToggleDictation: {}
            )
        }
    }
}

#Preview {
    ChatComposerPreview()
}
