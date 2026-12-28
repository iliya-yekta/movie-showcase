/// Layer: Presentation (State & Actions providers)
/// Purpose: Connects Riverpod to [CollectionRepository] and refreshes affected
/// UI automatically whenever a favorite or watchlist item changes.
///
/// Dependency rule: providers in this file wire `CollectionRepositoryImpl` to
/// the Domain `CollectionRepository` interface. Pages/widgets only watch
/// `collectionIdsProvider(kind)` and call `collectionActionsProvider` — they
/// never import `data/` or write SQL.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/features/collections/data/datasources/collection_local_data_source.dart';
import 'package:movie_showcase/features/collections/data/repositories/collection_repository_impl.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';

/// Overridable binding to the Domain repository interface (tests substitute a fake).
final collectionDataSourceProvider = Provider<CollectionLocalDataSource>(
  (ref) => CollectionLocalDataSource(),
);

final collectionRepositoryProvider = Provider<CollectionRepository>((ref) {
  return CollectionRepositoryImpl(
    dataSource: ref.watch(collectionDataSourceProvider),
    logger: ref.watch(appLoggerProvider),
  );
});

/// Family provider: one cached `Set<String>` per [CollectionKind].
///
/// Instead of maintaining two near-identical providers (`favoriteIdsProvider` and
/// `watchlistIdsProvider`) and writing `_isFavorite ? ... : ...` in every widget,
/// screens simply watch `collectionIdsProvider(kind)`. Invalidating
/// `collectionIdsProvider(kind)` refreshes ONLY that collection.
final collectionIdsProvider =
    FutureProvider.family<Set<String>, CollectionKind>(
      (ref, kind) => ref.watch(collectionRepositoryProvider).getIds(kind),
    );

/// Small command object for mutating collections from widgets.
///
/// Widgets call `ref.read(collectionActionsProvider).toggle(...)` and do not need
/// to know anything about SQLite or provider invalidation details.
final collectionActionsProvider = Provider<CollectionActions>(
  (ref) => CollectionActions(ref, ref.watch(collectionRepositoryProvider)),
);

class CollectionActions {
  const CollectionActions(this._ref, this._repository);

  final Ref _ref;
  final CollectionRepository _repository;

  /// Toggles [uid] in [kind] and returns `true` if it is now added.
  Future<bool> toggle(CollectionKind kind, String uid) async {
    final isAdded = await _repository.toggle(kind, uid);
    _ref.invalidate(collectionIdsProvider(kind));
    return isAdded;
  }

  /// Explicit add — used by the Undo button so undoing never removes an item
  /// that is already present (unlike calling `toggle` blindly).
  Future<void> add(CollectionKind kind, String uid) async {
    await _repository.add(kind, uid);
    _ref.invalidate(collectionIdsProvider(kind));
  }

  Future<void> remove(CollectionKind kind, String uid) async {
    await _repository.remove(kind, uid);
    _ref.invalidate(collectionIdsProvider(kind));
  }
}
