import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/responsive/responsive.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/title_model.dart';
import '../../data/repositories/collection_repository.dart';
import '../providers/collection_providers.dart';
import '../providers/title_providers.dart';
import '../widgets/title_card.dart';

class CollectionPage extends ConsumerWidget {
  const CollectionPage({super.key, required this.kind});

  final CollectionKind kind;

  bool get _isFavorite => kind == CollectionKind.favorite;
  String get _title => _isFavorite ? 'Favorites' : 'Watchlist';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idsAsync = ref.watch(
      _isFavorite ? favoriteIdsProvider : watchlistIdsProvider,
    );
    final catalogAsync = ref.watch(catalogProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _title,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(
              _isFavorite ? Icons.favorite_rounded : Icons.bookmark_rounded,
              color: AppColors.orange,
            ),
          ),
        ],
      ),
      body: idsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _CollectionError(
          onRetry: () => ref.invalidate(
            _isFavorite ? favoriteIdsProvider : watchlistIdsProvider,
          ),
        ),
        data: (ids) => catalogAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) =>
              _CollectionError(onRetry: () => ref.invalidate(catalogProvider)),
          data: (titles) {
            final savedTitles =
                titles.where((title) => ids.contains(title.uid)).toList()
                  ..sort((a, b) => a.title.compareTo(b.title));
            if (savedTitles.isEmpty) {
              return _EmptyCollection(isFavorite: _isFavorite);
            }
            return _CollectionGrid(
              titles: savedTitles,
              onRemove: (title) => _remove(context, ref, title),
            );
          },
        ),
      ),
    );
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    TitleModel title,
  ) async {
    final actions = ref.read(collectionActionsProvider);
    if (_isFavorite) {
      await actions.removeFavorite(title.uid);
    } else {
      await actions.removeWatchlist(title.uid);
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed “${title.title}” from $_title'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              if (_isFavorite) {
                await actions.toggleFavorite(title.uid);
              } else {
                await actions.toggleWatchlist(title.uid);
              }
            },
          ),
        ),
      );
  }
}

class _CollectionGrid extends StatelessWidget {
  const _CollectionGrid({required this.titles, required this.onRemove});

  final List<TitleModel> titles;
  final ValueChanged<TitleModel> onRemove;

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
              return Stack(
                children: [
                  Positioned.fill(child: TitleCard(title: title)),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Material(
                      color: AppColors.navy.withValues(alpha: .92),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: 'Remove ${title.title}',
                        onPressed: () => onRemove(title),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.white,
                          size: 19,
                        ),
                        constraints: const BoxConstraints.tightFor(
                          width: 40,
                          height: 40,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              );
            }, childCount: titles.length),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _EmptyCollection extends StatelessWidget {
  const _EmptyCollection({required this.isFavorite});

  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    final title = isFavorite
        ? 'Your favorites will live here'
        : 'Your watchlist is ready';
    final message = isFavorite
        ? 'Save the movies and series you love, so they’re easy to find again.'
        : 'Add something you want to watch later and it’ll be waiting here.';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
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
                child: Icon(
                  isFavorite
                      ? Icons.favorite_border_rounded
                      : Icons.bookmark_add_outlined,
                  size: 42,
                  color: AppColors.orange,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: () => context.go('/discover'),
                icon: const Icon(Icons.explore_rounded),
                label: const Text('Explore titles'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CollectionError extends StatelessWidget {
  const _CollectionError({required this.onRetry});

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
