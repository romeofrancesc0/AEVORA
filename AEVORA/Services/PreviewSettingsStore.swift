/// Settings kept only in memory, used by previews and tests.
final class PreviewSettingsStore: SettingsStoring {
    private var savedAppearance: AppAppearance

    init(appearance: AppAppearance = .system) {
        savedAppearance = appearance
    }

    func appearance() -> AppAppearance {
        savedAppearance
    }

    func setAppearance(_ appearance: AppAppearance) {
        savedAppearance = appearance
    }
}
