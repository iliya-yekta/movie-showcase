/// Layer: Domain (Use case)
/// Purpose: Validates remote sign-in input before delegating to [AccountRepository].
library;

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/features/account/domain/entities/account.dart';
import 'package:movie_showcase/features/account/domain/repositories/account_repository.dart';

class SignInUseCase {
  const SignInUseCase(this._repository);

  final AccountRepository _repository;

  Future<Account> call({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      throw const AuthenticationFailure('Enter your email and password');
    }
    return _repository.signIn(email: email, password: password);
  }
}
