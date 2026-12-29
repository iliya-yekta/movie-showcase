/// Layer: Data (DataSource implementation — mockapi.io via Dio)
/// Purpose: Mirrors queued local Favorite/Watchlist add/remove operations to
/// mockapi.io `favorites` / `watchlist` resources idempotently.
library;

import 'package:dio/dio.dart';

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/core/network/dio_failure_mapper.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/entities/pending_sync_operation.dart';

/// Remote mirror for user-saved collections.
///
/// Lookups filter by `(accountId, titleUid)` before POST/PATCH/DELETE so
/// retrying an operation after a dropped response never creates duplicates.
class RemoteCollectionDataSource {
  RemoteCollectionDataSource({
    required this._dio,
    required this._baseUrlProvider,
    this._logger,
  });

  final Dio _dio;
  final String Function() _baseUrlProvider;
  final AppLogger? _logger;

  String _resourceFor(CollectionKind kind) => switch (kind) {
    CollectionKind.favorite => 'favorites',
    CollectionKind.watchlist => 'watchlist',
  };

  Future<void> push(PendingSyncOperation operation) async {
    final baseUrl = _baseUrlProvider().trim();
    if (baseUrl.isEmpty) {
      Error.throwWithStackTrace(
        const NetworkFailure('Could not reach the server'),
        StackTrace.current,
      );
    }

    final endpoint = '$baseUrl/${_resourceFor(operation.kind)}';
    try {
      final existing = await _findRows(endpoint, operation);

      switch (operation.operation) {
        case PendingOperation.add:
          final body = {
            'accountId': operation.accountId,
            'titleUid': operation.titleUid,
            'titleJson': operation.titleJson,
          };
          if (existing.isEmpty) {
            await _dio.post<Map<String, dynamic>>(endpoint, data: body);
          } else {
            // Update the existing remote row instead of inserting a duplicate.
            await _dio.patch<Map<String, dynamic>>(
              '$endpoint/${existing.first['id']}',
              data: body,
            );
          }
        case PendingOperation.remove:
          for (final row in existing) {
            await _dio.delete<Map<String, dynamic>>('$endpoint/${row['id']}');
          }
      }
    } on AppFailure {
      rethrow;
    } on DioException catch (error, stackTrace) {
      final failure = mapDioFailure(error, endpoint: endpoint);
      _logger?.error(
        'Remote collection sync failed',
        error,
        stackTrace,
        context: {
          'endpoint': endpoint,
          'operation': operation.operation.name,
          'failure': failure.runtimeType.toString(),
        },
      );
      Error.throwWithStackTrace(failure, stackTrace);
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'Remote collection sync failed unexpectedly',
        error,
        stackTrace,
        context: {'endpoint': endpoint},
      );
      Error.throwWithStackTrace(
        ServerFailure('Could not sync saved titles', endpoint: endpoint),
        stackTrace,
      );
    }
  }

  /// Finds remote rows matching this account + title UID.
  Future<List<Map<String, dynamic>>> _findRows(
    String endpoint,
    PendingSyncOperation operation,
  ) async {
    final queryParameters = {
      'accountId': operation.accountId,
      'titleUid': operation.titleUid,
    };
    final response = await _dio.get<List<dynamic>>(
      endpoint,
      queryParameters: queryParameters,
    );
    return [
      for (final item in response.data ?? const <dynamic>[])
        Map<String, dynamic>.from(item as Map),
    ];
  }
}
