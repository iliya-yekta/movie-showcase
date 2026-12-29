/// Layer: Presentation (State & Dependency Injection providers)
/// Purpose: Wires the single-title lookup stack (mockapi.io `/titles` data
/// source → repository → use case) for the Details screen.
///
/// This file is the wiring point: it is the only presentation file allowed to
/// name concrete `data/` implementations.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/features/settings/presentation/providers/mock_api_provider.dart';
import 'package:movie_showcase/features/title/data/datasources/remote_api_title_data_source.dart';
import 'package:movie_showcase/features/title/data/datasources/title_data_source.dart';
import 'package:movie_showcase/features/title/data/repositories/remote_title_repository.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';
import 'package:movie_showcase/features/title/domain/repositories/title_repository.dart';
import 'package:movie_showcase/features/title/domain/usecases/get_title_by_uid.dart';

/// Remote [TitleDataSource] reading `/titles` from the configured mockapi.io URL.
final titleDataSourceProvider = Provider<TitleDataSource>((ref) {
  return RemoteApiTitleDataSource(
    dio: ref.watch(dioProvider),
    baseUrlProvider: () => ref.read(mockApiBaseUrlProvider),
    logger: ref.watch(appLoggerProvider),
  );
});

/// Single-title repository exposed as its Domain interface.
final titleRepositoryProvider = Provider<TitleRepository>((ref) {
  return RemoteTitleRepository(
    dataSource: ref.watch(titleDataSourceProvider),
    logger: ref.watch(appLoggerProvider),
  );
});

/// Use case that resolves one title by UID.
final getTitleByUidUseCaseProvider = Provider<GetTitleByUidUseCase>((ref) {
  return GetTitleByUidUseCase(ref.watch(titleRepositoryProvider));
});

/// Loads one title by its [uid] from the remote catalog.
final titleByUidProvider = FutureProvider.family<Title?, String>((ref, uid) {
  return ref.watch(getTitleByUidUseCaseProvider).call(uid);
});
