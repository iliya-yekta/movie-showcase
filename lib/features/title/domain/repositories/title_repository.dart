import 'package:movie_showcase/features/title/domain/entities/title.dart';

/// Layer: Domain (Repository contract)
/// Purpose: Single-title lookup API used by [GetTitleByUidUseCase] for Details.
abstract interface class TitleRepository {
  /// Returns the title with [uid], or `null` if no title matches.
  Future<Title?> getByUid(String uid);
}
