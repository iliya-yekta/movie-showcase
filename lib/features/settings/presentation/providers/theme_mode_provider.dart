/// Layer: Presentation (State Notifier)
/// Purpose: Owns the app's `ThemeMode` (light / dark / system), restores it from
/// SharedPreferences at startup, and saves changes when the user switches theme.
///
/// Lives in the Settings feature (not `core_providers.dart`) because theme
/// preference is a user setting owned by Settings.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/providers/core_providers.dart';

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.dark;

  /// Reads the saved theme string from SharedPreferences and applies it.
  /// Does nothing if preferences haven't finished loading yet.
  Future<void> load() async {
    final service = ref.read(settingsServiceProvider);
    if (service == null) return;
    state = _parseThemeMode(service.getThemeMode());
  }

  /// Updates the UI immediately, then persists the choice to disk.
  Future<void> set(ThemeMode mode) async {
    state = mode;
    await ref
        .read(settingsServiceProvider)
        ?.setThemeMode(_serializeThemeMode(mode));
  }

  static ThemeMode _parseThemeMode(String? value) => switch (value) {
    'light' => ThemeMode.light,
    'system' => ThemeMode.system,
    _ => ThemeMode.dark,
  };

  static String _serializeThemeMode(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
    ThemeMode.system => 'system',
  };
}
