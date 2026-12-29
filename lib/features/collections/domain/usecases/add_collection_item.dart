/// Layer: Domain (Use case)
/// Purpose: Saves a title locally and queues its remote mirror; also used by the
/// Undo action to re-add a recently removed title.
library;

import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';

class AddCollectionItemUseCase {
  const AddCollectionItemUseCase(this._repository);

  final CollectionRepository _repository;

  Future<void> call(CollectionKind kind, Title title) =>
      _repository.add(kind, title);
}
