import 'dart:convert';

import 'package:dio/dio.dart';

/// In-memory Dio [HttpClientAdapter] for remote datasource tests.
///
/// Records requests so tests can assert method, path, query, and body without
/// ever touching the network.
class FakeDioAdapter implements HttpClientAdapter {
  FakeDioAdapter({this.handler});

  /// Custom responder; by default returns an empty JSON list with 200.
  final Future<ResponseBody> Function(RequestOptions options)? handler;

  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (handler != null) return handler!(options);
    return jsonResponse(const <dynamic>[]);
  }

  @override
  void close({bool force = false}) {}

  static Future<ResponseBody> jsonResponse(
    Object data, {
    int statusCode = 200,
  }) async {
    return ResponseBody.fromString(
      jsonEncode(data),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}
