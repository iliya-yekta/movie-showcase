/// Layer: Domain (Entity / Value type)
/// Purpose: Identifies which saved-items collection an action targets.
///
/// Favorites and Watchlist share the same rules and storage shape, differing only
/// by kind — so they share one repository instead of duplicated code.
/// Kept as pure Dart: SQL table names live in the data layer and icons/colors in
/// the presentation layer.
enum CollectionKind { favorite, watchlist }

/// Guest profile ID used for saved collections until account sign-in is built.
const localGuestAccountId = 'local-guest';
