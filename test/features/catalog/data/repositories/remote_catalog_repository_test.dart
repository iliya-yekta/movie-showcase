import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/features/catalog/data/repositories/remote_catalog_repository.dart';
import 'package:movie_showcase/features/title/data/datasources/title_data_source.dart';
import 'package:movie_showcase/features/title/data/models/title_model.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';

import '../../../../helpers/test_data.dart';

class _FakeTitleDataSource implements TitleDataSource {
  _FakeTitleDataSource(this._titles, {this.errorToThrow});

  final List<TitleModel> _titles;
  final Object? errorToThrow;

  @override
  Future<List<TitleModel>> loadTitles() async {
    final error = errorToThrow;
    if (error != null) throw error;
    return _titles;
  }
}

void main() {
  test(
    'getTitles returns Domain entities from the remote data source',
    () async {
      final repository = RemoteCatalogRepository(
        dataSource: _FakeTitleDataSource([
          testTitleModel(uid: 't01', title: 'Alpha'),
          testTitleModel(uid: 't02', title: 'Beta', type: 'series'),
        ]),
      );

      final titles = await repository.getTitles();
      expect(titles, everyElement(isA<Title>()));
      expect(titles.map((t) => t.uid), ['t01', 't02']);
    },
  );

  test('unexpected data source exceptions become ParsingFailure via RepositoryMixin', () async {
    final repository = RemoteCatalogRepository(
      dataSource: _FakeTitleDataSource(
        const [],
        errorToThrow: StateError('unexpected parser crash'),
      ),
      logger: AppLogger(debugMode: false),
    );

    await expectLater(repository.getTitles(), throwsA(isA<ParsingFailure>()));
  });

  test('existing AppFailure from data source is rethrown unchanged', () async {
    final repository = RemoteCatalogRepository(
      dataSource: _FakeTitleDataSource(
        const [],
        errorToThrow: const NetworkFailure('Offline', endpoint: '/titles'),
      ),
    );

    await expectLater(repository.getTitles(), throwsA(isA<NetworkFailure>()));
  });
}
