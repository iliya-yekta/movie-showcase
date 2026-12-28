/// Layer: Data (DataSource implementation — local JSON)
/// Purpose: Reads `assets/data/dummy_data.json` from the app bundle and converts
/// its `titles` array into `TitleModel` objects.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:movie_showcase/core/constants/asset_paths.dart';
import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/features/catalog/data/datasources/title_data_source.dart';
import 'package:movie_showcase/features/catalog/data/models/title_model.dart';

class LocalJsonTitleDataSource implements TitleDataSource {
  /// [bundle] is injectable so tests can supply fake asset contents if needed;
  /// defaults to Flutter's [rootBundle]. [logger] records parse/read failures.
  LocalJsonTitleDataSource({this._bundle, this._logger});

  final AssetBundle? _bundle;
  final AppLogger? _logger;

  @override
  Future<List<TitleModel>> loadTitles() async {
    try {
      final rawJson = await (_bundle ?? rootBundle).loadString(
        AssetPaths.dummyCatalogJson,
      );
      final root = jsonDecode(rawJson) as Map<String, dynamic>;
      final rawTitles = (root['titles'] as List<dynamic>? ?? const <dynamic>[]);

      return [
        for (final item in rawTitles)
          TitleModel.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'Failed to load or parse bundled catalog JSON',
        error,
        stackTrace,
        context: {'asset': AssetPaths.dummyCatalogJson},
      );
      // Preserve the original stack trace so debugging points to the real cause.
      Error.throwWithStackTrace(
        const ParsingFailure(
          'Could not read the bundled catalog JSON',
          source: AssetPaths.dummyCatalogJson,
        ),
        stackTrace,
      );
    }
  }
}
