/// Layer: Presentation (State & Dependency Injection providers)
/// Purpose: Provides the shared movie/series catalog to any screen that needs it
/// (Home, Discover, Details, Favorites, Watchlist).
///
/// Dependency rule: providers in this file ARE the wiring point — they are the
/// only presentation files allowed to name concrete `data/` implementations.
/// Pages and widgets import only `catalogRepositoryProvider` / `catalogProvider`
/// and Domain types, never `CatalogRepositoryImpl` or `LocalJsonTitleDataSource`.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/features/catalog/data/datasources/local_json_title_data_source.dart';
import 'package:movie_showcase/features/catalog/data/datasources/title_data_source.dart';
import 'package:movie_showcase/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:movie_showcase/features/catalog/domain/entities/title.dart';
import 'package:movie_showcase/features/catalog/domain/repositories/catalog_repository.dart';

/// Chooses which [TitleDataSource] feeds the app.
///
/// Today it returns bundled local JSON. Later, switching this provider based on
/// the saved catalog-source setting (local vs mockapi.io remote) automatically
/// refreshes every provider and screen that watches [catalogProvider] below.
final titleDataSourceProvider = Provider<TitleDataSource>((ref) {
  return LocalJsonTitleDataSource(logger: ref.watch(appLoggerProvider));
});

/// Exposes the Domain interface type, NOT the implementation class — callers
/// depend on the abstraction and tests can override it with a fake repository.
final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepositoryImpl(
    dataSource: ref.watch(titleDataSourceProvider),
    logger: ref.watch(appLoggerProvider),
  );
});

/// Loads all titles once and caches them while watched by the UI.
///
/// Uses `ref.watch` (not `ref.read`) on [catalogRepositoryProvider] so that if
/// the repository/data source changes (for example, switching local → remote
/// API in Settings), the catalog re-fetches automatically.
final catalogProvider = FutureProvider<List<Title>>((ref) {
  return ref.watch(catalogRepositoryProvider).getTitles();
});
