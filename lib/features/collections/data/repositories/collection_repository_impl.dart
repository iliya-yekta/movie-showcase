/// Layer: Data (Repository implementation)
/// Purpose: Implements [CollectionRepository] using [CollectionLocalDataSource],
/// and converts low-level database exceptions into typed `StorageFailure`s after
/// logging them with `logger`.
library;

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/features/collections/data/datasources/collection_local_data_source.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';

class CollectionRepositoryImpl implements CollectionRepository {
  CollectionRepositoryImpl({required this._dataSource, this._logger});

  final CollectionLocalDataSource _dataSource;
  final AppLogger? _logger;

  /// Shared error-handling wrapper so all five methods log context and translate
  /// unexpected SQLite errors consistently without repeating try/catch blocks.
  Future<T> _guard<T>(
    String operation,
    CollectionKind kind,
    Future<T> Function() action,
  ) async {
    try {
      return await action();
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'Collection operation failed',
        error,
        stackTrace,
        context: {'operation': operation, 'collection': kind.name},
      );
      Error.throwWithStackTrace(
        StorageFailure('Could not update your ${kind.name} collection'),
        stackTrace,
      );
    }
  }

  @override
  Future<Set<String>> getIds(CollectionKind kind) =>
      _guard('getIds', kind, () => _dataSource.getIds(kind));

  @override
  Future<bool> contains(CollectionKind kind, String titleUid) =>
      _guard('contains', kind, () => _dataSource.contains(kind, titleUid));

  @override
  Future<void> add(CollectionKind kind, String titleUid) =>
      _guard('add', kind, () => _dataSource.add(kind, titleUid));

  @override
  Future<void> remove(CollectionKind kind, String titleUid) =>
      _guard('remove', kind, () => _dataSource.remove(kind, titleUid));

  @override
  Future<bool> toggle(CollectionKind kind, String titleUid) =>
      _guard('toggle', kind, () async {
        // Single-user local database: checking then inserting/deleting is safe.
        final alreadySaved = await _dataSource.contains(kind, titleUid);
        if (alreadySaved) {
          await _dataSource.remove(kind, titleUid);
          return false; // now removed
        }
        await _dataSource.add(kind, titleUid);
        return true; // now added
      });
}
