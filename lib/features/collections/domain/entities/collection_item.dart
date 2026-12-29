/// Layer: Domain (Entity)
/// Purpose: One user-saved Favorite or Watchlist entry with its local title
/// snapshot, so saved lists remain readable offline without a local catalog DB.
library;

import 'package:movie_showcase/features/title/domain/entities/title.dart';

class CollectionItem {
  const CollectionItem({required this.uid, this.title});

  /// Stable title ID shared with mockapi.io.
  final String uid;

  /// Non-sensitive snapshot captured when the user saved this title.
  ///
  /// `null` only for legacy rows saved before snapshots were introduced; the UI
  /// shows a friendly placeholder for those until they are saved again.
  final Title? title;
}
