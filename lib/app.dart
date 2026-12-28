import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/core_providers.dart';

class MovieShowcaseApp extends ConsumerStatefulWidget {
  const MovieShowcaseApp({super.key});

  @override
  ConsumerState<MovieShowcaseApp> createState() => _MovieShowcaseAppState();
}

class _MovieShowcaseAppState extends ConsumerState<MovieShowcaseApp> {
  @override
  void initState() {
    super.initState();
    Future<void>(() async {
      await ref.read(themeModeProvider.notifier).load();
      try {
        await ref.read(databaseProvider);
      } on Object catch (error, stackTrace) {
        ref
            .read(appLoggerProvider)
            .error(
              'Database initialization failed',
              error,
              stackTrace,
              context: {'database': 'movie_showcase.db'},
            );
      }
    });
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
