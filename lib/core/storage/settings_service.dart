import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  SettingsService(this._preferences);
  final SharedPreferences _preferences;

  static const themeKey = 'theme_mode';
  static const sourceKey = 'catalog_source';
  static const baseUrlKey = 'mock_api_base_url';

  String? getThemeMode() => _preferences.getString(themeKey);
  Future<bool> setThemeMode(String value) => _preferences.setString(themeKey, value);

  String? getCatalogSource() => _preferences.getString(sourceKey);
  Future<bool> setCatalogSource(String value) => _preferences.setString(sourceKey, value);

  String? getBaseUrl() => _preferences.getString(baseUrlKey);
  Future<bool> setBaseUrl(String value) => _preferences.setString(baseUrlKey, value);
}
