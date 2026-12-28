/// Layer: Core (Constants)
/// Purpose: Single source of truth for bundled asset paths referenced by code.
///
/// Poster and backdrop paths for individual titles come from `dummy_data.json`
/// (see `Title.poster` and `Title.backdrop`), not from this file.
abstract final class AssetPaths {
  static const appLogo = 'assets/images/logo.png';
  static const dummyCatalogJson = 'assets/data/dummy_data.json';
}
