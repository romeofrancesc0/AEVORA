/// Settings kept only in memory, used by previews and tests.
final class PreviewSettingsStore: SettingsStoring {
    private var savedMode: AppearanceMode
    private var savedTheme: AppTheme
    private var savedLanguage: AppLanguage?

    init(
        mode: AppearanceMode = .system,
        theme: AppTheme = UserDefaultsSettingsStore.defaultTheme,
        language: AppLanguage? = nil
    ) {
        savedMode = mode
        savedTheme = theme
        savedLanguage = language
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

    func language() -> AppLanguage? {
        savedLanguage
    }

    func setLanguage(_ language: AppLanguage) {
        savedLanguage = language
    }
}
