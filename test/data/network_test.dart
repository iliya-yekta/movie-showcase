import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_showcase/core/error/app_failure.dart';

class _TestAdapter implements HttpClientAdapter {
  _TestAdapter(this.statusCode);
  final int statusCode;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) async {
    if (statusCode == 200) {
      return ResponseBody.fromString('[{"uid":"t01","title":"Test"}]', 200, headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
    }
    if (statusCode == 500) {
      return ResponseBody.fromString('{"message":"server error"}', 500, headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
    }
    throw DioException(requestOptions: options, type: DioExceptionType.connectionTimeout, error: 'connection timed out');
  }

  @override
  void close({bool force = false}) {}
}

Future<AppFailure> _fetchWithFailure(int statusCode) async {
  final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 5), receiveTimeout: const Duration(seconds: 5)))..httpClientAdapter = _TestAdapter(statusCode);
  try {
    await dio.get('/titles');
    return const ServerFailure('unexpected success');
  } on DioException catch (error) {
    if (error.type == DioExceptionType.connectionTimeout || error.type == DioExceptionType.connectionError) {
      return const NetworkFailure('Could not reach the mock API', endpoint: '/titles');
    }
    final status = error.response?.statusCode;
    return ServerFailure('Mock API returned an HTTP error', statusCode: status, endpoint: '/titles');
  }
}

void main() {
  test('network success returns a JSON response', () async {
    final dio = Dio()..httpClientAdapter = _TestAdapter(200);
    final response = await dio.get('/titles');
    expect(response.statusCode, 200);
    expect(response.data, isA<List<dynamic>>());
  });

  test('HTTP 500 maps to ServerFailure', () async {
    final failure = await _fetchWithFailure(500);
    expect(failure, isA<ServerFailure>());
    expect(failure.message, contains('HTTP error'));
    expect((failure as ServerFailure).statusCode, 500);
  });

  test('connection timeout maps to NetworkFailure', () async {
    final failure = await _fetchWithFailure(408);
    expect(failure, isA<NetworkFailure>());
    expect(failure.message, contains('Could not reach'));
  });
}
