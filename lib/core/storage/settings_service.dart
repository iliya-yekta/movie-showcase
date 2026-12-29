import 'package:shared_preferences/shared_preferences.dart';

/// Layer: Core (Storage wrapper)
/// Purpose: Wraps [SharedPreferences] string keys in one small class so scattered
/// parts of the app don't hardcode key names.
///
/// Only non-sensitive preferences live here (theme and mockapi.io base URL).
/// Passwords, account details, and the title catalog are never stored locally.
class SettingsService {
  SettingsService(this._preferences);

  final SharedPreferences _preferences;

  static const themeKey = 'theme_mode';
  static const baseUrlKey = 'mock_api_base_url';

  String? getThemeMode() => _preferences.getString(themeKey);

  Future<bool> setThemeMode(String value) =>
      _preferences.setString(themeKey, value);

  /// Base URL of the user's mockapi.io project.
  String? getBaseUrl() => _preferences.getString(baseUrlKey);

  Future<bool> setBaseUrl(String value) =>
      _preferences.setString(baseUrlKey, value);
}
