import SwiftUI

/// A row in a list of options. The selected one shows a checkmark.
struct CheckmarkRow: View {
    let title: Text
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                title
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
        // Buttons in a list take the accent color; the option name should look like plain text.
        .tint(.primary)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    List {
        CheckmarkRow(title: Text("Light"), isSelected: true) {}
        CheckmarkRow(title: Text("Dark"), isSelected: false) {}
    }
}
