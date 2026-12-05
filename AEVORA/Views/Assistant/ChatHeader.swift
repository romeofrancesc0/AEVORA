import SwiftUI

/// Top bar: the history button on the left, the session title in the middle
/// and the button to start a new session on the right.
struct ChatHeader: View {
    /// Title of the current session; `nil` while it is empty.
    let title: String?
    /// False while the current session is still empty: there is nothing to leave yet.
    let canStartNewSession: Bool
    let onShowHistory: () -> Void
    let onNewSession: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            roundButton(systemImage: "line.3.horizontal", label: "Session history", action: onShowHistory)

            Group {
                if let title, !title.isEmpty {
                    Text(verbatim: title)
                } else {
                    Text("Assistant")
                }
            }
            .font(.rounded(.headline, weight: .semibold))
            .lineLimit(1)
            .frame(maxWidth: .infinity)

            roundButton(systemImage: "square.and.pencil", label: "New session", action: onNewSession)
                .disabled(!canStartNewSession)
                .opacity(canStartNewSession ? 1 : 0.4)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .chatBarBackground(edge: .top)
    }

    private func roundButton(
        systemImage: String,
        label: LocalizedStringKey,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: 44, height: 44)
                .appGlass(in: Circle(), interactive: true)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

#Preview {
    ZStack(alignment: .top) {
        AppBackground()
        VStack(spacing: 0) {
            ChatHeader(title: nil, canStartNewSession: false, onShowHistory: {}, onNewSession: {})
            ChatHeader(
                title: "What can I visit near Plaza de España?",
                canStartNewSession: true,
                onShowHistory: {},
                onNewSession: {}
            )
        }
    }
}
