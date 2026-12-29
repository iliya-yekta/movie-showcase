import 'package:movie_showcase/features/title/data/models/title_model.dart';

/// Layer: Data (DataSource contract)
/// Purpose: Defines how raw title models are fetched from the remote API,
/// without saying which feature consumes them.
///
/// Both the catalog list repository (`features/catalog`) and the single-title
/// repository (`features/title`) share this one remote source.
abstract interface class TitleDataSource {
  Future<List<TitleModel>> loadTitles();
}
