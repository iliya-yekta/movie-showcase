import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/features/collections/data/datasources/remote_collection_data_source.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/entities/pending_sync_operation.dart';

import '../../../helpers/fake_dio_adapter.dart';

PendingSyncOperation _operation({
  PendingOperation operation = PendingOperation.add,
  String titleUid = 't01',
}) {
  return PendingSyncOperation(
    id: 1,
    accountId: 'local-guest',
    kind: CollectionKind.favorite,
    operation: operation,
    titleUid: titleUid,
    titleJson: '{"uid":"$titleUid"}',
    createdAt: 1000,
  );
}

void main() {
  test('add POSTs when no remote row exists', () async {
    final adapter = FakeDioAdapter(
      handler: (options) async => options.method == 'GET'
          ? FakeDioAdapter.jsonResponse(const <dynamic>[])
          : FakeDioAdapter.jsonResponse({'id': 'row-1'}),
    );
    final datasource = RemoteCollectionDataSource(
      dio: Dio()..httpClientAdapter = adapter,
      baseUrlProvider: () => 'https://demo.mockapi.io',
    );

    await datasource.push(_operation());

    expect(adapter.requests.map((r) => r.method), ['GET', 'POST']);
    expect(adapter.requests.last.path, 'https://demo.mockapi.io/favorites');
    expect(adapter.requests.last.data['titleUid'], 't01');
  });

  test('add PATCHes existing remote row to stay idempotent on retry', () async {
    final adapter = FakeDioAdapter(
      handler: (options) async => options.method == 'GET'
          ? FakeDioAdapter.jsonResponse([
              {'id': 'row-1', 'accountId': 'local-guest', 'titleUid': 't01'},
            ])
          : FakeDioAdapter.jsonResponse({'id': 'row-1'}),
    );
    final datasource = RemoteCollectionDataSource(
      dio: Dio()..httpClientAdapter = adapter,
      baseUrlProvider: () => 'https://demo.mockapi.io',
    );

    await datasource.push(_operation());

    expect(adapter.requests.map((r) => r.method), ['GET', 'PATCH']);
    expect(
      adapter.requests.last.path,
      'https://demo.mockapi.io/favorites/row-1',
    );
  });

  test('remove DELETEs matching remote rows', () async {
    final adapter = FakeDioAdapter(
      handler: (options) async => options.method == 'GET'
          ? FakeDioAdapter.jsonResponse([
              {'id': 'row-1', 'accountId': 'local-guest', 'titleUid': 't01'},
            ])
          : FakeDioAdapter.jsonResponse({}),
    );
    final datasource = RemoteCollectionDataSource(
      dio: Dio()..httpClientAdapter = adapter,
      baseUrlProvider: () => 'https://demo.mockapi.io',
    );

    await datasource.push(_operation(operation: PendingOperation.remove));

    expect(adapter.requests.map((r) => r.method), ['GET', 'DELETE']);
    expect(
      adapter.requests.last.path,
      'https://demo.mockapi.io/favorites/row-1',
    );
  });

  test('unconfigured base URL throws NetworkFailure', () async {
    final datasource = RemoteCollectionDataSource(
      dio: Dio()..httpClientAdapter = FakeDioAdapter(),
      baseUrlProvider: () => '',
    );

    await expectLater(
      datasource.push(_operation()),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
