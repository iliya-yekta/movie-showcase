/// Layer: Data (DataSource implementation — mockapi.io via Dio)
/// Purpose: Fetches the title catalog from the configured mockapi.io `/titles`
/// resource. Catalog titles are NEVER written to local SQLite.
library;

import 'package:dio/dio.dart';

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/core/network/dio_failure_mapper.dart';
import 'package:movie_showcase/features/title/data/datasources/title_data_source.dart';
import 'package:movie_showcase/features/title/data/models/title_model.dart';

/// Remote catalog datasource backed by `GET <baseUrl>/titles`.
class RemoteApiTitleDataSource implements TitleDataSource {
  RemoteApiTitleDataSource({
    required this._dio,
    required this._baseUrlProvider,
    this._logger,
  });

  final Dio _dio;
  final String Function() _baseUrlProvider;
  final AppLogger? _logger;

  @override
  Future<List<TitleModel>> loadTitles() async {
    final baseUrl = _baseUrlProvider().trim();
    final endpoint = baseUrl.isEmpty ? '/titles' : '$baseUrl/titles';

    if (baseUrl.isEmpty) {
      _logger?.error(
        'Mock API base URL is not configured',
        const NetworkFailure('Mock API base URL is not configured'),
        StackTrace.current,
        context: {'endpoint': endpoint},
      );
      Error.throwWithStackTrace(
        const NetworkFailure('Could not reach the title catalog'),
        StackTrace.current,
      );
    }

    try {
      final response = await _dio.get<List<dynamic>>(endpoint);
      final rawTitles = response.data ?? const <dynamic>[];
      return [
        for (final item in rawTitles)
          TitleModel.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
    } on AppFailure {
      rethrow;
    } on DioException catch (error, stackTrace) {
      final failure = mapDioFailure(error, endpoint: endpoint);
      _logger?.error(
        'Remote catalog request failed',
        error,
        stackTrace,
        context: {
          'endpoint': endpoint,
          'failure': failure.runtimeType.toString(),
        },
      );
      Error.throwWithStackTrace(failure, stackTrace);
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'Remote catalog response could not be parsed',
        error,
        stackTrace,
        context: {'endpoint': endpoint},
      );
      Error.throwWithStackTrace(
        ParsingFailure('Could not read the title catalog', source: endpoint),
        stackTrace,
      );
    }
  }
}
