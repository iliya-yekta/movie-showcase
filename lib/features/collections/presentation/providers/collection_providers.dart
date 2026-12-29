/// Layer: Presentation (State & Actions providers)
/// Purpose: Wires local + remote collection repositories into pure use cases and
/// exposes Riverpod state/actions for Favorites and Watchlist.
///
/// Dependency rule: providers in this file ARE the wiring point — they are the
/// only presentation files allowed to name concrete `data/` implementations.
/// Pages call use cases through [CollectionActions] / family providers and never
/// touch SQL or Dio.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/connectivity/connectivity_service.dart';
import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/features/account/presentation/providers/account_providers.dart';
import 'package:movie_showcase/features/collections/data/datasources/collection_local_data_source.dart';
import 'package:movie_showcase/features/collections/data/datasources/remote_collection_data_source.dart';
import 'package:movie_showcase/features/collections/data/repositories/collection_repository_impl.dart';
import 'package:movie_showcase/features/collections/data/repositories/remote_collection_repository_impl.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_item.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';
import 'package:movie_showcase/features/collections/domain/repositories/remote_collection_repository.dart';
import 'package:movie_showcase/features/collections/domain/usecases/add_collection_item.dart';
import 'package:movie_showcase/features/collections/domain/usecases/get_collection_ids.dart';
import 'package:movie_showcase/features/collections/domain/usecases/get_collection_items.dart';
import 'package:movie_showcase/features/collections/domain/usecases/remove_collection_item.dart';
import 'package:movie_showcase/features/collections/domain/usecases/sync_collection.dart';
import 'package:movie_showcase/features/collections/domain/usecases/toggle_collection_item.dart';
import 'package:movie_showcase/features/settings/presentation/providers/mock_api_provider.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';

/// Local SQLite datasource scoped to the active account (or local guest).
final collectionDataSourceProvider = Provider<CollectionLocalDataSource>((ref) {
  final database = ref.watch(databaseProvider);
  return CollectionLocalDataSource(
    databaseProvider: () => database,
    accountId: ref.watch(activeAccountIdProvider),
  );
});

/// Local collection repository exposed as its Domain interface.
final collectionRepositoryProvider = Provider<CollectionRepository>((ref) {
  return CollectionRepositoryImpl(
    dataSource: ref.watch(collectionDataSourceProvider),
    logger: ref.watch(appLoggerProvider),
  );
});

/// Remote collection datasource targeting `<baseUrl>/favorites` / `/watchlist`.
final remoteCollectionDataSourceProvider = Provider<RemoteCollectionDataSource>(
  (ref) {
    return RemoteCollectionDataSource(
      dio: ref.watch(dioProvider),
      baseUrlProvider: () => ref.read(mockApiBaseUrlProvider),
      logger: ref.watch(appLoggerProvider),
    );
  },
);

/// Remote collection repository exposed as its Domain interface.
final remoteCollectionRepositoryProvider = Provider<RemoteCollectionRepository>(
  (ref) {
    return RemoteCollectionRepositoryImpl(
      dataSource: ref.watch(remoteCollectionDataSourceProvider),
      logger: ref.watch(appLoggerProvider),
    );
  },
);

/// Use cases: providers call these, never repositories directly.
final getCollectionIdsUseCaseProvider = Provider<GetCollectionIdsUseCase>(
  (ref) => GetCollectionIdsUseCase(ref.watch(collectionRepositoryProvider)),
);

final getCollectionItemsUseCaseProvider = Provider<GetCollectionItemsUseCase>(
  (ref) => GetCollectionItemsUseCase(ref.watch(collectionRepositoryProvider)),
);

final toggleCollectionItemUseCaseProvider =
    Provider<ToggleCollectionItemUseCase>(
      (ref) =>
          ToggleCollectionItemUseCase(ref.watch(collectionRepositoryProvider)),
    );

final addCollectionItemUseCaseProvider = Provider<AddCollectionItemUseCase>(
  (ref) => AddCollectionItemUseCase(ref.watch(collectionRepositoryProvider)),
);

final removeCollectionItemUseCaseProvider =
    Provider<RemoveCollectionItemUseCase>(
      (ref) =>
          RemoveCollectionItemUseCase(ref.watch(collectionRepositoryProvider)),
    );

final syncCollectionUseCaseProvider = Provider<SyncCollectionUseCase>((ref) {
  return SyncCollectionUseCase(
    ref.watch(collectionRepositoryProvider),
    ref.watch(remoteCollectionRepositoryProvider),
  );
});

/// Family provider: one cached `Set<String>` per [CollectionKind].
final collectionIdsProvider =
    FutureProvider.family<Set<String>, CollectionKind>((ref, kind) {
      return ref.watch(getCollectionIdsUseCaseProvider)(kind);
    });

/// Family provider: saved items with offline-readable title snapshots.
final collectionItemsProvider =
    FutureProvider.family<List<CollectionItem>, CollectionKind>((ref, kind) {
      return ref.watch(getCollectionItemsUseCaseProvider)(kind);
    });

/// Number of local add/remove operations still awaiting a remote sync.
final pendingSyncCountProvider = FutureProvider<int>((ref) {
  return ref.watch(syncCollectionUseCaseProvider).pendingCount();
});

/// Background mirror of the local pending queue to mockapi.io.
final collectionSyncActionsProvider = Provider<CollectionSyncActions>((ref) {
  return CollectionSyncActions(
    ref,
    useCase: ref.watch(syncCollectionUseCaseProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
});

/// Single-flight wrapper around [SyncCollectionUseCase].
class CollectionSyncActions {
  CollectionSyncActions(
    this._ref, {
    required this.useCase,
    required this.connectivity,
  });

  final Ref _ref;
  final SyncCollectionUseCase useCase;
  final ConnectivityService connectivity;

  Future<int>? _inFlight;

  /// Pushes queued operations if online; deduplicates concurrent triggers.
  /// Sync failures are logged and leave the queue intact for the next attempt.
  Future<int> syncNow() {
    final existing = _inFlight;
    if (existing != null) return existing;

    final future = _run();
    _inFlight = future;
    future.whenComplete(() => _inFlight = null);
    return future;
  }

  Future<int> _run() async {
    if (!await connectivity.isOnline()) return 0;
    try {
      final synced = await useCase();
      if (synced > 0) {
        _ref.invalidate(pendingSyncCountProvider);
      }
      return synced;
    } on Object catch (error, stackTrace) {
      _ref
          .read(appLoggerProvider)
          .error('Collection remote sync failed', error, stackTrace);
      return 0;
    }
  }
}

/// Small command object for mutating collections from widgets.
final collectionActionsProvider = Provider<CollectionActions>((ref) {
  return CollectionActions(
    ref,
    toggle: ref.watch(toggleCollectionItemUseCaseProvider),
    add: ref.watch(addCollectionItemUseCaseProvider),
    remove: ref.watch(removeCollectionItemUseCaseProvider),
    sync: ref.watch(collectionSyncActionsProvider),
  );
});

class CollectionActions {
  const CollectionActions(
    this._ref, {
    required this.toggle,
    required this.add,
    required this.remove,
    required this.sync,
  });

  final Ref _ref;
  final ToggleCollectionItemUseCase toggle;
  final AddCollectionItemUseCase add;
  final RemoveCollectionItemUseCase remove;
  final CollectionSyncActions sync;

  void _refresh(CollectionKind kind) {
    _ref.invalidate(collectionIdsProvider(kind));
    _ref.invalidate(collectionItemsProvider(kind));
    _ref.invalidate(pendingSyncCountProvider);
  }

  /// Toggles [title] in [kind], then triggers a background remote mirror.
  Future<bool> toggleItem(CollectionKind kind, Title title) async {
    final isAdded = await toggle(kind, title);
    _refresh(kind);
    unawaited(sync.syncNow());
    return isAdded;
  }

  /// Explicit add — used by the Undo button so undoing never toggles off an item
  /// that was re-added elsewhere meanwhile.
  Future<void> addItem(CollectionKind kind, Title title) async {
    await add(kind, title);
    _refresh(kind);
    unawaited(sync.syncNow());
  }

  Future<void> removeItem(CollectionKind kind, String titleUid) async {
    await remove(kind, titleUid);
    _refresh(kind);
    unawaited(sync.syncNow());
  }
}
