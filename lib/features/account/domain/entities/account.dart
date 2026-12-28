/// Layer: Domain (Entity)
/// Purpose: Represents a local user account stored on this device.
///
/// Note: passwords are dummy/local-only for this showcase app and are never sent
/// to a real server. [favoriteIds] and [watchlistIds] mirror fields present in
/// the seed JSON; live per-user collections are stored in SQLite.
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    this.favoriteIds = const <String>[],
    this.watchlistIds = const <String>[],
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final List<String> favoriteIds;
  final List<String> watchlistIds;
}
