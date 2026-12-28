/// Layer: Presentation (Page)
/// Purpose: Displays saved titles for a given [CollectionKind] (Favorites or
/// Watchlist), sorted alphabetically, with one-tap remove and Undo support.
///
/// One page serves both `/favorites` and `/watchlist` because the layout and
/// behavior are identical; only `kind` changes. Labels/icons come from
/// `collection_kind_ui.dart`, IDs come from `collectionIdsProvider(kind)`.
library;

import 'package:flutter/material.dart' hide Title;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/responsive/responsive.dart';
import 'package:movie_showcase/core/theme/app_colors.dart';
import 'package:movie_showcase/features/catalog/domain/entities/title.dart';
import 'package:movie_showcase/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/presentation/collection_kind_ui.dart';
import 'package:movie_showcase/features/collections/presentation/providers/collection_providers.dart';
import 'package:movie_showcase/features/collections/presentation/widgets/empty_collection_view.dart';
import 'package:movie_showcase/features/collections/presentation/widgets/removable_title_card.dart';

class CollectionPage extends ConsumerWidget {
  const CollectionPage({super.key, required this.kind});

  final CollectionKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idsAsync = ref.watch(collectionIdsProvider(kind));
    final catalogAsync = ref.watch(catalogProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          kind.title,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(kind.icon, color: AppColors.orange),
          ),
        ],
      ),
      // Nested `.when` keeps loading/error handling simple: SQLite IDs load
      // first, then catalog titles resolve those IDs into poster cards.
      body: idsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _CollectionErrorView(
          onRetry: () => ref.invalidate(collectionIdsProvider(kind)),
        ),
        data: (ids) => catalogAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => _CollectionErrorView(
            onRetry: () => ref.invalidate(catalogProvider),
          ),
          data: (titles) {
            final savedTitles = [
              for (final title in titles)
                if (ids.contains(title.uid)) title,
            ]..sort((a, b) => a.title.compareTo(b.title));

            if (savedTitles.isEmpty) {
              return EmptyCollectionView(kind: kind);
            }
            return _CollectionGrid(
              titles: savedTitles,
              onRemove: (title) => _removeWithUndo(context, ref, title),
            );
          },
        ),
      ),
    );
  }

  /// Removes [title] from this collection and offers an Undo snackbar action.
  ///
  /// Undo calls `actions.add` (not `toggle`), so undoing never accidentally
  /// removes the item if it was re-added elsewhere meanwhile.
  Future<void> _removeWithUndo(
    BuildContext context,
    WidgetRef ref,
    Title title,
  ) async {
    final actions = ref.read(collectionActionsProvider);
    await actions.remove(kind, title.uid);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed “${title.title}” from ${kind.title}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => actions.add(kind, title.uid),
          ),
        ),
      );
  }
}

class _CollectionGrid extends StatelessWidget {
  const _CollectionGrid({required this.titles, required this.onRemove});

  final List<Title> titles;
  final ValueChanged<Title> onRemove;

  @override
  Widget build(BuildContext context) {
    return ResponsiveContent(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 20),
              child: Text(
                '${titles.length} ${titles.length == 1 ? 'title' : 'titles'} saved',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface
                      .withValues(alpha: .7),
                ),
              ),
            ),
          ),
          SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: context.titleGridColumns,
              crossAxisSpacing: context.spacing,
              mainAxisSpacing: context.spacing,
              childAspectRatio: context.isMobile ? .67 : .69,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final title = titles[index];
              return RemovableTitleCard(
                title: title,
                onRemove: () => onRemove(title),
              );
            }, childCount: titles.length),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _CollectionErrorView extends StatelessWidget {
  const _CollectionErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 40,
            color: AppColors.orange,
          ),
          const SizedBox(height: 12),
          const Text('Could not load your saved titles.'),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}
