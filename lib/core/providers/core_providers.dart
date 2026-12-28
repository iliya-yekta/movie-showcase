/// Layer: Core (Infrastructure Providers)
/// Purpose: Dependency-injection providers for app-wide technical services
/// (logger, database, SharedPreferences). Feature-specific providers live inside
/// their own feature folders — for example, `themeModeProvider` lives in Settings.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' show Database;

import 'package:movie_showcase/core/database/app_database.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/core/storage/settings_service.dart';

/// Provides the shared `logger` instance so tests or release builds can override it.
final appLoggerProvider = Provider<AppLogger>(
  (ref) => AppLogger(debugMode: true),
);

/// Future of the local SQLite [Database] connection, opened once by [AppDatabase].
final databaseProvider = Provider<Future<Database>>(
  (ref) => AppDatabase.instance,
);

/// Loads [SharedPreferences] asynchronously because plugin initialization is async.
final sharedPreferencesProvider = FutureProvider<SharedPreferences>(
  (ref) => SharedPreferences.getInstance(),
);

/// Returns a [SettingsService] once preferences are ready, or `null` while loading.
/// Callers (such as `ThemeModeNotifier`) treat `null` as "not ready yet".
final settingsServiceProvider = Provider<SettingsService?>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider).value;
  return preferences == null ? null : SettingsService(preferences);
});
