/// Layer: Domain (Use case)
/// Purpose: Toggles one title in a local collection and returns the new state.
library;

import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/repositories/collection_repository.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';

class ToggleCollectionItemUseCase {
  const ToggleCollectionItemUseCase(this._repository);

  final CollectionRepository _repository;

  /// Returns `true` when [title] is now saved, `false` when removed.
  Future<bool> call(CollectionKind kind, Title title) =>
      _repository.toggle(kind, title);
}
