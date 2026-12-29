import 'package:movie_showcase/features/account/domain/entities/account.dart';

/// Layer: Domain (Repository contract)
/// Purpose: Remote account registration and sign-in without exposing HTTP or
/// mockapi.io details to use cases or UI.
abstract interface class AccountRepository {
  /// Signs in with [email] and [password] against the remote `accounts` resource.
  ///
  /// Throws [AuthenticationFailure] when credentials do not match.
  Future<Account> signIn({required String email, required String password});

  /// Creates a new remote account and returns it.
  ///
  /// Throws [AuthenticationFailure] if the email is already registered.
  Future<Account> register({
    required String name,
    required String email,
    required String password,
  });
}
