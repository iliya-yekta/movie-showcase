/// Layer: App (Composition Root)
/// Purpose: Builds the root [MaterialApp.router], applies the selected theme, and
/// kicks off non-visual startup work (preferences restore, SQLite warm-up, and
/// the connectivity-driven collection sync listener).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/app/router/app_router.dart';
import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/core/theme/app_theme.dart';
import 'package:movie_showcase/features/collections/presentation/providers/collection_sync_provider.dart';
import 'package:movie_showcase/features/settings/presentation/providers/mock_api_provider.dart';
import 'package:movie_showcase/features/settings/presentation/providers/theme_mode_provider.dart';

class MovieShowcaseApp extends ConsumerStatefulWidget {
  const MovieShowcaseApp({super.key});

  @override
  ConsumerState<MovieShowcaseApp> createState() => _MovieShowcaseAppState();
}

class _MovieShowcaseAppState extends ConsumerState<MovieShowcaseApp> {
  @override
  void initState() {
    super.initState();
    // Watch the reconnect listener for the entire app lifetime and defer startup
    // I/O until after the first frame so the UI appears immediately.
    ref.read(collectionSyncListenerProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeServices());
  }

  /// Restores saved preferences and pre-opens the local SQLite database.
  ///
  /// Errors are logged rather than crashing startup: the app can still open with
  /// its default theme and retry database access when a collection is used.
  Future<void> _initializeServices() async {
    if (!mounted) return;

    try {
      await ref.read(themeModeProvider.notifier).load();
      await ref.read(mockApiBaseUrlProvider.notifier).load();
    } on Object catch (error, stackTrace) {
      ref
          .read(appLoggerProvider)
          .error('Preferences restore failed', error, stackTrace);
    }

    if (!mounted) return;
    try {
      await ref.read(databaseProvider);
    } on Object catch (error, stackTrace) {
      ref
          .read(appLoggerProvider)
          .error(
            'Database initialization failed',
            error,
            stackTrace,
            context: {'database': _databaseFileName},
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Movie Showcase',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}

/// Database file name used only for diagnostic log context.
const _databaseFileName = 'movie_showcase.db';
