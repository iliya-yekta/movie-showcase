import 'package:movie_showcase/features/title/data/models/title_model.dart';

/// Minimal valid [TitleModel] used across repository/provider/widget tests.
TitleModel testTitleModel({
  String uid = 't01',
  String title = 'The Last Horizon',
  String type = 'movie',
  int year = 2025,
  double rating = 8.7,
}) {
  return TitleModel(
    uid: uid,
    title: title,
    type: type,
    year: year,
    releaseDate: '2025-03-14',
    rating: rating,
    voteCount: 1240,
    runtime: 132,
    genres: const ['Sci-Fi'],
    tagline: 'Beyond the edge',
    overview: 'A crew crosses the last known horizon.',
    poster: 'assets/posters/t01.png',
    backdrop: 'assets/backdrops/t01.png',
    cast: const ['Mara Vance'],
    creator: 'Ari Ellison',
    maturity: 'PG-13',
    isPopular: true,
    isRecommended: true,
  );
}
