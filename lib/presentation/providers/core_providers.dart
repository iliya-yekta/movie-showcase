import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/database/app_database.dart';
import '../../core/logging/app_logger.dart';
import '../../core/storage/settings_service.dart';
import '../../data/datasources/title_local_data_source.dart';

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return SharedPreferences.getInstance();
});

final settingsServiceProvider = Provider<SettingsService?>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider).value;
  return preferences == null ? null : SettingsService(preferences);
});

final appLoggerProvider = Provider<AppLogger>((ref) => AppLogger(debugMode: true));

final databaseProvider = Provider<Future<dynamic>>((ref) => AppDatabase.instance);

final titleLocalDataSourceProvider = Provider<TitleLocalDataSource>((ref) => TitleLocalDataSource());

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.dark;

  Future<void> load() async {
    final service = ref.read(settingsServiceProvider);
    if (service == null) return;
    final value = service.getThemeMode();
    state = switch (value) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await ref.read(settingsServiceProvider)?.setThemeMode(
      switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      },
    );
  }
}
