import SwiftUI

/// Information about the app: what it is, its version and who made it.
struct AboutView: View {
    @State private var viewModel = AboutViewModel()

    private let iconSize: CGFloat = 72

    var body: some View {
        List {
            Section {
                VStack(spacing: 8) {
                    Image(systemName: "map.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.tint)
                        .frame(width: iconSize, height: iconSize)
                        .accessibilityHidden(true)

                    Text(verbatim: "AEVORA")
                        .font(.largeTitle.bold())

                    Text("A tourist guide for Las Palmas de Gran Canaria.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .listRowBackground(Color.clear)

            Section {
                LabeledContent("Version", value: viewModel.version)
            }

            Section {
                ForEach(viewModel.teamMembers, id: \.self) { member in
                    Text(verbatim: member)
                }
            } header: {
                Text("Team")
            } footer: {
                Text("Made as a university project.")
            }
        }
        .navigationTitle("About AEVORA")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("Light") {
    NavigationStack {
        AboutView()
    }
}

#Preview("Dark") {
    NavigationStack {
        AboutView()
    }
    .preferredColorScheme(.dark)
}
