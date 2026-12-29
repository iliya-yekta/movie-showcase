/// Layer: Domain (Use case)
/// Purpose: Resolves one movie/series by its stable UID for the Details screen.
///
/// Providers call this use case; they never know how the title is fetched.
library;

import 'package:movie_showcase/features/title/domain/entities/title.dart';
import 'package:movie_showcase/features/title/domain/repositories/title_repository.dart';

class GetTitleByUidUseCase {
  const GetTitleByUidUseCase(this._repository);

  final TitleRepository _repository;

  /// Returns the matching [Title], or `null` when the UID is not in the catalog.
  Future<Title?> call(String uid) => _repository.getByUid(uid);
}
