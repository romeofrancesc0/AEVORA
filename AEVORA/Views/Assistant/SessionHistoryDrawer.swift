import SwiftUI

/// The panel that slides in from the left: "New session" and the previous sessions.
struct SessionHistoryDrawer: View {
    let sessions: [ChatSession]
    let currentSessionID: UUID
    let onNewSession: () -> Void
    let onSelect: (UUID) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button(action: onNewSession) {
                Label("New session", systemImage: "square.and.pencil")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(
                        Color(.secondarySystemBackground),
                        in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                    )
            }
            .buttonStyle(.plain)

            Text("History")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)

            if sessions.isEmpty {
                Text("No previous sessions")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)
            } else {
                ScrollView {
                    LazyVStack(spacing: 4) {
                        ForEach(sessions) { session in
                            row(for: session)
                        }
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            Color(.systemBackground)
                .shadow(color: .black.opacity(0.15), radius: 12)
                .ignoresSafeArea()
        )
    }

    private func row(for session: ChatSession) -> some View {
        Button {
            onSelect(session.id)
        } label: {
            Text(verbatim: session.title ?? "")
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    session.id == currentSessionID ? Color(.secondarySystemBackground) : Color.clear,
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )
        }
        .buttonStyle(.plain)
    }
}

#Preview("With history") {
    let sessions = [
        ChatSession(messages: [ChatMessage(role: .user, text: "Best beaches in Las Palmas?")]),
        ChatSession(messages: [ChatMessage(role: .user, text: "How do I get to Teror by bus?")])
    ]
    return SessionHistoryDrawer(
        sessions: sessions,
        currentSessionID: sessions[0].id,
        onNewSession: {},
        onSelect: { _ in }
    )
    .frame(width: 320)
}

#Preview("Empty") {
    SessionHistoryDrawer(sessions: [], currentSessionID: UUID(), onNewSession: {}, onSelect: { _ in })
        .frame(width: 320)
}
