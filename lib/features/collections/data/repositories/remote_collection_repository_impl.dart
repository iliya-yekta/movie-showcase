/// Layer: Data (Repository implementation — remote collections)
/// Purpose: Implements the Domain [RemoteCollectionRepository] using Dio and
/// [RepositoryMixin] for uniform guard/logging/failure translation.
library;

import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/core/repositories/repository_mixin.dart';
import 'package:movie_showcase/features/collections/data/datasources/remote_collection_data_source.dart';
import 'package:movie_showcase/features/collections/domain/entities/pending_sync_operation.dart';
import 'package:movie_showcase/features/collections/domain/repositories/remote_collection_repository.dart';

class RemoteCollectionRepositoryImpl
    with RepositoryMixin
    implements RemoteCollectionRepository {
  RemoteCollectionRepositoryImpl({required this._dataSource, this.logger});

  final RemoteCollectionDataSource _dataSource;

  @override
  final AppLogger? logger;

  @override
  Future<void> push(PendingSyncOperation operation) => guard(
    'push',
    () => _dataSource.push(operation),
    context: {
      'collection': operation.kind.name,
      'operation': operation.operation.name,
    },
  );
}
