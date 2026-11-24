import SwiftUI

/// One row of the Profile lists: an icon, a title and, when there is one, the current value.
struct SettingsRow: View {
    let title: LocalizedStringKey
    let systemImage: String
    var value: Text?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// With the largest text sizes there is no room for the title and the value side by side,
    /// so the value goes under the title instead of breaking words.
    private var isStacked: Bool {
        dynamicTypeSize.isAccessibilitySize
    }

    private var textLayout: AnyLayout {
        isStacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout())
    }

    var body: some View {
        Button {
            // The screens behind these rows are not built yet.
        } label: {
            HStack {
                textLayout {
                    Label {
                        Text(title)
                    } icon: {
                        Image(systemName: systemImage)
                            .foregroundStyle(Color.accentColor)
                    }

                    if !isStacked {
                        Spacer()
                    }

                    if let value {
                        value
                            .foregroundStyle(.secondary)
                    }
                }

                if isStacked {
                    Spacer(minLength: 0)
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

#Preview("Largest text") {
    List {
        SettingsRow(title: "Language", systemImage: "globe", value: Text(verbatim: "English"))
        SettingsRow(title: "Privacy Policy", systemImage: "hand.raised")
    }
    .dynamicTypeSize(.accessibility3)
}
