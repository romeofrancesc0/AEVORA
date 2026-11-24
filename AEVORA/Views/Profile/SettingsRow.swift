import SwiftUI

/// One row of the Profile lists: an icon, a title and, when there is one, the current value.
struct SettingsRow: View {
    let title: LocalizedStringKey
    let systemImage: String
    var value: Text?

    var body: some View {
        Button {
            // The screens behind these rows are not built yet.
        } label: {
            HStack {
                Label {
                    Text(title)
                } icon: {
                    Image(systemName: systemImage)
                        .foregroundStyle(Color.accentColor)
                }

                Spacer()

                if let value {
                    value
                        .foregroundStyle(.secondary)
                }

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
