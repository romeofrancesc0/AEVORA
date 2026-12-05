import SwiftUI

/// Content of a Profile row: an icon on the theme gradient, a title and,
/// when there is one, the current value.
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
                    GradientIcon(systemName: systemImage, size: 30)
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
        SettingsRowLabel(title: "Privacy Policy", systemImage: "hand.raised.fill")
    }
    .appScreenBackground()
}

#Preview("Largest text") {
    List {
        SettingsRowLabel(title: "Language", systemImage: "globe", value: Text(verbatim: "English"))
    }
    .dynamicTypeSize(.accessibility3)
}
