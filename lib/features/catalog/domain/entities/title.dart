/// Layer: Domain (Entity)
/// Purpose: Pure-Dart representation of a movie or series in our app.
///
/// Domain rules:
/// - No Flutter widgets, JSON keys, SQLite, or HTTP code belongs in this file.
/// - JSON serialization lives in `data/models/title_model.dart`, which extends
///   this class — so a `TitleModel` can be used anywhere a `Title` is expected.
class Title {
  const Title({
    required this.uid,
    required this.title,
    required this.type,
    required this.year,
    required this.releaseDate,
    required this.rating,
    required this.voteCount,
    this.runtime,
    this.seasons,
    this.genres = const <String>[],
    this.tagline = '',
    this.overview = '',
    this.poster = '',
    this.backdrop = '',
    this.cast = const <String>[],
    this.creator = '',
    this.maturity = 'Not Rated',
    this.isPopular = false,
    this.isRecommended = false,
  });

  /// Unique identifier shared by JSON, mockapi.io, and SQLite rows (e.g. `t01`).
  final String uid;
  final String title;

  /// Raw type from data: `'movie'` or `'series'`. Prefer [isSeries] in logic.
  final String type;
  final int year;
  final String releaseDate;
  final double rating;
  final int voteCount;

  /// Movie length in minutes (null for series).
  final int? runtime;

  /// Number of seasons (null for movies).
  final int? seasons;

  final List<String> genres;
  final String tagline;
  final String overview;

  /// Local asset path of the poster image (e.g. `assets/posters/t01.png`).
  final String poster;

  /// Local asset path of the wide backdrop image.
  final String backdrop;

  final List<String> cast;
  final String creator;
  final String maturity;
  final bool isPopular;
  final bool isRecommended;

  /// Business rule: whether this entry is a TV series rather than a movie.
  bool get isSeries => type == 'series';

  /// Consistent badge label used by cards and the details header.
  String get kindLabel => isSeries ? 'SERIES' : 'MOVIE';

  /// Label for the person responsible for the title.
  String get creatorRoleLabel => isSeries ? 'Creator' : 'Director';
}
