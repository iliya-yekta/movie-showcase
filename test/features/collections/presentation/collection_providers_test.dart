import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';
import 'package:movie_showcase/features/collections/presentation/providers/collection_providers.dart';

/// Simple in-memory implementation of the Domain repository interface.
/// Demonstrates how Riverpod providers can be unit-tested by overriding ONE
/// provider (`collectionRepositoryProvider`) — zero SQLite or FFI required.
class _InMemoryCollectionRepository implements CollectionRepository {
  final Map<CollectionKind, Set<String>> _store = {
    CollectionKind.favorite: {'t01'},
    CollectionKind.watchlist: {'t02'},
  };

  @override
  Future<Set<String>> getIds(CollectionKind kind) async =>
      Set<String>.unmodifiable(_store[kind]!);

  @override
  Future<bool> contains(CollectionKind kind, String titleUid) async =>
      _store[kind]!.contains(titleUid);

  @override
  Future<void> add(CollectionKind kind, String titleUid) async {
    _store[kind]!.add(titleUid);
  }

  @override
  Future<void> remove(CollectionKind kind, String titleUid) async {
    _store[kind]!.remove(titleUid);
  }

  @override
  Future<bool> toggle(CollectionKind kind, String titleUid) async {
    if (_store[kind]!.contains(titleUid)) {
      _store[kind]!.remove(titleUid);
      return false;
    }
    _store[kind]!.add(titleUid);
    return true;
  }
}

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        collectionRepositoryProvider.overrideWithValue(
          _InMemoryCollectionRepository(),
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
    'toggle updates repository AND refreshes watched provider state',
    () async {
      // Keep a listener active so the family provider stays alive between reads
      // (in the real UI, widgets watching the provider keep it alive).
      final sub = container.listen(
        collectionIdsProvider(CollectionKind.favorite),
        (_, _) {},
      );
      addTearDown(sub.close);

      final actions = container.read(collectionActionsProvider);

      final nowAdded = await actions.toggle(CollectionKind.favorite, 't99');
      expect(nowAdded, isTrue);
      final afterAdd = await container.read(
        collectionIdsProvider(CollectionKind.favorite).future,
      );
      expect(afterAdd, containsAll(['t01', 't99']));

      final nowAddedAgain = await actions.toggle(
        CollectionKind.favorite,
        't99',
      );
      expect(nowAddedAgain, isFalse);
      final afterRemove = await container.read(
        collectionIdsProvider(CollectionKind.favorite).future,
      );
      expect(afterRemove, {'t01'});

      // Watchlist must be untouched by favorite changes.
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
    await actions.remove(CollectionKind.watchlist, 't02');
    expect(
      await container.read(
        collectionIdsProvider(CollectionKind.watchlist).future,
      ),
      isEmpty,
    );

    await actions.add(CollectionKind.watchlist, 't02'); // Undo
    expect(
      await container.read(
        collectionIdsProvider(CollectionKind.watchlist).future,
      ),
      {'t02'},
    );
  });
}
