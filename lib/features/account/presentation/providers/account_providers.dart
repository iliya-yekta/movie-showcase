/// Layer: Presentation (State & Dependency Injection providers)
/// Purpose: Wires the remote account stack and holds the in-memory signed-in
/// account. Accounts are never persisted locally (no passwords on device).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/features/account/data/datasources/remote_account_data_source.dart';
import 'package:movie_showcase/features/account/data/repositories/account_repository_impl.dart';
import 'package:movie_showcase/features/account/domain/entities/account.dart';
import 'package:movie_showcase/features/account/domain/repositories/account_repository.dart';
import 'package:movie_showcase/features/account/domain/usecases/register_account.dart';
import 'package:movie_showcase/features/account/domain/usecases/sign_in.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/settings/presentation/providers/mock_api_provider.dart';

/// Remote account datasource targeting `<baseUrl>/accounts`.
final accountDataSourceProvider = Provider<RemoteAccountDataSource>((ref) {
  return RemoteAccountDataSource(
    dio: ref.watch(dioProvider),
    baseUrlProvider: () => ref.read(mockApiBaseUrlProvider),
    logger: ref.watch(appLoggerProvider),
  );
});

/// Domain account repository interface (implemented remotely).
final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepositoryImpl(
    dataSource: ref.watch(accountDataSourceProvider),
    logger: ref.watch(appLoggerProvider),
  );
});

/// Use case for signing in to a remote account.
final signInUseCaseProvider = Provider<SignInUseCase>((ref) {
  return SignInUseCase(ref.watch(accountRepositoryProvider));
});

/// Use case for creating a remote account.
final registerAccountUseCaseProvider = Provider<RegisterAccountUseCase>((ref) {
  return RegisterAccountUseCase(ref.watch(accountRepositoryProvider));
});

/// In-memory signed-in account; cleared on app restart and on sign-out.
final accountSessionProvider =
    NotifierProvider<AccountSessionNotifier, Account?>(
      AccountSessionNotifier.new,
    );

class AccountSessionNotifier extends Notifier<Account?> {
  @override
  Account? build() => null;

  void signIn(Account account) => state = account;

  void signOut() => state = null;
}

/// Account ID used to scope local Favorites/Watchlist rows and remote sync.
///
/// Falls back to the local guest profile while signed out.
final activeAccountIdProvider = Provider<String>((ref) {
  return ref.watch(accountSessionProvider)?.id ?? localGuestAccountId;
});
