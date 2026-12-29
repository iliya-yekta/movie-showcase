/// Layer: Presentation (Shared widget)
/// Purpose: Friendly, privacy-safe offline state for screens that need the remote
/// catalog or account service.
///
/// Never displays raw exceptions, endpoint URLs, tokens, or account details —
/// only a reassuring explanation that saved Favorites/Watchlist remain available
/// locally, plus an optional retry action.
library;

import 'package:flutter/material.dart';

import 'package:movie_showcase/core/theme/app_colors.dart';

class OfflineView extends StatelessWidget {
  const OfflineView({super.key, this.onRetry, this.message});

  final VoidCallback? onRetry;

  /// Optional screen-specific explanation; defaults to the general offline note.
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.orange.withValues(alpha: .14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.wifi_off_rounded,
                  size: 36,
                  color: AppColors.orange,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "You're offline",
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                message ??
                    'New titles and account sign-in need an internet connection. '
                        'Your saved Favorites and Watchlist are still available '
                        'on this device.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(height: 1.5),
                textAlign: TextAlign.center,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try again'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
