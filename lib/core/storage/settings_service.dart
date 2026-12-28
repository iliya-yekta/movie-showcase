import 'package:shared_preferences/shared_preferences.dart';

/// Layer: Core (Storage wrapper)
/// Purpose: Wraps [SharedPreferences] string keys in one small class so scattered
/// parts of the app don't hardcode key names.
///
/// Values stay simple strings on disk (for example `'dark'`) so they remain easy
/// to inspect and debug. Theme strings are converted to Flutter's `ThemeMode` by
/// `ThemeModeNotifier` (which keeps Flutter imports out of this storage helper).
class SettingsService {
  SettingsService(this._preferences);

  final SharedPreferences _preferences;

  static const themeKey = 'theme_mode';
  static const sourceKey = 'catalog_source';
  static const baseUrlKey = 'mock_api_base_url';

  String? getThemeMode() => _preferences.getString(themeKey);

  Future<bool> setThemeMode(String value) =>
      _preferences.setString(themeKey, value);

  /// Catalog source key: `'local'` (bundled JSON) or `'remote'` (mockapi.io).
  String? getCatalogSource() => _preferences.getString(sourceKey);

  Future<bool> setCatalogSource(String value) =>
      _preferences.setString(sourceKey, value);

  /// Base URL of the user's mockapi.io project, used in remote mode.
  String? getBaseUrl() => _preferences.getString(baseUrlKey);

  Future<bool> setBaseUrl(String value) =>
      _preferences.setString(baseUrlKey, value);
}
