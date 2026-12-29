/// Layer: Domain (Use case)
/// Purpose: Validates new-account input before creating it on mockapi.io.
library;

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/features/account/domain/entities/account.dart';
import 'package:movie_showcase/features/account/domain/repositories/account_repository.dart';

class RegisterAccountUseCase {
  const RegisterAccountUseCase(this._repository);

  final AccountRepository _repository;

  Future<Account> call({
    required String name,
    required String email,
    required String password,
  }) async {
    if (name.trim().isEmpty) {
      throw const AuthenticationFailure('Enter your name');
    }
    if (!email.contains('@') || email.trim().isEmpty) {
      throw const AuthenticationFailure('Enter a valid email address');
    }
    if (password.length < 6) {
      throw const AuthenticationFailure(
        'Password must be at least 6 characters',
      );
    }
    return _repository.register(name: name, email: email, password: password);
  }
}
