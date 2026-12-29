/// Layer: Data (Repository implementation — remote catalog)
/// Purpose: Implements the Domain [CatalogRepository] using [TitleDataSource]
/// (mockapi.io via Dio) with [RepositoryMixin] for uniform guard/logging.
library;

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/core/repositories/repository_mixin.dart';
import 'package:movie_showcase/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:movie_showcase/features/title/data/datasources/title_data_source.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';

class RemoteCatalogRepository
    with RepositoryMixin
    implements CatalogRepository {
  RemoteCatalogRepository({required this._dataSource, this.logger});

  final TitleDataSource _dataSource;

  @override
  final AppLogger? logger;

  @override
  Future<List<Title>> getTitles() => guard(
    'getTitles',
    _dataSource.loadTitles,
    context: {'source': 'mockapi.io'},
    translate: (_, _) => const ParsingFailure('Could not load titles'),
  );
}
