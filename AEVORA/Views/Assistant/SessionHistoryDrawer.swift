import SwiftUI

/// The panel that slides in from the left: "New session" and the previous sessions.
struct SessionHistoryDrawer: View {
    let sessions: [ChatSession]
    let currentSessionID: UUID
    let onNewSession: () -> Void
    let onSelect: (UUID) -> Void

    @Environment(\.themePalette) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Button(action: onNewSession) {
                Label("New session", systemImage: "square.and.pencil")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.appProminent)

            Text("History")
                .font(.rounded(.footnote, weight: .bold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 6)

            if sessions.isEmpty {
                Text("No previous sessions")
                    .font(.rounded(.subheadline))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 6)
            } else {
                ScrollView {
                    LazyVStack(spacing: 6) {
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
        .background {
            UnevenRoundedRectangle(bottomTrailingRadius: 32, topTrailingRadius: 32, style: .continuous)
                .fill(.regularMaterial)
                .shadow(color: .black.opacity(0.2), radius: 20)
                .ignoresSafeArea()
        }
    }

    private func row(for session: ChatSession) -> some View {
        let isCurrent = session.id == currentSessionID
        return Button {
            onSelect(session.id)
        } label: {
            VStack(alignment: .leading, spacing: 3) {
                Text(verbatim: session.title ?? "")
                    .font(.rounded(.body, weight: isCurrent ? .semibold : .regular))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Text(session.updatedAt, format: .relative(presentation: .named))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(
                isCurrent ? theme.brand.opacity(0.15) : Color.clear,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
    }
}

#Preview("With history") {
    let sessions = [
        ChatSession(messages: [ChatMessage(role: .user, text: "Best beaches in Las Palmas?")]),
        ChatSession(messages: [ChatMessage(role: .user, text: "How do I get to Teror by bus?")], updatedAt: .now.addingTimeInterval(-7200)),
    ]
    return ZStack(alignment: .leading) {
        AppBackground()
        SessionHistoryDrawer(
            sessions: sessions,
            currentSessionID: sessions[0].id,
            onNewSession: {},
            onSelect: { _ in }
        )
        .frame(width: 320)
    }
}

#Preview("Empty") {
    ZStack(alignment: .leading) {
        AppBackground()
        SessionHistoryDrawer(sessions: [], currentSessionID: UUID(), onNewSession: {}, onSelect: { _ in })
            .frame(width: 320)
    }
}
