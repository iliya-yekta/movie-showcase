import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:movie_showcase/features/discover/presentation/providers/discover_providers.dart';
import 'package:movie_showcase/features/title/data/datasources/title_data_source.dart';
import 'package:movie_showcase/features/title/data/models/title_model.dart';
import 'package:movie_showcase/features/title/presentation/providers/title_providers.dart';

class _StaticTitleDataSource implements TitleDataSource {
  const _StaticTitleDataSource(this.titles);

  final List<TitleModel> titles;

  @override
  Future<List<TitleModel>> loadTitles() async => titles;
}

void main() {
  const fakeModels = [
    TitleModel(
      uid: 't01',
      title: 'Space Odyssey Nine',
      type: 'movie',
      year: 2025,
      releaseDate: '2025-01-01',
      rating: 8.5,
      voteCount: 120,
      genres: ['Sci-Fi'],
      isPopular: true,
    ),
    TitleModel(
      uid: 't02',
      title: 'Harbor Nights',
      type: 'series',
      year: 2024,
      releaseDate: '2024-06-01',
      rating: 8.1,
      voteCount: 80,
      genres: ['Drama'],
    ),
  ];

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        // Overrides at the DataSource boundary — repositories, use cases,
        // catalog/title providers, and discover filters all run their REAL code.
        titleDataSourceProvider.overrideWithValue(
          const _StaticTitleDataSource(fakeModels),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  test('catalogProvider exposes repository titles to presentation', () async {
    final titles = await container.read(catalogProvider.future);
    expect(titles, hasLength(2));
    expect(titles.first.title, 'Space Odyssey Nine');
  });

  test(
    'titleByUidProvider resolves one title through GetTitleByUidUseCase',
    () async {
      expect(
        (await container.read(titleByUidProvider('t02').future))?.title,
        'Harbor Nights',
      );
      expect(
        await container.read(titleByUidProvider('missing').future),
        isNull,
      );
    },
  );

  test('filteredCatalogProvider reacts to search and genre changes', () async {
    // Keep providers alive while mutating related state.
    final sub = container.listen(filteredCatalogProvider, (_, _) {});
    addTearDown(sub.close);

    expect((await container.read(catalogProvider.future)), hasLength(2));

    container.read(searchQueryProvider.notifier).set('harbor');
    final byQuery = container.read(filteredCatalogProvider).value!;
    expect(byQuery.map((t) => t.uid), ['t02']);

    // Query is still 'harbor', so filtering by Sci-Fi finds nothing (AND rule).
    container.read(selectedGenreProvider.notifier).set('Sci-Fi');
    expect(container.read(filteredCatalogProvider).value, isEmpty);

    container.read(searchQueryProvider.notifier).clear();
    final byGenre = container.read(filteredCatalogProvider).value!;
    expect(byGenre.map((t) => t.uid), ['t01']);
  });
}
