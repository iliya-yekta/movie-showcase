import 'package:movie_showcase/features/collections/domain/entities/collection_item.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/entities/pending_sync_operation.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';

/// In-memory [CollectionRepository] for widget/provider tests.
///
/// Demonstrates how Riverpod providers can be tested by overriding ONE
/// provider (`collectionRepositoryProvider`) — zero SQLite or FFI required.
/// Optionally seed initial snapshots (e.g. to simulate saved titles offline).
class InMemoryCollectionRepository implements CollectionRepository {
  InMemoryCollectionRepository({
    Map<CollectionKind, Map<String, CollectionItem>>? initial,
  }) : _store = {
         for (final kind in CollectionKind.values)
           kind: <String, CollectionItem>{...?initial?[kind]},
       };

  final Map<CollectionKind, Map<String, CollectionItem>> _store;
  final List<PendingSyncOperation> pending = [];
  int _nextId = 1;

  Set<String> _ids(CollectionKind kind) => _store[kind]!.keys.toSet();

  void _queue(CollectionKind kind, PendingOperation op, String uid) {
    pending.add(
      PendingSyncOperation(
        id: _nextId++,
        accountId: 'local-guest',
        kind: kind,
        operation: op,
        titleUid: uid,
        titleJson: '',
        createdAt: _nextId,
      ),
    );
  }

  @override
  Future<Set<String>> getIds(CollectionKind kind) async => _ids(kind);

  @override
  Future<List<CollectionItem>> getItems(CollectionKind kind) async =>
      _store[kind]!.values.toList();

  @override
  Future<bool> contains(CollectionKind kind, String titleUid) async =>
      _store[kind]!.containsKey(titleUid);

  @override
  Future<void> add(CollectionKind kind, Title title) async {
    _store[kind]![title.uid] = CollectionItem(uid: title.uid, title: title);
    _queue(kind, PendingOperation.add, title.uid);
  }

  @override
  Future<void> remove(CollectionKind kind, String titleUid) async {
    _store[kind]!.remove(titleUid);
    _queue(kind, PendingOperation.remove, titleUid);
  }

  @override
  Future<bool> toggle(CollectionKind kind, Title title) async {
    if (_store[kind]!.containsKey(title.uid)) {
      await remove(kind, title.uid);
      return false;
    }
    await add(kind, title);
    return true;
  }

  @override
  Future<List<PendingSyncOperation>> getPendingOperations() async =>
      List.unmodifiable(pending);

  @override
  Future<void> markSynced(int operationId) async =>
      pending.removeWhere((op) => op.id == operationId);
}
