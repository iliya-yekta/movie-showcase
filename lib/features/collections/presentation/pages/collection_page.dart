/// Layer: Presentation (Page)
/// Purpose: Displays user-saved titles for a given [CollectionKind] (Favorites or
/// Watchlist), sorted alphabetically, with one-tap remove and Undo support.
///
/// Reads ONLY local SQLite snapshots through `collectionItemsProvider(kind)`, so
/// saved lists remain fully available offline even though the catalog is remote.
/// One page serves both `/favorites` and `/watchlist`; labels and icons come
/// from `collection_kind_ui.dart`.
library;

import 'package:flutter/material.dart' hide Title;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/responsive/responsive.dart';
import 'package:movie_showcase/core/theme/app_colors.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_item.dart';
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
    final itemsAsync = ref.watch(collectionItemsProvider(kind));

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
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _CollectionErrorView(
          onRetry: () => ref.invalidate(collectionItemsProvider(kind)),
        ),
        data: (items) {
          final sorted = [...items]
            ..sort(
              (a, b) =>
                  (a.title?.title ?? a.uid).compareTo(b.title?.title ?? b.uid),
            );

          if (sorted.isEmpty) {
            return EmptyCollectionView(kind: kind);
          }
          return _CollectionGrid(
            items: sorted,
            onRemove: (item) => _removeWithUndo(context, ref, item),
          );
        },
      ),
    );
  }

  /// Removes [item] from this collection and offers an Undo snackbar action.
  ///
  /// Undo calls `actions.addItem` (not `toggleItem`), so undoing never
  /// accidentally removes an item that was re-added elsewhere meanwhile.
  Future<void> _removeWithUndo(
    BuildContext context,
    WidgetRef ref,
    CollectionItem item,
  ) async {
    final actions = ref.read(collectionActionsProvider);
    await actions.removeItem(kind, item.uid);

    if (!context.mounted) return;
    final title = item.title;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            title == null
                ? 'Removed saved title from ${kind.title}'
                : 'Removed “${title.title}” from ${kind.title}',
          ),
          // Legacy rows without a title snapshot cannot be re-added with metadata.
          action: title == null
              ? null
              : SnackBarAction(
                  label: 'Undo',
                  onPressed: () => actions.addItem(kind, title),
                ),
        ),
      );
  }
}

class _CollectionGrid extends StatelessWidget {
  const _CollectionGrid({required this.items, required this.onRemove});

  final List<CollectionItem> items;
  final ValueChanged<CollectionItem> onRemove;

  @override
  Widget build(BuildContext context) {
    return ResponsiveContent(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 20),
              child: Text(
                '${items.length} ${items.length == 1 ? 'title' : 'titles'} saved',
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
              final item = items[index];
              final title = item.title;
              return title == null
                  ? _LegacySavedCard(
                      uid: item.uid,
                      onRemove: () => onRemove(item),
                    )
                  : RemovableTitleCard(
                      title: title,
                      onRemove: () => onRemove(item),
                    );
            }, childCount: items.length),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

/// Friendly placeholder for legacy saved rows that have no local title snapshot.
class _LegacySavedCard extends StatelessWidget {
  const _LegacySavedCard({required this.uid, required this.onRemove});

  final String uid;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Center(
                    child: Icon(
                      Icons.movie_outlined,
                      size: 36,
                      color: AppColors.teal,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Saved title',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  'Details load when online',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: Material(
            color: AppColors.navy.withValues(alpha: .92),
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Remove saved title $uid',
              onPressed: onRemove,
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.white,
                size: 19,
              ),
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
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
