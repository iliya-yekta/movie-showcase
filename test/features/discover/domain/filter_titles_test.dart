import 'package:flutter_test/flutter_test.dart';
import 'package:movie_showcase/features/catalog/domain/entities/title.dart';
import 'package:movie_showcase/features/discover/domain/usecases/filter_titles.dart';

void main() {
  // Pure Domain test: plain `Title` entities, no Freezed, no Flutter widgets,
  // no Riverpod container, no SQLite — runs in milliseconds anywhere.
  const titles = <Title>[
    Title(
      uid: 't01',
      title: 'The Last Horizon',
      type: 'movie',
      year: 2025,
      releaseDate: '2025-03-14',
      rating: 8.7,
      voteCount: 100,
      genres: ['Sci-Fi', 'Adventure'],
    ),
    Title(
      uid: 't02',
      title: 'Neon Harbor',
      type: 'series',
      year: 2024,
      releaseDate: '2024-09-06',
      rating: 8.4,
      voteCount: 80,
      genres: ['Thriller', 'Drama'],
    ),
    Title(
      uid: 't03',
      title: 'Echoes of Titan',
      type: 'movie',
      year: 2023,
      releaseDate: '2023-05-01',
      rating: 7.9,
      voteCount: 50,
      genres: ['Sci-Fi', 'Mystery'],
    ),
  ];

  const filter = FilterTitles();

  group('FilterTitles', () {
    test('empty query with All genre returns every title', () {
      final result = filter(
        titles: titles,
        query: '',
        genre: FilterTitles.allGenre,
      );
      expect(result, hasLength(3));
    });

    test('search matches title case-insensitively', () {
      final result = filter(
        titles: titles,
        query: 'hOrIzOn',
        genre: FilterTitles.allGenre,
      );
      expect(result.map((t) => t.uid), ['t01']);
    });

    test('search also matches genre names (e.g. sci-fi)', () {
      final result = filter(
        titles: titles,
        query: 'sci-fi',
        genre: FilterTitles.allGenre,
      );
      expect(result.map((t) => t.uid), ['t01', 't03']);
    });

    test('query is trimmed before matching', () {
      final result = filter(
        titles: titles,
        query: '   Neon   ',
        genre: FilterTitles.allGenre,
      );
      expect(result.map((t) => t.uid), ['t02']);
    });

    test('genre chip narrows results to that genre', () {
      final result = filter(titles: titles, query: '', genre: 'Sci-Fi');
      expect(result.map((t) => t.uid), ['t01', 't03']);
    });

    test('query and genre chip combine with AND logic', () {
      final result = filter(titles: titles, query: 'Echoes', genre: 'Sci-Fi');
      expect(result.map((t) => t.uid), ['t03']);

      final none = filter(titles: titles, query: 'Neon', genre: 'Sci-Fi');
      expect(none, isEmpty);
    });

    test('no match returns an empty list without mutating input', () {
      final copy = List<Title>.from(titles);
      final result = filter(
        titles: titles,
        query: 'zzzz-not-found',
        genre: FilterTitles.allGenre,
      );

      expect(result, isEmpty);
      expect(titles, copy);
    });
  });
}
