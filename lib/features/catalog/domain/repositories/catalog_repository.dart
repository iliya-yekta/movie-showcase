import 'package:movie_showcase/features/title/domain/entities/title.dart';

/// Layer: Domain (Repository contract)
/// Purpose: The remote catalog API that [GetCatalogUseCase] calls.
///
/// Returns Domain entities (`Title`), never `TitleModel` or raw JSON, and says
/// nothing about HTTP or JSON. The concrete implementation lives in
/// `data/repositories/remote_catalog_repository.dart`.
abstract interface class CatalogRepository {
  /// Returns all available movies and series from mockapi.io.
  Future<List<Title>> getTitles();
}
