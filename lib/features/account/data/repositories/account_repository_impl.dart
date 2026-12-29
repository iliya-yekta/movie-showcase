/// Layer: Data (Repository implementation — remote accounts)
/// Purpose: Implements the Domain [AccountRepository] on top of
/// [RemoteAccountDataSource] with [RepositoryMixin] error handling.
library;

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/core/repositories/repository_mixin.dart';
import 'package:movie_showcase/features/account/data/datasources/remote_account_data_source.dart';
import 'package:movie_showcase/features/account/domain/entities/account.dart';
import 'package:movie_showcase/features/account/domain/repositories/account_repository.dart';

class AccountRepositoryImpl with RepositoryMixin implements AccountRepository {
  AccountRepositoryImpl({required this._dataSource, this.logger});

  final RemoteAccountDataSource _dataSource;

  @override
  final AppLogger? logger;

  @override
  Future<Account> signIn({required String email, required String password}) =>
      guard(
        'signIn',
        () async {
          final normalizedEmail = email.trim().toLowerCase();
          final account = await _dataSource.findByEmail(normalizedEmail);
          if (account == null || account.password != password) {
            throw const AuthenticationFailure('Email or password is incorrect');
          }
          return account;
        },
        // Never include the password in log context.
        context: {'operation': 'signIn'},
        translate: (_, _) =>
            const AuthenticationFailure('Could not sign in right now'),
      );

  @override
  Future<Account> register({
    required String name,
    required String email,
    required String password,
  }) => guard(
    'register',
    () async {
      final normalizedEmail = email.trim().toLowerCase();
      final existing = await _dataSource.findByEmail(normalizedEmail);
      if (existing != null) {
        throw const AuthenticationFailure(
          'An account with this email already exists',
        );
      }
      return _dataSource.create(
        name: name.trim(),
        email: normalizedEmail,
        password: password,
      );
    },
    context: {'operation': 'register'},
    translate: (_, _) =>
        const AuthenticationFailure('Could not create your account right now'),
  );
}
