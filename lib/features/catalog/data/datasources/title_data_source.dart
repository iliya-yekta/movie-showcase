import 'package:movie_showcase/features/catalog/data/models/title_model.dart';

/// Layer: Data (DataSource contract)
/// Purpose: Defines how raw title models are fetched, without saying WHERE
/// they come from.
///
/// Why this interface matters for your roadmap:
/// Today [LocalJsonTitleDataSource] implements it using bundled JSON. Later, a
/// `RemoteApiTitleDataSource` using Dio + mockapi.io can implement the same
/// interface — and `CatalogRepositoryImpl` and every screen keep working unchanged.
abstract interface class TitleDataSource {
  Future<List<TitleModel>> loadTitles();
}
