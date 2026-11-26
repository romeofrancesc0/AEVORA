/// Settings kept only in memory, used by previews and tests.
final class PreviewSettingsStore: SettingsStoring {
    private var savedMode: AppearanceMode
    private var savedTheme: AppTheme

    init(mode: AppearanceMode = .system, theme: AppTheme = UserDefaultsSettingsStore.defaultTheme) {
        savedMode = mode
        savedTheme = theme
    }

    func appearanceMode() -> AppearanceMode {
        savedMode
    }

    func setAppearanceMode(_ mode: AppearanceMode) {
        savedMode = mode
    }

    func theme() -> AppTheme {
        savedTheme
    }

    func setTheme(_ theme: AppTheme) {
        savedTheme = theme
    }
}
