import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/features/title/data/datasources/remote_api_title_data_source.dart';

import '../../../helpers/fake_dio_adapter.dart';

void main() {
  test('loads and parses TitleModel list from /titles', () async {
    final adapter = FakeDioAdapter(
      handler: (_) => FakeDioAdapter.jsonResponse([
        {
          'uid': 't01',
          'title': 'The Last Horizon',
          'type': 'movie',
          'year': 2025,
          'releaseDate': '2025-03-14',
          'rating': 8.7,
          'voteCount': 1240,
          'genres': ['Sci-Fi'],
        },
      ]),
    );
    final datasource = RemoteApiTitleDataSource(
      dio: Dio()..httpClientAdapter = adapter,
      baseUrlProvider: () => 'https://demo.mockapi.io',
    );

    final titles = await datasource.loadTitles();

    expect(titles, hasLength(1));
    expect(titles.first.uid, 't01');
    expect(titles.first.title, 'The Last Horizon');
    expect(adapter.requests.single.path, 'https://demo.mockapi.io/titles');
  });

  test(
    'unconfigured base URL throws NetworkFailure without making a request',
    () async {
      final adapter = FakeDioAdapter();
      final datasource = RemoteApiTitleDataSource(
        dio: Dio()..httpClientAdapter = adapter,
        baseUrlProvider: () => '',
      );

      await expectLater(
        datasource.loadTitles(),
        throwsA(isA<NetworkFailure>()),
      );
      expect(adapter.requests, isEmpty);
    },
  );

  test('HTTP 500 maps to ServerFailure with status code', () async {
    final datasource = RemoteApiTitleDataSource(
      dio: Dio()
        ..httpClientAdapter = FakeDioAdapter(
          handler: (_) =>
              FakeDioAdapter.jsonResponse({'message': 'boom'}, statusCode: 500),
        ),
      baseUrlProvider: () => 'https://demo.mockapi.io',
    );

    await expectLater(
      datasource.loadTitles(),
      throwsA(
        isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 500),
      ),
    );
  });

  test('connection timeout maps to NetworkFailure', () async {
    final datasource = RemoteApiTitleDataSource(
      dio: Dio()
        ..httpClientAdapter = FakeDioAdapter(
          handler: (options) => throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionTimeout,
          ),
        ),
      baseUrlProvider: () => 'https://demo.mockapi.io',
    );

    await expectLater(datasource.loadTitles(), throwsA(isA<NetworkFailure>()));
  });

  test('malformed title JSON maps to ParsingFailure', () async {
    final datasource = RemoteApiTitleDataSource(
      dio: Dio()
        ..httpClientAdapter = FakeDioAdapter(
          handler: (_) => FakeDioAdapter.jsonResponse([
            {'unexpected': 'shape'},
          ]),
        ),
      baseUrlProvider: () => 'https://demo.mockapi.io',
    );

    await expectLater(datasource.loadTitles(), throwsA(isA<ParsingFailure>()));
  });
}
