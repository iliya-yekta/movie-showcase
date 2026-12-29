/// Layer: Presentation (Page)
/// Purpose: Settings screen for appearance, the mockapi.io base URL, and
/// pending local-to-remote collection sync.
///
/// Titles and accounts are remote-only; this URL is the only endpoint setting
/// the app needs. Favorites/Watchlist stay available offline locally.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/core/responsive/responsive.dart';
import 'package:movie_showcase/core/theme/app_colors.dart';
import 'package:movie_showcase/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:movie_showcase/features/collections/presentation/providers/collection_providers.dart';
import 'package:movie_showcase/features/settings/presentation/providers/mock_api_provider.dart';
import 'package:movie_showcase/features/settings/presentation/providers/theme_mode_provider.dart';
import 'package:movie_showcase/features/title/presentation/providers/title_providers.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  late final TextEditingController _urlController;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(
      text: ref.read(mockApiBaseUrlProvider),
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _saveUrl() async {
    await ref.read(mockApiBaseUrlProvider.notifier).set(_urlController.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Server address saved')));
    // Reload catalog from the newly configured endpoint.
    ref.invalidate(titleDataSourceProvider);
    ref.invalidate(catalogProvider);
  }

  Future<void> _syncNow() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    final synced = await ref.read(collectionSyncActionsProvider).syncNow();
    if (!mounted) return;
    setState(() => _syncing = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            synced > 0
                ? 'Synced $synced ${synced == 1 ? 'change' : 'changes'}'
                : 'Nothing to sync right now',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final pendingAsync = ref.watch(pendingSyncCountProvider);
    final online = ref.watch(isOnlineProvider).value ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
      ),
      body: ResponsiveContent(
        child: ListView(
          padding: const EdgeInsets.only(top: 16, bottom: 32),
          children: [
            Text(
              'Appearance',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Saved automatically on this device.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('System'),
                  icon: Icon(Icons.brightness_auto_outlined),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (selection) {
                ref.read(themeModeProvider.notifier).set(selection.first);
              },
            ),
            const SizedBox(height: 28),
            Text(
              'Remote service',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Titles and accounts are loaded from mockapi.io. Enter your '
              'project base URL to browse movies and series.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'mockapi.io base URL',
                hintText: 'https://<project>.mockapi.io',
                prefixIcon: Icon(Icons.cloud_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: _saveUrl,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save address'),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Saved lists sync',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Favorites and Watchlist are saved on this device first, then '
              'mirrored to the server when online.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    pendingAsync.when(
                      loading: () => 'Checking pending changes…',
                      error: (_, _) => 'Pending changes unavailable',
                      data: (count) => count == 0
                          ? 'All changes are up to date'
                          : '$count ${count == 1 ? 'change' : 'changes'} waiting to sync',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: !online || _syncing ? null : _syncNow,
                  icon: const Icon(Icons.sync_rounded),
                  label: Text(_syncing ? 'Syncing…' : 'Sync now'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'No credentials or passwords are stored on this device.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface
                    .withValues(alpha: .65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
