/// Layer: Presentation (State & Dependency Injection providers)
/// Purpose: Provides the shared remote movie/series catalog to any screen that
/// needs the full list (Home, Discover).
///
/// Dependency rule: providers in this file ARE the wiring point — they are the
/// only presentation files allowed to name concrete `data/` implementations.
/// Pages call use cases through providers and never touch Dio or repositories.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/features/catalog/data/repositories/remote_catalog_repository.dart';
import 'package:movie_showcase/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:movie_showcase/features/catalog/domain/usecases/get_catalog.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';
import 'package:movie_showcase/features/title/presentation/providers/title_providers.dart';

/// Exposes the Domain interface type, NOT the implementation class — callers
/// depend on the abstraction and tests can override it with a fake repository.
final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return RemoteCatalogRepository(
    dataSource: ref.watch(titleDataSourceProvider),
    logger: ref.watch(appLoggerProvider),
  );
});

/// Use case that loads the full catalog (provider → use case → repository).
final getCatalogUseCaseProvider = Provider<GetCatalogUseCase>((ref) {
  return GetCatalogUseCase(ref.watch(catalogRepositoryProvider));
});

/// Loads all titles from mockapi.io and caches them while watched by the UI.
///
/// Discovery and search require an internet connection; there is no local
/// catalog database. When offline, screens show a friendly offline message
/// instead of raw errors.
final catalogProvider = FutureProvider<List<Title>>((ref) {
  return ref.watch(getCatalogUseCaseProvider).call();
});
