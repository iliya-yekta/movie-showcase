import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/features/catalog/data/datasources/title_data_source.dart';
import 'package:movie_showcase/features/catalog/data/models/title_model.dart';
import 'package:movie_showcase/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:movie_showcase/features/catalog/domain/entities/title.dart';

/// In-memory fake implementing the DataSource contract.
///
/// It uses NO Flutter asset bundle, JSON file, or Dio client — proving the
/// repository (and Clean Architecture) works with any data source.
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

TitleModel _model(String uid, String name, {String type = 'movie'}) {
  return TitleModel(
    uid: uid,
    title: name,
    type: type,
    year: 2025,
    releaseDate: '2025-01-01',
    rating: 8.0,
    voteCount: 100,
  );
}

void main() {
  final sampleModels = [
    _model('t01', 'Alpha'),
    _model('t02', 'Beta', type: 'series'),
  ];

  test(
    'getTitles returns Domain entities from whatever data source is plugged in',
    () async {
      final repository = CatalogRepositoryImpl(
        dataSource: _FakeTitleDataSource(sampleModels),
      );

      final titles = await repository.getTitles();
      expect(titles, hasLength(2));
      expect(titles, everyElement(isA<Title>()));
      expect(titles.map((t) => t.uid), ['t01', 't02']);
    },
  );

  test('getByUid finds a matching title or returns null', () async {
    final repository = CatalogRepositoryImpl(
      dataSource: _FakeTitleDataSource(sampleModels),
    );

    expect((await repository.getByUid('t02'))?.title, 'Beta');
    expect(await repository.getByUid('missing'), isNull);
  });

  test('unexpected data source exceptions become ParsingFailure', () async {
    final repository = CatalogRepositoryImpl(
      dataSource: _FakeTitleDataSource(
        const [],
        errorToThrow: StateError('unexpected parser crash'),
      ),
      logger: AppLogger(debugMode: false),
    );

    expect(repository.getTitles(), throwsA(isA<ParsingFailure>()));
  });

  test('existing AppFailure from data source is rethrown unchanged', () async {
    // Simulates a future remote API data source throwing NetworkFailure.
    final repository = CatalogRepositoryImpl(
      dataSource: _FakeTitleDataSource(
        const [],
        errorToThrow: const NetworkFailure('Offline', endpoint: '/titles'),
      ),
    );

    expect(repository.getTitles(), throwsA(isA<NetworkFailure>()));
  });
}
