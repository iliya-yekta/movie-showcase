/// Layer: Domain (Use case)
/// Purpose: Reads the saved title IDs for one [CollectionKind] from local SQLite.
library;

import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';

class GetCollectionIdsUseCase {
  const GetCollectionIdsUseCase(this._repository);

  final CollectionRepository _repository;

  Future<Set<String>> call(CollectionKind kind) => _repository.getIds(kind);
}
