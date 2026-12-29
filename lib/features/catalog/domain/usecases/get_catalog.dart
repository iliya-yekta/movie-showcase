/// Layer: Domain (Use case)
/// Purpose: Single entry point for loading the full remote title catalog.
///
/// Providers call this use case instead of talking to a repository directly, so
/// they never know whether titles come from Dio, mockapi.io, or anything else.
library;

import 'package:movie_showcase/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';

class GetCatalogUseCase {
  const GetCatalogUseCase(this._repository);

  final CatalogRepository _repository;

  /// Returns every available movie/series from the remote catalog.
  Future<List<Title>> call() => _repository.getTitles();
}
