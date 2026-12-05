/// Reads and saves the user's app settings.
protocol SettingsStoring {
    func appearanceMode() -> AppearanceMode
    func setAppearanceMode(_ mode: AppearanceMode)
    func theme() -> AppTheme
    func setTheme(_ theme: AppTheme)
    /// The chosen language, or `nil` while the user has not picked one and the app follows the device.
    func language() -> AppLanguage?
    func setLanguage(_ language: AppLanguage)
}
