import 'package:flutter/material.dart' hide Title;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/connectivity/connectivity_service.dart';
import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/core/theme/app_theme.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_item.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/entities/pending_sync_operation.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';
import 'package:movie_showcase/features/collections/domain/repositories/remote_collection_repository.dart';
import 'package:movie_showcase/features/collections/presentation/providers/collection_providers.dart';
import 'package:movie_showcase/features/details/presentation/pages/details_page.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';
import 'package:movie_showcase/features/title/domain/repositories/title_repository.dart';
import 'package:movie_showcase/features/title/presentation/providers/title_providers.dart';

class _FakeTitleRepository implements TitleRepository {
  const _FakeTitleRepository(this.titles);

  final List<Title> titles;

  @override
  Future<Title?> getByUid(String uid) async {
    for (final title in titles) {
      if (title.uid == uid) return title;
    }
    return null;
  }
}

class _FakeCollectionRepository implements CollectionRepository {
  final Set<String> favoriteIds = {};
  final Set<String> watchlistIds = {};
  int _nextId = 1;

  Set<String> _setFor(CollectionKind kind) => switch (kind) {
    CollectionKind.favorite => favoriteIds,
    CollectionKind.watchlist => watchlistIds,
  };

  @override
  Future<Set<String>> getIds(CollectionKind kind) async =>
      Set<String>.of(_setFor(kind));

  @override
  Future<List<CollectionItem>> getItems(CollectionKind kind) async => [
    for (final uid in _setFor(kind)) CollectionItem(uid: uid),
  ];

  @override
  Future<bool> contains(CollectionKind kind, String titleUid) async =>
      _setFor(kind).contains(titleUid);

  @override
  Future<void> add(CollectionKind kind, Title title) async {
    _setFor(kind).add(title.uid);
  }

  @override
  Future<void> remove(CollectionKind kind, String titleUid) async {
    _setFor(kind).remove(titleUid);
  }

  @override
  Future<bool> toggle(CollectionKind kind, Title title) async {
    final target = _setFor(kind);
    if (target.remove(title.uid)) return false;
    target.add(title.uid);
    return true;
  }

  @override
  Future<List<PendingSyncOperation>> getPendingOperations() async {
    final ops = [
      for (final kind in CollectionKind.values)
        for (final uid in _setFor(kind))
          PendingSyncOperation(
            id: _nextId++,
            accountId: 'local-guest',
            kind: kind,
            operation: PendingOperation.add,
            titleUid: uid,
            titleJson: '',
            createdAt: _nextId,
          ),
    ];
    return ops;
  }

  @override
  Future<void> markSynced(int operationId) async {}
}

class _NoOpRemoteCollectionRepository implements RemoteCollectionRepository {
  @override
  Future<void> push(PendingSyncOperation operation) async {}
}

void main() {
  const movie = Title(
    uid: 't01',
    title: 'The Last Horizon',
    type: 'movie',
    year: 2025,
    releaseDate: '2025-03-14',
    rating: 8.7,
    voteCount: 1240,
    runtime: 132,
    genres: ['Sci-Fi', 'Adventure'],
    tagline: 'Beyond the edge, everything begins again.',
    overview: 'A crew crosses the last known horizon.',
    poster: 'assets/posters/t01.png',
    backdrop: 'assets/backdrops/t01.png',
    cast: ['Mara Vance'],
    creator: 'Ari Ellison',
    maturity: 'PG-13',
  );

  testWidgets(
    'Details Favorite and Watchlist buttons update state, repository, and snackbars',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeCollections = _FakeCollectionRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            connectivityServiceProvider.overrideWithValue(
              ConnectivityService(probe: () async => true),
            ),
            titleRepositoryProvider.overrideWithValue(
              const _FakeTitleRepository([movie]),
            ),
            collectionRepositoryProvider.overrideWithValue(fakeCollections),
            remoteCollectionRepositoryProvider.overrideWithValue(
              _NoOpRemoteCollectionRepository(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const DetailsPage(uid: 't01'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('The Last Horizon'), findsOneWidget);
      expect(find.text('MOVIE'), findsOneWidget);

      // --- Favorite toggle ON ---
      final favButton = find.text('Add to Favorites');
      await tester.ensureVisible(favButton);
      await tester.pumpAndSettle();
      await tester.tap(favButton);
      await tester.pump(); // process async toggle + provider invalidation
      await tester.pump(const Duration(milliseconds: 400));

      expect(fakeCollections.favoriteIds, {'t01'});
      expect(find.text('Favorited'), findsOneWidget);
      expect(find.text('Added to Favorites'), findsOneWidget);

      // --- Watchlist toggle ON (independent of Favorite) ---
      final watchButton = find.text('Add to Watchlist');
      await tester.ensureVisible(watchButton);
      await tester.pumpAndSettle();
      await tester.tap(watchButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(fakeCollections.watchlistIds, {'t01'});
      expect(fakeCollections.favoriteIds, {'t01'}); // still favorited
      expect(find.text('In Watchlist'), findsOneWidget);
      expect(find.text('Added to Watchlist'), findsOneWidget);

      // --- Favorite toggle OFF (Watchlist unaffected) ---
      final favActiveButton = find.text('Favorited');
      await tester.ensureVisible(favActiveButton);
      await tester.pumpAndSettle();
      await tester.tap(favActiveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(fakeCollections.favoriteIds, isEmpty);
      expect(fakeCollections.watchlistIds, {'t01'});
      expect(find.text('Add to Favorites'), findsOneWidget);
      expect(find.text('Removed from Favorites'), findsOneWidget);
    },
  );

  testWidgets('shows a friendly offline view without sensitive data', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isOnlineProvider.overrideWith((ref) => Stream.value(false)),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const DetailsPage(uid: 't01'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("You're offline"), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('The Last Horizon'), findsNothing);
  });
}
