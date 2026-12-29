import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/connectivity/connectivity_service.dart';
import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_item.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/entities/pending_sync_operation.dart';
import 'package:movie_showcase/features/collections/domain/repositories/remote_collection_repository.dart';
import 'package:movie_showcase/features/collections/presentation/providers/collection_providers.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';

import '../../../helpers/in_memory_collection_repository.dart';
import '../../../helpers/test_data.dart';

class _RecordingRemoteRepository implements RemoteCollectionRepository {
  final pushed = <PendingSyncOperation>[];

  @override
  Future<void> push(PendingSyncOperation operation) async {
    pushed.add(operation);
  }
}

void main() {
  late ProviderContainer container;
  late InMemoryCollectionRepository local;
  late _RecordingRemoteRepository remote;

  const newTitle = Title(
    uid: 't99',
    title: 'Nova',
    type: 'movie',
    year: 2026,
    releaseDate: '2026-01-01',
    rating: 7.5,
    voteCount: 10,
    genres: ['Drama'],
  );

  setUp(() {
    local = InMemoryCollectionRepository(
      initial: {
        CollectionKind.favorite: {
          't01': CollectionItem(uid: 't01', title: testTitleModel()),
        },
        CollectionKind.watchlist: {
          't02': CollectionItem(
            uid: 't02',
            title: testTitleModel(uid: 't02', title: 'Neon Harbor'),
          ),
        },
      },
    );
    remote = _RecordingRemoteRepository();
    container = ProviderContainer(
      overrides: [
        collectionRepositoryProvider.overrideWithValue(local),
        remoteCollectionRepositoryProvider.overrideWithValue(remote),
        connectivityServiceProvider.overrideWithValue(
          ConnectivityService(probe: () async => true),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  test('collectionIdsProvider loads initial IDs per CollectionKind', () async {
    final favorites = await container.read(
      collectionIdsProvider(CollectionKind.favorite).future,
    );
    final watchlist = await container.read(
      collectionIdsProvider(CollectionKind.watchlist).future,
    );

    expect(favorites, {'t01'});
    expect(watchlist, {'t02'});
  });

  test(
    'toggle updates use case, refreshes provider state, and queues sync',
    () async {
      final sub = container.listen(
        collectionIdsProvider(CollectionKind.favorite),
        (_, _) {},
      );
      addTearDown(sub.close);

      final actions = container.read(collectionActionsProvider);

      final nowAdded = await actions.toggleItem(
        CollectionKind.favorite,
        newTitle,
      );
      expect(nowAdded, isTrue);
      final afterAdd = await container.read(
        collectionIdsProvider(CollectionKind.favorite).future,
      );
      expect(afterAdd, containsAll(['t01', 't99']));

      // Wait for the background single-flight sync to drain.
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(remote.pushed.map((op) => op.titleUid), ['t99']);
      expect(local.pending, isEmpty);

      final nowAddedAgain = await actions.toggleItem(
        CollectionKind.favorite,
        newTitle,
      );
      expect(nowAddedAgain, isFalse);
      final afterRemove = await container.read(
        collectionIdsProvider(CollectionKind.favorite).future,
      );
      expect(afterRemove, {'t01'});

      expect(
        await container.read(
          collectionIdsProvider(CollectionKind.watchlist).future,
        ),
        {'t02'},
      );
    },
  );

  test('remove followed by add (Undo pattern) restores the item', () async {
    final sub = container.listen(
      collectionIdsProvider(CollectionKind.watchlist),
      (_, _) {},
    );
    addTearDown(sub.close);

    final actions = container.read(collectionActionsProvider);
    await actions.removeItem(CollectionKind.watchlist, 't02');
    expect(
      await container.read(
        collectionIdsProvider(CollectionKind.watchlist).future,
      ),
      isEmpty,
    );

    await actions.addItem(
      CollectionKind.watchlist,
      testTitleModel(uid: 't02', title: 'Neon Harbor'),
    ); // Undo
    expect(
      await container.read(
        collectionIdsProvider(CollectionKind.watchlist).future,
      ),
      {'t02'},
    );
  });
}
