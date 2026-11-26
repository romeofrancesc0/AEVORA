/// Reads and saves the user's app settings.
protocol SettingsStoring {
    func appearance() -> AppAppearance
    func setAppearance(_ appearance: AppAppearance)
}
