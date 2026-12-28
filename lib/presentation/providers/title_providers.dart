import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/title_model.dart';
import 'core_providers.dart';

final catalogProvider = FutureProvider<List<TitleModel>>((ref) async {
  final catalog = await ref.read(titleLocalDataSourceProvider).loadCatalog();
  return catalog.titles;
});

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final selectedGenreProvider = NotifierProvider<SelectedGenreNotifier, String>(SelectedGenreNotifier.new);

class SelectedGenreNotifier extends Notifier<String> {
  @override
  String build() => 'All';

  void set(String value) => state = value;
}

final filteredCatalogProvider = Provider<AsyncValue<List<TitleModel>>>((ref) {
  final catalog = ref.watch(catalogProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final genre = ref.watch(selectedGenreProvider);

  return catalog.whenData((titles) {
    return titles.where((title) {
      final matchesQuery = query.isEmpty || title.title.toLowerCase().contains(query) || title.genres.any((item) => item.toLowerCase().contains(query));
      final matchesGenre = genre == 'All' || title.genres.contains(genre);
      return matchesQuery && matchesGenre;
    }).toList();
  });
});

final titleByUidProvider = Provider.family<TitleModel?, String>((ref, uid) {
  final asyncCatalog = ref.watch(catalogProvider);
  final catalog = asyncCatalog.value;
  if (catalog == null) return null;
  for (final title in catalog) {
    if (title.uid == uid) return title;
  }
  return null;
});
