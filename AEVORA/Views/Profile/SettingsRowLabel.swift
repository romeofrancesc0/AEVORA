import SwiftUI

/// Content of a Profile row: an icon, a title and, when there is one, the current value.
/// Used both by rows without a screen behind them and by navigation links.
struct SettingsRowLabel: View {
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
        }
    }
}

#Preview {
    List {
        SettingsRowLabel(title: "Language", systemImage: "globe", value: Text(verbatim: "English"))
        SettingsRowLabel(title: "Privacy Policy", systemImage: "hand.raised")
    }
}

#Preview("Largest text") {
    List {
        SettingsRowLabel(title: "Language", systemImage: "globe", value: Text(verbatim: "English"))
    }
    .dynamicTypeSize(.accessibility3)
}
