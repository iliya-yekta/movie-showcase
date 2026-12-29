import 'package:movie_showcase/features/collections/domain/entities/collection_item.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/entities/pending_sync_operation.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';

/// Layer: Domain (Repository contract)
/// Purpose: Local favorite/watchlist operations that use cases are allowed to
/// call, without exposing SQLite or SQL strings to the UI.
abstract interface class CollectionRepository {
  /// Returns the set of title UIDs currently saved under [kind] for the active user.
  Future<Set<String>> getIds(CollectionKind kind);

  /// Returns saved items together with their local non-sensitive title snapshots.
  Future<List<CollectionItem>> getItems(CollectionKind kind);

  /// Whether [titleUid] is already saved under [kind].
  Future<bool> contains(CollectionKind kind, String titleUid);

  /// Saves [title] locally (with a snapshot) and queues a remote add operation.
  Future<void> add(CollectionKind kind, Title title);

  /// Removes [titleUid] locally and queues a remote remove operation.
  Future<void> remove(CollectionKind kind, String titleUid);

  /// Adds [title] if missing, removes it if present.
  ///
  /// Returns `true` when the item ends up **added** and `false` when **removed**,
  /// so the UI can show an accurate snackbar message.
  Future<bool> toggle(CollectionKind kind, Title title);

  /// Returns queued add/remove operations awaiting a remote sync.
  Future<List<PendingSyncOperation>> getPendingOperations();

  /// Removes one successfully synced operation from the queue.
  Future<void> markSynced(int operationId);
}
