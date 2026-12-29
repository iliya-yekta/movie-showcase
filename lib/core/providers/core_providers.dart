/// Layer: Core (Infrastructure Providers)
/// Purpose: Dependency-injection providers for app-wide technical services
/// (logger, database, SharedPreferences, Dio, connectivity). Feature-specific
/// providers live inside their own feature folders — for example,
/// `themeModeProvider` lives in Settings.
library;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' show Database;

import 'package:movie_showcase/core/connectivity/connectivity_service.dart';
import 'package:movie_showcase/core/database/app_database.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/core/storage/settings_service.dart';

/// Provides the shared `logger` instance so tests or release builds can override it.
final appLoggerProvider = Provider<AppLogger>(
  (ref) => AppLogger(debugMode: true),
);

/// Future of the local SQLite [Database] connection, opened once by [AppDatabase].
///
/// SQLite stores ONLY user-saved Favorites/Watchlist items and their pending
/// remote-sync queue; catalog titles and accounts live on mockapi.io.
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

/// Shared Dio client with sensible timeouts for all mockapi.io datasources.
final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
});

/// Service that checks interface status plus real internet reachability.
final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => ConnectivityService(logger: ref.watch(appLoggerProvider)),
);

/// Live online/offline stream watched by the badge and offline screens.
///
/// Override this provider in tests to simulate connectivity without plugins.
final isOnlineProvider = StreamProvider<bool>(
  (ref) => ref.watch(connectivityServiceProvider).watch(),
);
