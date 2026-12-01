import SwiftUI

/// Toolbar menu to filter by place category. `nil` means all categories.
struct CategoryFilterMenu: View {
    @Binding var selection: PlaceCategory?

    var body: some View {
        Menu {
            Picker("Category", selection: $selection) {
                Text("All categories").tag(PlaceCategory?.none)
                ForEach(PlaceCategory.allCases) { category in
                    Label {
                        Text(category.title)
                    } icon: {
                        Image(systemName: category.systemImage)
                    }
                    .tag(PlaceCategory?.some(category))
                }
            }
        } label: {
            Label(
                "Filter by category",
                systemImage: selection == nil
                    ? "line.3.horizontal.decrease.circle"
                    : "line.3.horizontal.decrease.circle.fill"
            )
        }
    }
}

#Preview {
    @Previewable @State var selection: PlaceCategory?
    NavigationStack {
        Text("Filter")
            .toolbar { CategoryFilterMenu(selection: $selection) }
    }
}
