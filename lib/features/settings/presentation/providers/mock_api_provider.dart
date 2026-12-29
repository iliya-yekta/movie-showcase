/// Layer: Presentation (State Notifier)
/// Purpose: Owns the mockapi.io base URL, restored from SharedPreferences at
/// startup and saved when the user edits it in Settings.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/providers/core_providers.dart';

/// Base URL of the mockapi.io project, e.g. `https://<project>.mockapi.io`.
///
/// Empty string means "not configured yet" — remote datasources then throw a
/// friendly [NetworkFailure] instead of making an invalid request.
final mockApiBaseUrlProvider = NotifierProvider<MockApiBaseUrlNotifier, String>(
  MockApiBaseUrlNotifier.new,
);

class MockApiBaseUrlNotifier extends Notifier<String> {
  @override
  String build() => '';

  /// Loads the saved URL once preferences are ready.
  Future<void> load() async {
    final service = ref.read(settingsServiceProvider);
    if (service == null) return;
    state = (service.getBaseUrl() ?? '').trim();
  }

  /// Updates the UI immediately and persists the normalized URL.
  Future<void> set(String value) async {
    final normalized = value.trim().replaceFirst(RegExp(r'/+$'), '');
    state = normalized;
    await ref.read(settingsServiceProvider)?.setBaseUrl(normalized);
  }
}
