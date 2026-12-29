import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/features/account/domain/entities/account.dart';
import 'package:movie_showcase/features/account/domain/repositories/account_repository.dart';
import 'package:movie_showcase/features/account/domain/usecases/register_account.dart';
import 'package:movie_showcase/features/account/domain/usecases/sign_in.dart';

class _FakeAccountRepository implements AccountRepository {
  const _FakeAccountRepository();

  @override
  Future<Account> signIn({required String email, required String password}) =>
      Future.value(
        const Account(
          id: 'acc-1',
          name: 'Viewer',
          email: 'demo@movies.com',
          password: 'demo1234',
        ),
      );

  @override
  Future<Account> register({
    required String name,
    required String email,
    required String password,
  }) => Future.value(
    Account(id: 'acc-2', name: name, email: email, password: password),
  );
}

void main() {
  const repo = _FakeAccountRepository();

  test(
    'SignInUseCase validates empty input before calling the repository',
    () async {
      final useCase = SignInUseCase(repo);

      await expectLater(
        useCase(email: '', password: 'secret'),
        throwsA(isA<AuthenticationFailure>()),
      );
      expect(
        (await useCase(email: 'demo@movies.com', password: 'secret')).id,
        'acc-1',
      );
    },
  );

  test(
    'RegisterAccountUseCase validates name, email, and password length',
    () async {
      final useCase = RegisterAccountUseCase(repo);

      await expectLater(
        useCase(name: '', email: 'a@b.com', password: 'secret1'),
        throwsA(isA<AuthenticationFailure>()),
      );
      await expectLater(
        useCase(name: 'Viewer', email: 'invalid', password: 'secret1'),
        throwsA(isA<AuthenticationFailure>()),
      );
      await expectLater(
        useCase(name: 'Viewer', email: 'a@b.com', password: '123'),
        throwsA(isA<AuthenticationFailure>()),
      );

      final created = await useCase(
        name: 'Viewer',
        email: 'a@b.com',
        password: 'secret1',
      );
      expect(created.name, 'Viewer');
    },
  );
}
