/// Layer: Core (Architecture helper)
/// Purpose: Shared guard, logging, and typed-failure translation for every Data
/// repository so error handling is written once instead of repeated per method.
library;

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';

/// Mixin that gives Data repositories one consistent error-handling wrapper.
///
/// Mixins cannot declare constructors, so each repository exposes its own
/// [logger] getter (usually `final AppLogger? logger;` initialized in the
/// constructor). [guard] lets already-typed [AppFailure]s pass through while
/// logging unexpected low-level errors and rethrowing a typed failure with the
/// original stack trace preserved.
mixin RepositoryMixin {
  /// Logger supplied by the repository that uses this mixin.
  AppLogger? get logger;

  /// Executes [action] inside a uniform error boundary.
  ///
  /// Pass [context] (operation, table, endpoint, etc.) to make log output
  /// actionable without leaking sensitive values like passwords or tokens.
  /// [translate] chooses the [AppFailure] subtype for unexpected errors;
  /// defaults to [StorageFailure] for local repositories.
  Future<R> guard<R>(
    String operation,
    Future<R> Function() action, {
    Map<String, Object?>? context,
    AppFailure Function(Object error, StackTrace stackTrace)? translate,
  }) async {
    try {
      return await action();
    } on AppFailure {
      // Data sources already translated this into a clean Domain/Core failure.
      rethrow;
    } on Object catch (error, stackTrace) {
      logger?.error(
        '$runtimeType.$operation failed',
        error,
        stackTrace,
        context: context ?? const <String, Object?>{},
      );
      Error.throwWithStackTrace(
        translate?.call(error, stackTrace) ??
            StorageFailure('$operation failed'),
        stackTrace,
      );
    }
  }
}
