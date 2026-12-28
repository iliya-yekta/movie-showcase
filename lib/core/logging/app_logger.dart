import 'package:logger/logger.dart';

/// Layer: Core (Logging)
/// Purpose: Thin wrapper around the `logger` package so the rest of the app has
/// one consistent format and never calls `print` directly.
///
/// Set [debugMode] to `false` in release builds to silence trace/info messages.
class AppLogger {
  AppLogger({bool debugMode = true})
    : _logger = Logger(
        level: debugMode ? Level.trace : Level.warning,
        printer: PrettyPrinter(
          methodCount: 3,
          errorMethodCount: 8,
          lineLength: 100,
          colors: false,
          printEmojis: true,
          dateTimeFormat: DateTimeFormat.onlyTime,
        ),
      );

  final Logger _logger;

  void trace(String message, [Object? details]) =>
      _logger.t(message, error: details);

  void info(String message, [Object? details]) =>
      _logger.i(message, error: details);

  void warning(String message, [Object? details]) =>
      _logger.w(message, error: details);

  /// Logs an error together with its [stackTrace] and optional structured context
  /// (for example, `{'table': 'favorites', 'uid': 't01'}`) for easier debugging.
  void error(
    String message,
    Object error,
    StackTrace stackTrace, {
    Map<String, Object?> context = const {},
  }) {
    _logger.f(
      '$message | context=${context.isEmpty ? '{}' : context}',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
