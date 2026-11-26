/// Reads and saves the user's app settings.
protocol SettingsStoring {
    func appearanceMode() -> AppearanceMode
    func setAppearanceMode(_ mode: AppearanceMode)
    func theme() -> AppTheme
    func setTheme(_ theme: AppTheme)
}
