import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/collection_repository.dart';

final collectionRepositoryProvider = Provider<CollectionRepository>((ref) {
  return CollectionRepository();
});

final favoriteIdsProvider = FutureProvider<Set<String>>((ref) {
  return ref
      .watch(collectionRepositoryProvider)
      .getIds(CollectionKind.favorite);
});

final watchlistIdsProvider = FutureProvider<Set<String>>((ref) {
  return ref
      .watch(collectionRepositoryProvider)
      .getIds(CollectionKind.watchlist);
});

final collectionActionsProvider = Provider<CollectionActions>((ref) {
  return CollectionActions(ref, ref.watch(collectionRepositoryProvider));
});

class CollectionActions {
  const CollectionActions(this._ref, this._repository);

  final Ref _ref;
  final CollectionRepository _repository;

  Future<bool> toggleFavorite(String uid) async {
    final isAdded = await _repository.toggle(CollectionKind.favorite, uid);
    _ref.invalidate(favoriteIdsProvider);
    return isAdded;
  }

  Future<bool> toggleWatchlist(String uid) async {
    final isAdded = await _repository.toggle(CollectionKind.watchlist, uid);
    _ref.invalidate(watchlistIdsProvider);
    return isAdded;
  }

  Future<void> removeFavorite(String uid) async {
    await _repository.remove(CollectionKind.favorite, uid);
    _ref.invalidate(favoriteIdsProvider);
  }

  Future<void> removeWatchlist(String uid) async {
    await _repository.remove(CollectionKind.watchlist, uid);
    _ref.invalidate(watchlistIdsProvider);
  }
}
