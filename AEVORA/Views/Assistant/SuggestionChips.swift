import SwiftUI

/// Ready-made questions on the empty screen. Tapping one asks it right away.
struct SuggestionChips: View {
    let onSelect: (String) -> Void

    @Environment(\.themePalette) private var theme
    @Environment(\.locale) private var locale

    private struct Suggestion: Identifiable {
        let systemImage: String
        let question: LocalizedStringResource
        var id: String { systemImage }
    }

    private let suggestions = [
        Suggestion(systemImage: "beach.umbrella", question: "Best beaches nearby"),
        Suggestion(systemImage: "fork.knife", question: "Where can I eat tapas?"),
        Suggestion(systemImage: "sun.max", question: "What should I see today?"),
    ]

    var body: some View {
        VStack(spacing: 10) {
            ForEach(suggestions) { suggestion in
                Button {
                    onSelect(text(of: suggestion.question))
                } label: {
                    Label {
                        Text(suggestion.question)
                    } icon: {
                        Image(systemName: suggestion.systemImage)
                            .foregroundStyle(theme.brand)
                    }
                    .font(.rounded(.subheadline, weight: .medium))
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .appGlass(in: Capsule(), interactive: true)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// The question as plain text, in the language the app is shown in.
    private func text(of question: LocalizedStringResource) -> String {
        var question = question
        question.locale = locale
        return String(localized: question)
    }
}

#Preview {
    ZStack {
        AppBackground()
        SuggestionChips { _ in }
    }
}
