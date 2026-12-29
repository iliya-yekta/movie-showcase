/// Layer: Data (Repository implementation — single title)
/// Purpose: Implements [TitleRepository] on top of the remote [TitleDataSource]
/// with [RepositoryMixin] for uniform guard/logging/failure translation.
library;

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/core/repositories/repository_mixin.dart';
import 'package:movie_showcase/features/title/data/datasources/title_data_source.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';
import 'package:movie_showcase/features/title/domain/repositories/title_repository.dart';

class RemoteTitleRepository with RepositoryMixin implements TitleRepository {
  RemoteTitleRepository({required this._dataSource, this.logger});

  final TitleDataSource _dataSource;

  @override
  final AppLogger? logger;

  @override
  Future<Title?> getByUid(String uid) => guard(
    'getByUid',
    () async {
      final titles = await _dataSource.loadTitles();
      for (final title in titles) {
        if (title.uid == uid) return title;
      }
      return null;
    },
    context: {'source': 'mockapi.io', 'uid': uid},
    translate: (_, _) => const ParsingFailure('Could not load this title'),
  );
}
