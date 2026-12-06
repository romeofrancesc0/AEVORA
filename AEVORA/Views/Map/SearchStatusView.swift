import SwiftUI

/// Small message under the search bar that tells the user what the search is doing.
struct SearchStatusView: View {
    let state: MapViewModel.SearchState

    var body: some View {
        switch state {
        case .idle, .results:
            EmptyView()
        case .loading:
            banner {
                ProgressView()
                Text("Searching…")
            }
        case .noResults:
            banner {
                Image(systemName: "mappin.slash")
                Text("No places found. Try another name.")
            }
        case .failed:
            banner {
                Image(systemName: "wifi.exclamationmark")
                Text("Search is not available right now. Check your connection and try again.")
            }
        }
    }

    private func banner(@ViewBuilder content: () -> some View) -> some View {
        HStack(spacing: 8) {
            content()
        }
        .font(.rounded(.subheadline, weight: .medium))
        .foregroundStyle(.secondary)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .appGlass(in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 16)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Loading") {
    SearchStatusView(state: .loading)
}

#Preview("No results") {
    SearchStatusView(state: .noResults)
}

#Preview("Failed") {
    SearchStatusView(state: .failed)
}
