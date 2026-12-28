/// Layer: Data (Repository implementation)
/// Purpose: Implements the Domain [CatalogRepository] contract using a
/// [TitleDataSource] (currently local JSON, later mockapi.io via Dio).
///
/// Because `TitleModel extends Title`, every `TitleModel` returned by the data
/// source already satisfies the `List<Title>` return type — no mapping boilerplate.
library;

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/features/catalog/data/datasources/title_data_source.dart';
import 'package:movie_showcase/features/catalog/domain/entities/title.dart';
import 'package:movie_showcase/features/catalog/domain/repositories/catalog_repository.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl({required this._dataSource, this._logger});

  final TitleDataSource _dataSource;
  final AppLogger? _logger;

  @override
  Future<List<Title>> getTitles() async {
    try {
      return await _dataSource.loadTitles();
    } on AppFailure {
      // Already a clean domain/core failure — pass it through unchanged.
      rethrow;
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'CatalogRepository.getTitles failed unexpectedly',
        error,
        stackTrace,
      );
      Error.throwWithStackTrace(
        const ParsingFailure('Could not load catalog titles'),
        stackTrace,
      );
    }
  }

  @override
  Future<Title?> getByUid(String uid) async {
    final titles = await getTitles();
    for (final title in titles) {
      if (title.uid == uid) return title;
    }
    return null;
  }
}
