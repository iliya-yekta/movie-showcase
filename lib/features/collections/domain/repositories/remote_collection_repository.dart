import 'package:movie_showcase/features/collections/domain/entities/pending_sync_operation.dart';

/// Layer: Domain (Repository contract)
/// Purpose: Remote mirror of local favorite/watchlist changes on mockapi.io.
abstract interface class RemoteCollectionRepository {
  /// Pushes one queued [operation] to the matching mockapi.io resource.
  ///
  /// Implementations must be idempotent: retrying a pushed operation after a
  /// dropped response must not create duplicate rows.
  Future<void> push(PendingSyncOperation operation);
}
