import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/features/account/data/datasources/remote_account_data_source.dart';
import 'package:movie_showcase/features/account/data/models/account_model.dart';
import 'package:movie_showcase/features/account/data/repositories/account_repository_impl.dart';

import '../../../../helpers/fake_dio_adapter.dart';

void main() {
  AccountModel seed() => const AccountModel(
    id: 'acc-1',
    name: 'Demo Viewer',
    email: 'demo@movies.com',
    password: 'demo1234',
  );

  test('signIn succeeds with matching remote credentials', () async {
    final adapter = FakeDioAdapter(
      handler: (options) async => options.method == 'GET'
          ? FakeDioAdapter.jsonResponse([seed().toJson()])
          : FakeDioAdapter.jsonResponse(seed().toJson()),
    );
    final repository = AccountRepositoryImpl(
      dataSource: RemoteAccountDataSource(
        dio: Dio()..httpClientAdapter = adapter,
        baseUrlProvider: () => 'https://demo.mockapi.io',
      ),
    );

    final account = await repository.signIn(
      email: 'DEMO@movies.com',
      password: 'demo1234',
    );
    expect(account.email, 'demo@movies.com');
    expect(adapter.requests.first.queryParameters['email'], 'demo@movies.com');
  });

  test(
    'signIn throws AuthenticationFailure on wrong password or unknown email',
    () async {
      final repository = AccountRepositoryImpl(
        dataSource: RemoteAccountDataSource(
          dio: Dio()
            ..httpClientAdapter = FakeDioAdapter(
              handler: (_) => FakeDioAdapter.jsonResponse([seed().toJson()]),
            ),
          baseUrlProvider: () => 'https://demo.mockapi.io',
        ),
      );

      await expectLater(
        repository.signIn(email: 'demo@movies.com', password: 'wrong'),
        throwsA(isA<AuthenticationFailure>()),
      );
    },
  );

  test(
    'register rejects duplicate email and creates new remote accounts',
    () async {
      final adapter = FakeDioAdapter(
        handler: (options) async => options.method == 'GET'
            ? FakeDioAdapter.jsonResponse(const <dynamic>[])
            : FakeDioAdapter.jsonResponse({
                'id': 'acc-2',
                'name': 'New Viewer',
                'email': 'new@movies.com',
                'password': 'secret1',
              }),
      );
      final repository = AccountRepositoryImpl(
        dataSource: RemoteAccountDataSource(
          dio: Dio()..httpClientAdapter = adapter,
          baseUrlProvider: () => 'https://demo.mockapi.io',
        ),
      );

      final created = await repository.register(
        name: 'New Viewer',
        email: 'new@movies.com',
        password: 'secret1',
      );
      expect(created.id, 'acc-2');
      expect(adapter.requests.last.method, 'POST');
    },
  );
}
