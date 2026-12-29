/// Layer: Data (Repository implementation — local SQLite)
/// Purpose: Implements [CollectionRepository] using [CollectionLocalDataSource]
/// and [RepositoryMixin] for uniform guard/logging/`StorageFailure` translation.
library;

import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/core/repositories/repository_mixin.dart';
import 'package:movie_showcase/features/collections/data/datasources/collection_local_data_source.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_item.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/entities/pending_sync_operation.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';

class CollectionRepositoryImpl
    with RepositoryMixin
    implements CollectionRepository {
  CollectionRepositoryImpl({required this._dataSource, this.logger});

  final CollectionLocalDataSource _dataSource;

  @override
  final AppLogger? logger;

  @override
  Future<Set<String>> getIds(CollectionKind kind) => guard(
    'getIds',
    () => _dataSource.getIds(kind),
    context: {'operation': 'getIds', 'collection': kind.name},
  );

  @override
  Future<List<CollectionItem>> getItems(CollectionKind kind) => guard(
    'getItems',
    () => _dataSource.getItems(kind),
    context: {'operation': 'getItems', 'collection': kind.name},
  );

  @override
  Future<bool> contains(CollectionKind kind, String titleUid) => guard(
    'contains',
    () => _dataSource.contains(kind, titleUid),
    context: {'operation': 'contains', 'collection': kind.name},
  );

  @override
  Future<void> add(CollectionKind kind, Title title) => guard(
    'add',
    () => _dataSource.add(kind, title),
    context: {'operation': 'add', 'collection': kind.name},
  );

  @override
  Future<void> remove(CollectionKind kind, String titleUid) => guard(
    'remove',
    () => _dataSource.remove(kind, titleUid),
    context: {'operation': 'remove', 'collection': kind.name},
  );

  @override
  Future<bool> toggle(CollectionKind kind, Title title) =>
      guard('toggle', () async {
        // Single-user local database: checking then inserting/deleting is safe.
        final alreadySaved = await _dataSource.contains(kind, title.uid);
        if (alreadySaved) {
          await _dataSource.remove(kind, title.uid);
          return false; // now removed
        }
        await _dataSource.add(kind, title);
        return true; // now added
      }, context: {'operation': 'toggle', 'collection': kind.name});

  @override
  Future<List<PendingSyncOperation>> getPendingOperations() => guard(
    'getPendingOperations',
    _dataSource.getPendingOperations,
    context: {'operation': 'getPendingOperations'},
  );

  @override
  Future<void> markSynced(int operationId) => guard(
    'markSynced',
    () => _dataSource.deletePendingOperation(operationId),
    context: {'operation': 'markSynced', 'id': operationId},
  );
}
