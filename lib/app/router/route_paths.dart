/// Layer: App (Route constants)
/// Purpose: Centralizes every route path and parameter name so screens never
/// hardcode strings like `'/details/${title.uid}'` in multiple files.
abstract final class RoutePaths {
  static const home = '/home';
  static const discover = '/discover';
  static const favorites = '/favorites';
  static const watchlist = '/watchlist';
  static const account = '/account';
  static const settings = '/settings';

  /// Path parameter name for the Details route (`:uid`).
  static const uidParam = 'uid';

  /// Route pattern registered with GoRouter.
  static const detailsPattern = '/details/:uid';

  /// Builds a concrete details URL to push or navigate to, e.g. `/details/t01`.
  static String details(String uid) => '/details/$uid';
}
