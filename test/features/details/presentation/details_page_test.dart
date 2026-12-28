import 'package:flutter/material.dart' hide Title;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/theme/app_theme.dart';
import 'package:movie_showcase/features/catalog/domain/entities/title.dart';
import 'package:movie_showcase/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:movie_showcase/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';
import 'package:movie_showcase/features/collections/presentation/providers/collection_providers.dart';
import 'package:movie_showcase/features/details/presentation/pages/details_page.dart';

class _FakeCatalogRepository implements CatalogRepository {
  _FakeCatalogRepository(this.titles);

  final List<Title> titles;

  @override
  Future<List<Title>> getTitles() async => titles;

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

  Set<String> _setFor(CollectionKind kind) => switch (kind) {
    CollectionKind.favorite => favoriteIds,
    CollectionKind.watchlist => watchlistIds,
  };

  @override
  Future<Set<String>> getIds(CollectionKind kind) async =>
      Set<String>.of(_setFor(kind));

  @override
  Future<bool> contains(CollectionKind kind, String titleUid) async =>
      _setFor(kind).contains(titleUid);

  @override
  Future<void> add(CollectionKind kind, String titleUid) async {
    _setFor(kind).add(titleUid);
  }

  @override
  Future<void> remove(CollectionKind kind, String titleUid) async {
    _setFor(kind).remove(titleUid);
  }

  @override
  Future<bool> toggle(CollectionKind kind, String titleUid) async {
    final target = _setFor(kind);
    if (target.remove(titleUid)) return false;
    target.add(titleUid);
    return true;
  }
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
            catalogRepositoryProvider.overrideWithValue(
              _FakeCatalogRepository(const [movie]),
            ),
            collectionRepositoryProvider.overrideWithValue(fakeCollections),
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
}
