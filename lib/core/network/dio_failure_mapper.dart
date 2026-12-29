/// Layer: Core (Network error mapping)
/// Purpose: Single place that translates Dio exceptions into typed [AppFailure]
/// subclasses shared by every remote datasource (catalog, accounts, collections).
library;

import 'package:dio/dio.dart';

import 'package:movie_showcase/core/error/app_failure.dart';

/// Maps a [DioException] from [endpoint] to a [NetworkFailure] or [ServerFailure].
///
/// Network/timeout/certificate errors mean we could not reach a usable server;
/// `badResponse` means the server answered with an HTTP error (4xx/5xx).
AppFailure mapDioFailure(DioException error, {required String endpoint}) {
  return switch (error.type) {
    DioExceptionType.badResponse => ServerFailure(
      'The server returned an error',
      statusCode: error.response?.statusCode,
      endpoint: endpoint,
    ),
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout ||
    DioExceptionType.connectionError ||
    DioExceptionType.badCertificate ||
    DioExceptionType.cancel ||
    DioExceptionType.unknown => NetworkFailure(
      'Could not reach the server',
      statusCode: error.response?.statusCode,
      endpoint: endpoint,
    ),
  };
}
