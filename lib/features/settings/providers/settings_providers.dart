class SettingsState {
  final bool isDarkMode;
  final bool isAnalyticsEnabled;
  final String activeLanguage;

  const SettingsState({
    this.isDarkMode = true,
    this.isAnalyticsEnabled = false,
    this.activeLanguage = 'en',
  });
}
