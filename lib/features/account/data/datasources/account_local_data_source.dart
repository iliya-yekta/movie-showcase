/// Layer: Data (DataSource implementation — seed accounts)
/// Purpose: Reads the `accounts` seed array from `assets/data/dummy_data.json`.
///
/// Why it exists separately from the catalog data source: accounts and titles
/// share one demo JSON file for convenience, but belong to different features.
/// Keeping their data sources separate avoids coupling `catalog` to `account`.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:movie_showcase/core/constants/asset_paths.dart';
import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/features/account/data/models/account_model.dart';

class AccountLocalDataSource {
  AccountLocalDataSource({this._bundle, this._logger});

  final AssetBundle? _bundle;
  final AppLogger? _logger;

  /// Loads the demo seed accounts bundled with the app (for demo login later).
  Future<List<AccountModel>> loadSeedAccounts() async {
    try {
      final rawJson = await (_bundle ?? rootBundle).loadString(
        AssetPaths.dummyCatalogJson,
      );
      final root = jsonDecode(rawJson) as Map<String, dynamic>;
      final rawAccounts =
          (root['accounts'] as List<dynamic>? ?? const <dynamic>[]);

      return [
        for (final item in rawAccounts)
          AccountModel.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'Failed to load or parse seed accounts',
        error,
        stackTrace,
        context: {'asset': AssetPaths.dummyCatalogJson},
      );
      Error.throwWithStackTrace(
        const ParsingFailure(
          'Could not read bundled seed accounts',
          source: AssetPaths.dummyCatalogJson,
        ),
        stackTrace,
      );
    }
  }
}
