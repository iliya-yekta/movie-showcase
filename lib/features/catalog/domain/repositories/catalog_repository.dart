import 'package:movie_showcase/features/catalog/domain/entities/title.dart';

/// Layer: Domain (Repository contract)
/// Purpose: The catalog API that the rest of the app (via Riverpod providers) talks to.
///
/// Notice it returns Domain entities (`Title`), never `TitleModel` or raw JSON,
/// and says nothing about SQL, HTTP, or JSON files. The concrete implementation
/// lives in `data/repositories/catalog_repository_impl.dart`.
abstract interface class CatalogRepository {
  /// Returns all available movies and series.
  Future<List<Title>> getTitles();

  /// Finds one title by its [uid], or returns `null` if no title matches.
  Future<Title?> getByUid(String uid);
}
