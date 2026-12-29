/// Layer: Domain (Use case)
/// Purpose: Removes a saved title locally and queues the remote deletion.
library;

import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';

class RemoveCollectionItemUseCase {
  const RemoveCollectionItemUseCase(this._repository);

  final CollectionRepository _repository;

  Future<void> call(CollectionKind kind, String titleUid) =>
      _repository.remove(kind, titleUid);
}
