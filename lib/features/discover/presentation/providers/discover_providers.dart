/// Layer: Presentation (State providers)
/// Purpose: Holds Discover screen UI state (search text, selected genre) and
/// derives the filtered catalog via the `FilterTitles` domain use case.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/features/catalog/domain/entities/title.dart';
import 'package:movie_showcase/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:movie_showcase/features/discover/domain/usecases/filter_titles.dart';

/// Current search box text (watched by `DiscoverSearchField` and `filteredCatalogProvider`).
final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;

  void clear() => state = '';
}

/// Currently selected genre chip (defaults to `FilterTitles.allGenre` = `'All'`).
final selectedGenreProvider = NotifierProvider<SelectedGenreNotifier, String>(
  SelectedGenreNotifier.new,
);

class SelectedGenreNotifier extends Notifier<String> {
  @override
  String build() => FilterTitles.allGenre;

  void set(String value) => state = value;
}

/// Combines `catalogProvider` + search text + genre into one `AsyncValue`.
///
/// Because it returns `catalog.whenData(...)`, loading and error states from
/// the catalog pass straight through to the UI unchanged.
final filteredCatalogProvider = Provider<AsyncValue<List<Title>>>((ref) {
  final catalog = ref.watch(catalogProvider);
  final query = ref.watch(searchQueryProvider);
  final genre = ref.watch(selectedGenreProvider);
  const filterTitles = FilterTitles();

  return catalog.whenData(
    (titles) => filterTitles(titles: titles, query: query, genre: genre),
  );
});
