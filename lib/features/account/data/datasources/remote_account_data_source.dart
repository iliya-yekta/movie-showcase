/// Layer: Data (DataSource implementation — mockapi.io via Dio)
/// Purpose: Reads and creates accounts in the remote mockapi.io `accounts`
/// resource. Accounts are remote-only; passwords are never stored on device.
library;

import 'package:dio/dio.dart';

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/core/network/dio_failure_mapper.dart';
import 'package:movie_showcase/features/account/data/models/account_model.dart';

class RemoteAccountDataSource {
  RemoteAccountDataSource({
    required this._dio,
    required this._baseUrlProvider,
    this._logger,
  });

  final Dio _dio;
  final String Function() _baseUrlProvider;
  final AppLogger? _logger;

  String get _endpoint {
    final baseUrl = _baseUrlProvider().trim();
    if (baseUrl.isEmpty) {
      Error.throwWithStackTrace(
        const NetworkFailure('Could not reach the server'),
        StackTrace.current,
      );
    }
    return '$baseUrl/accounts';
  }

  /// Finds one account by email, or returns `null` if none exists.
  Future<AccountModel?> findByEmail(String email) async {
    final endpoint = _endpoint;
    try {
      final response = await _dio.get<List<dynamic>>(
        endpoint,
        queryParameters: {'email': email},
      );
      final rows = response.data ?? const <dynamic>[];
      if (rows.isEmpty) return null;
      return AccountModel.fromJson(
        Map<String, dynamic>.from(rows.first as Map),
      );
    } on AppFailure {
      rethrow;
    } on DioException catch (error, stackTrace) {
      final failure = mapDioFailure(error, endpoint: endpoint);
      _logger?.error(
        'Remote account lookup failed',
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
        'Remote account response could not be parsed',
        error,
        stackTrace,
        context: {'endpoint': endpoint},
      );
      Error.throwWithStackTrace(
        ParsingFailure('Could not read remote accounts', source: endpoint),
        stackTrace,
      );
    }
  }

  /// Creates one account on the remote resource.
  Future<AccountModel> create({
    required String name,
    required String email,
    required String password,
  }) async {
    final endpoint = _endpoint;
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        endpoint,
        data: {
          'name': name,
          'email': email,
          'password': password,
          'favoriteIds': <String>[],
          'watchlistIds': <String>[],
        },
      );
      return AccountModel.fromJson(response.data ?? const <String, dynamic>{});
    } on AppFailure {
      rethrow;
    } on DioException catch (error, stackTrace) {
      final failure = mapDioFailure(error, endpoint: endpoint);
      _logger?.error(
        'Remote account creation failed',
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
        'Remote account creation response could not be parsed',
        error,
        stackTrace,
        context: {'endpoint': endpoint},
      );
      Error.throwWithStackTrace(
        ParsingFailure('Could not create remote account', source: endpoint),
        stackTrace,
      );
    }
  }
}
