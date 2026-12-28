import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';

/// Layer: Domain (Repository contract)
/// Purpose: Defines favorite/watchlist operations that presentation code is
/// allowed to call, without exposing SQLite or SQL strings to the UI.
abstract interface class CollectionRepository {
  /// Returns the set of title UIDs currently saved under [kind] for the active user.
  Future<Set<String>> getIds(CollectionKind kind);

  /// Whether [titleUid] is already saved under [kind].
  Future<bool> contains(CollectionKind kind, String titleUid);

  /// Adds [titleUid] to [kind]. Safe to call twice for the same item.
  Future<void> add(CollectionKind kind, String titleUid);

  /// Removes [titleUid] from [kind] (no-op if it wasn't there).
  Future<void> remove(CollectionKind kind, String titleUid);

  /// Adds [titleUid] if missing, removes it if present.
  ///
  /// Returns `true` when the item ends up **added** and `false` when **removed**,
  /// so the UI can show an accurate snackbar message.
  Future<bool> toggle(CollectionKind kind, String titleUid);
}
