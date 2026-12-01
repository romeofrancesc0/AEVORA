import SwiftUI

/// Top bar: the round history button on the left and the session title in the middle.
struct ChatHeader: View {
    /// Title of the current session; `nil` while it is empty.
    let title: String?
    let onShowHistory: () -> Void

    var body: some View {
        ZStack {
            Group {
                if let title, !title.isEmpty {
                    Text(verbatim: title)
                } else {
                    Text("Assistant")
                }
            }
            .font(.headline)
            .lineLimit(1)
            .padding(.horizontal, 56)

            HStack {
                Button(action: onShowHistory) {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 44, height: 44)
                        .background(Color(.secondarySystemBackground), in: Circle())
                }
                .accessibilityLabel("Session history")
                Spacer()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.bar)
    }
}

#Preview {
    VStack(spacing: 0) {
        ChatHeader(title: nil, onShowHistory: {})
        ChatHeader(title: "What can I visit near Plaza de España?", onShowHistory: {})
        Spacer()
    }
}
