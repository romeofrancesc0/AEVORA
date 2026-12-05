import PhotosUI
import SwiftUI

/// Sheet to create a collection or to change its name, icon and cover.
struct CollectionEditorSheet: View {
    enum Mode: Identifiable {
        case create
        case edit(PlaceCollection)

        var id: String {
            switch self {
            case .create: "create"
            case .edit(let collection): collection.id.uuidString
            }
        }
    }

    let mode: Mode
    /// The cover the collection has now (when editing).
    let existingCover: UIImage?
    let onSave: (_ name: String, _ symbol: String, _ cover: CollectionViewModel.CoverChange) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.themePalette) private var theme
    @State private var name: String
    @State private var symbol: String
    @State private var pickerItem: PhotosPickerItem?
    @State private var pickedData: Data?
    @State private var pickedImage: UIImage?
    @State private var removesCover = false
    @State private var photoLoadFailed = false

    init(
        mode: Mode,
        existingCover: UIImage? = nil,
        onSave: @escaping (_ name: String, _ symbol: String, _ cover: CollectionViewModel.CoverChange) -> Void
    ) {
        self.mode = mode
        self.existingCover = existingCover
        self.onSave = onSave
        switch mode {
        case .create:
            _name = State(initialValue: "")
            _symbol = State(initialValue: PlaceCollection.symbols[0])
        case .edit(let collection):
            _name = State(initialValue: collection.name)
            _symbol = State(initialValue: collection.symbol)
        }
    }

    private var title: LocalizedStringKey {
        switch mode {
        case .create: "New collection"
        case .edit: "Edit collection"
        }
    }

    /// The cover shown in the preview: the new photo, or the current one unless it is being removed.
    private var shownCover: UIImage? {
        pickedImage ?? (removesCover ? nil : existingCover)
    }

    private var coverChange: CollectionViewModel.CoverChange {
        if let pickedData { return .replace(pickedData) }
        return removesCover ? .remove : .keep
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Collection name", text: $name)
                        .submitLabel(.done)
                }

                coverSection

                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                        ForEach(PlaceCollection.symbols, id: \.self) { candidate in
                            iconButton(candidate)
                        }
                    }
                    .padding(.vertical, 8)
                    .sensoryFeedback(.selection, trigger: symbol)
                }
            }
            .appScreenBackground()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(name, symbol, coverChange)
                        dismiss()
                    }
                    .disabled(!CollectionViewModel.isValid(name: name))
                }
            }
            .onChange(of: pickerItem) { _, item in
                loadPhoto(from: item)
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var coverSection: some View {
        Section("Cover") {
            // Shows how the collection will look, with the chosen icon when there is no photo.
            CollectionCover(image: shownCover, symbol: symbol)
                .frame(height: 150)
                .clipShape(.rect(cornerRadius: 16, style: .continuous))
                .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))

            PhotosPicker(selection: $pickerItem, matching: .images) {
                Label(shownCover == nil ? "Choose a photo" : "Change photo", systemImage: "photo")
            }

            if shownCover != nil {
                Button("Remove cover", role: .destructive) {
                    pickerItem = nil
                    pickedData = nil
                    pickedImage = nil
                    removesCover = true
                }
            }

            if photoLoadFailed {
                Text("That photo could not be loaded. Try another one.")
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
    }

    private func loadPhoto(from item: PhotosPickerItem?) {
        guard let item else { return }
        photoLoadFailed = false
        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                pickedData = data
                pickedImage = image
                removesCover = false
            } else {
                photoLoadFailed = true
            }
        }
    }

    private func iconButton(_ candidate: String) -> some View {
        let isSelected = candidate == symbol
        return Button {
            symbol = candidate
        } label: {
            Image(systemName: candidate)
                .font(.title2)
                .frame(width: 52, height: 52)
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .background {
                    if isSelected {
                        Circle().fill(theme.brandGradient)
                    } else {
                        Circle().fill(Color.secondary.opacity(0.15))
                    }
                }
                .scaleEffect(isSelected ? 1.08 : 1)
                .animation(.snappy, value: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview("Create") {
    CollectionEditorSheet(mode: .create) { _, _, _ in }
}

#Preview("Edit") {
    CollectionEditorSheet(mode: .edit(PlaceCollection.previewSamples[0])) { _, _, _ in }
}
