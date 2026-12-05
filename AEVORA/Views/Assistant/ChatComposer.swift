import SwiftUI

/// Floating bar at the bottom: a glass text field with the dictation button
/// inside it, and a round send button next to it.
struct ChatComposer: View {
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    let isDictating: Bool
    let canSend: Bool
    let onSend: () -> Void
    let onToggleDictation: () -> Void

    @Environment(\.themePalette) private var theme

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            HStack(alignment: .bottom, spacing: 4) {
                TextField("Ask the assistant", text: $text, axis: .vertical)
                    .font(.rounded(.body))
                    .focused(isFocused)
                    .lineLimit(1...5)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, 18)
                    .padding(.vertical, 13)

                dictationButton
                    .padding(5)
            }
            .appGlass(in: RoundedRectangle(cornerRadius: 26, style: .continuous))

            sendButton
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private var dictationButton: some View {
        Button(action: onToggleDictation) {
            Image(systemName: isDictating ? "waveform" : "mic.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(isDictating ? Color.white : Color.secondary)
                .symbolEffect(.variableColor.iterative, isActive: isDictating)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: 36, height: 36)
                .background {
                    if isDictating {
                        Circle().fill(theme.accentGradient)
                    }
                }
        }
        .buttonStyle(.plain)
        .animation(.snappy, value: isDictating)
        .accessibilityLabel(isDictating ? Text("Stop dictation") : Text("Dictate"))
    }

    private var sendButton: some View {
        Button(action: onSend) {
            Image(systemName: "arrow.up")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(canSend ? Color.white : Color.secondary)
                .frame(width: 46, height: 46)
                .appGlass(in: Circle(), tint: canSend ? theme.brandSolid : nil, interactive: canSend)
        }
        .buttonStyle(.plain)
        .disabled(!canSend)
        .animation(.snappy, value: canSend)
        .accessibilityLabel("Send")
    }
}

private struct ChatComposerPreview: View {
    @FocusState private var isFocused: Bool

    var body: some View {
        ZStack(alignment: .bottom) {
            AppBackground()
            VStack {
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
}

#Preview {
    ChatComposerPreview()
}
