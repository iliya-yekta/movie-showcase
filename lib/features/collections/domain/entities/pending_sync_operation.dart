/// Layer: Domain (Entity)
/// Purpose: One queued local collection change waiting to be pushed to
/// mockapi.io when the device is online again.
library;

import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';

/// Whether a queued operation adds or removes a saved title remotely.
enum PendingOperation { add, remove }

class PendingSyncOperation {
  const PendingSyncOperation({
    required this.id,
    required this.accountId,
    required this.kind,
    required this.operation,
    required this.titleUid,
    required this.titleJson,
    required this.createdAt,
  });

  final int id;
  final String accountId;
  final CollectionKind kind;
  final PendingOperation operation;
  final String titleUid;

  /// Serialized non-sensitive title snapshot (empty for removals).
  final String titleJson;
  final int createdAt;
}
