/// Layer: Domain (Use case)
/// Purpose: Reads saved items (with offline title snapshots) for one collection.
library;

import 'package:movie_showcase/features/collections/domain/entities/collection_item.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';

class GetCollectionItemsUseCase {
  const GetCollectionItemsUseCase(this._repository);

  final CollectionRepository _repository;

  Future<List<CollectionItem>> call(CollectionKind kind) =>
      _repository.getItems(kind);
}
