/// Layer: Domain (Use case)
/// Purpose: Drains the local pending-sync queue to mockapi.io in order.
///
/// Pure Dart orchestration between the local and remote collection repository
/// interfaces — providers only call `call()` and know nothing about HTTP or SQL.
/// On failure the remaining queue stays intact for the next online attempt.
library;

import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';
import 'package:movie_showcase/features/collections/domain/repositories/remote_collection_repository.dart';

class SyncCollectionUseCase {
  const SyncCollectionUseCase(this._localRepository, this._remoteRepository);

  final CollectionRepository _localRepository;
  final RemoteCollectionRepository _remoteRepository;

  /// Pushes queued operations in order and returns how many succeeded.
  Future<int> call() async {
    final pending = await _localRepository.getPendingOperations();
    var synced = 0;

    for (final operation in pending) {
      try {
        await _remoteRepository.push(operation);
      } on Object {
        // Stop at the first failure so add/remove ordering stays intact.
        break;
      }
      await _localRepository.markSynced(operation.id);
      synced++;
    }
    return synced;
  }

  /// Number of local operations still waiting to be pushed.
  Future<int> pendingCount() async =>
      (await _localRepository.getPendingOperations()).length;
}
