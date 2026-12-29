/// Layer: Presentation (Page)
/// Purpose: Account tab for remote-only sign-in and registration.
///
/// When offline, account details are hidden and a friendly [OfflineView] is
/// shown instead; passwords are never stored on device or displayed in logs.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:movie_showcase/app/router/route_paths.dart';
import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/core/responsive/responsive.dart';
import 'package:movie_showcase/core/theme/app_colors.dart';
import 'package:movie_showcase/features/account/domain/entities/account.dart';
import 'package:movie_showcase/features/account/presentation/providers/account_providers.dart';
import 'package:movie_showcase/shared/widgets/offline_view.dart';

class AccountPage extends ConsumerWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(isOnlineProvider).value ?? false;
    final account = ref.watch(accountSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Account',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push(RoutePaths.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      // Hide all account data while offline — even if a session is in memory.
      body: !online
          ? OfflineView(
              message:
                  'Account sign-in needs an internet connection. Your saved '
                  'Favorites and Watchlist are still available on this device.',
            )
          : account == null
          ? const _AccountAuthForm()
          : _AccountProfile(account: account),
    );
  }
}

class _AccountProfile extends ConsumerWidget {
  const _AccountProfile({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ResponsiveContent(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: .16),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  size: 42,
                  color: AppColors.orange,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                account.name,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                account.email,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Your Favorites and Watchlist are saved on this device and '
                'mirrored to the server when online.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () =>
                    ref.read(accountSessionProvider.notifier).signOut(),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountAuthForm extends StatefulWidget {
  const _AccountAuthForm();

  @override
  State<_AccountAuthForm> createState() => _AccountAuthFormState();
}

class _AccountAuthFormState extends State<_AccountAuthForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _registering = false;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    setState(() => _submitting = true);

    final messenger = ScaffoldMessenger.of(context);
    try {
      final ref = ProviderScope.containerOf(context);
      final account = _registering
          ? await ref
                .read(registerAccountUseCaseProvider)
                .call(
                  name: _nameController.text,
                  email: _emailController.text,
                  password: _passwordController.text,
                )
          : await ref
                .read(signInUseCaseProvider)
                .call(
                  email: _emailController.text,
                  password: _passwordController.text,
                );
      if (!mounted) return;
      ref.read(accountSessionProvider.notifier).signIn(account);
      _passwordController.clear();
    } on AppFailure catch (failure) {
      if (!mounted) return;
      final message = failure is NetworkFailure || failure is ServerFailure
          ? 'Could not reach the account service. Please try again.'
          : failure.message;
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveContent(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _registering ? 'Create an account' : 'Sign in',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Text(
                  'Accounts are stored on the remote service. Sign in to keep '
                  'your saved lists tied to your account.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 20),
                if (_registering) ...[
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (value) =>
                        (value ?? '').trim().isEmpty ? 'Enter your name' : null,
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                  ),
                  validator: (value) => !(value ?? '').contains('@')
                      ? 'Enter a valid email'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  enableSuggestions: false,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                  validator: (value) =>
                      (value ?? '').length < 6 ? 'At least 6 characters' : null,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: Text(_registering ? 'Create account' : 'Sign in'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _submitting
                      ? null
                      : () => setState(() => _registering = !_registering),
                  child: Text(
                    _registering
                        ? 'Already have an account? Sign in'
                        : 'New here? Create an account',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
