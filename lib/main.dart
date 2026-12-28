import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/app/app.dart';

/// Application entry point.
///
/// Wraps the whole widget tree in a Riverpod [ProviderScope] so every page and
/// service can share the same providers (state, repositories, settings).
Future<void> main() async {
  // Required before using plugins (SharedPreferences, SQLite, assets) or async main.
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProviderScope(child: MovieShowcaseApp()));
}
