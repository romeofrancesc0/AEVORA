import SwiftUI

/// A Profile row whose screen is not built yet: it looks tappable but does nothing.
struct SettingsRow: View {
    let title: LocalizedStringKey
    let systemImage: String
    var value: Text?

    var body: some View {
        Button {
            // The screens behind these rows are not built yet.
        } label: {
            HStack {
                SettingsRowLabel(title: title, systemImage: systemImage, value: value)

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
        }
        // Buttons in a list take the accent color; the title should look like plain text.
        .tint(.primary)
    }
}

#Preview {
    List {
        SettingsRow(title: "Language", systemImage: "globe", value: Text(verbatim: "English"))
        SettingsRow(title: "Privacy Policy", systemImage: "hand.raised")
    }
}
