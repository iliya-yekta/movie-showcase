/// Layer: Domain (Use case / Business rule)
/// Purpose: Filters a list of titles by a free-text search query AND a genre chip.
///
/// Why this lives in Domain instead of inside a Riverpod provider:
/// - It is a business rule ("what counts as a match?"), independent of UI widgets.
/// - It is a pure function — unit tests can verify every case without Flutter or
///   SQLite or Riverpod.
///
/// Usage: `const FilterTitles()(titles: allTitles, query: 'space', genre: 'Sci-Fi')`
/// (`call` lets the class instance be invoked like a function).
library;

import 'package:movie_showcase/features/catalog/domain/entities/title.dart';

class FilterTitles {
  const FilterTitles();

  /// Sentinel genre value meaning "don't filter by genre".
  static const allGenre = 'All';

  /// Genres shown as filter chips on Discover (must match `dummy_data.json`).
  static const availableGenres = <String>[
    allGenre,
    'Action',
    'Adventure',
    'Animation',
    'Comedy',
    'Drama',
    'Fantasy',
    'Mystery',
    'Sci-Fi',
    'Thriller',
  ];

  List<Title> call({
    required List<Title> titles,
    required String query,
    required String genre,
  }) {
    final normalizedQuery = query.trim().toLowerCase();

    return titles.where((item) {
      final matchesQuery =
          normalizedQuery.isEmpty ||
          item.title.toLowerCase().contains(normalizedQuery) ||
          item.genres.any(
            (itemGenre) => itemGenre.toLowerCase().contains(normalizedQuery),
          );

      final matchesGenre = genre == allGenre || item.genres.contains(genre);

      return matchesQuery && matchesGenre;
    }).toList();
  }
}
