import 'package:logger/logger.dart';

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

  void trace(String message, [Object? details]) => _logger.t(message, error: details);
  void info(String message, [Object? details]) => _logger.i(message, error: details);
  void warning(String message, [Object? details]) => _logger.w(message, error: details);
  void error(String message, Object error, StackTrace stackTrace, {Map<String, Object?> context = const {}}) {
    _logger.f(
      '$message | context=${context.isEmpty ? '{}' : context}',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
