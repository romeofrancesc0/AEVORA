import SwiftUI

extension View {
    /// Shows the theme's soft gradient behind the whole screen, also behind
    /// lists and forms (their own gray background is hidden).
    func appScreenBackground() -> some View {
        scrollContentBackground(.hidden)
            .background { AppBackground() }
    }
}

#Preview {
    NavigationStack {
        List {
            Text(verbatim: "Row")
        }
        .appScreenBackground()
        .navigationTitle(Text(verbatim: "Screen"))
    }
}
