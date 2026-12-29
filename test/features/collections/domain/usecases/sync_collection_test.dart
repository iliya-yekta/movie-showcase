import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_item.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/entities/pending_sync_operation.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';
import 'package:movie_showcase/features/collections/domain/repositories/remote_collection_repository.dart';
import 'package:movie_showcase/features/collections/domain/usecases/sync_collection.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';

class _FakeLocalRepository implements CollectionRepository {
  _FakeLocalRepository(this.pending);

  final List<PendingSyncOperation> pending;
  final List<int> syncedIds = [];

  @override
  Future<Set<String>> getIds(CollectionKind kind) async => {};

  @override
  Future<List<CollectionItem>> getItems(CollectionKind kind) async => [];

  @override
  Future<bool> contains(CollectionKind kind, String titleUid) async => false;

  @override
  Future<void> add(CollectionKind kind, Title title) async {}

  @override
  Future<void> remove(CollectionKind kind, String titleUid) async {}

  @override
  Future<bool> toggle(CollectionKind kind, Title title) async => true;

  @override
  Future<List<PendingSyncOperation>> getPendingOperations() async =>
      List.unmodifiable(pending);

  @override
  Future<void> markSynced(int operationId) async {
    syncedIds.add(operationId);
    pending.removeWhere((op) => op.id == operationId);
  }
}

class _FakeRemoteRepository implements RemoteCollectionRepository {
  _FakeRemoteRepository(this.failOnId);

  final int? failOnId;
  final List<int> pushedIds = [];

  @override
  Future<void> push(PendingSyncOperation operation) async {
    if (operation.id == failOnId) {
      throw const NetworkFailure('Offline');
    }
    pushedIds.add(operation.id);
  }
}

PendingSyncOperation _op(int id) => PendingSyncOperation(
  id: id,
  accountId: 'local-guest',
  kind: CollectionKind.favorite,
  operation: PendingOperation.add,
  titleUid: 't0$id',
  titleJson: '{}',
  createdAt: id,
);

void main() {
  test(
    'drains the queue in order and returns the number of synced operations',
    () async {
      final local = _FakeLocalRepository([_op(1), _op(2)]);
      final remote = _FakeRemoteRepository(null);
      final useCase = SyncCollectionUseCase(local, remote);

      expect(await useCase.pendingCount(), 2);
      expect(await useCase(), 2);
      expect(remote.pushedIds, [1, 2]);
      expect(local.syncedIds, [1, 2]);
      expect(await useCase.pendingCount(), 0);
    },
  );

  test(
    'stops at the first failure so add/remove ordering stays intact',
    () async {
      final local = _FakeLocalRepository([_op(1), _op(2), _op(3)]);
      final remote = _FakeRemoteRepository(2);
      final useCase = SyncCollectionUseCase(local, remote);

      expect(await useCase(), 1);
      expect(remote.pushedIds, [1]);
      expect(local.syncedIds, [1]);
      expect(await useCase.pendingCount(), 2);
    },
  );
}
