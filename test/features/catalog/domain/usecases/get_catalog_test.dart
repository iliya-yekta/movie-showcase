import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:movie_showcase/features/catalog/domain/usecases/get_catalog.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';

import '../../../../helpers/test_data.dart';

class _FakeCatalogRepository implements CatalogRepository {
  const _FakeCatalogRepository(this.titles);

  final List<Title> titles;

  @override
  Future<List<Title>> getTitles() async => titles;
}

void main() {
  test('GetCatalogUseCase delegates to the CatalogRepository', () async {
    final titles = [testTitleModel(uid: 't01', title: 'Horizon')];
    final useCase = GetCatalogUseCase(_FakeCatalogRepository(titles));

    expect(await useCase(), titles);
  });
}
