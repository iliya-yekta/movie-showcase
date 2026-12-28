import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/responsive/responsive.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/title_model.dart';
import '../providers/collection_providers.dart';
import '../providers/title_providers.dart';

class DetailsPage extends ConsumerWidget {
  const DetailsPage({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titleAsync = ref.watch(catalogProvider);
    final favorites = ref.watch(favoriteIdsProvider).value ?? const <String>{};
    final watchlist = ref.watch(watchlistIdsProvider).value ?? const <String>{};

    return Scaffold(
      body: titleAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text('Could not load this title: $error')),
        data: (titles) {
          final title = titles.where((item) => item.uid == uid).firstOrNull;
          if (title == null) {
            return const Center(child: Text('Title not found'));
          }
          return _DetailsContent(
            title: title,
            isFavorite: favorites.contains(uid),
            isInWatchlist: watchlist.contains(uid),
            onFavorite: () async {
              final added = await ref
                  .read(collectionActionsProvider)
                  .toggleFavorite(uid);
              if (!context.mounted) return;
              _showMessage(
                context,
                added ? 'Added to Favorites' : 'Removed from Favorites',
              );
            },
            onWatchlist: () async {
              final added = await ref
                  .read(collectionActionsProvider)
                  .toggleWatchlist(uid);
              if (!context.mounted) return;
              _showMessage(
                context,
                added ? 'Added to Watchlist' : 'Removed from Watchlist',
              );
            },
          );
        },
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _DetailsContent extends StatelessWidget {
  const _DetailsContent({
    required this.title,
    required this.isFavorite,
    required this.isInWatchlist,
    required this.onFavorite,
    required this.onWatchlist,
  });

  final TitleModel title;
  final bool isFavorite;
  final bool isInWatchlist;
  final VoidCallback onFavorite;
  final VoidCallback onWatchlist;

  @override
  Widget build(BuildContext context) {
    final wide = !context.isMobile;
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: context.isMobile ? 300 : 440,
          leading: IconButton.filledTonal(
            tooltip: 'Back',
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(title.backdrop, fit: BoxFit.cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x220F1C38), Color(0xF20F1C38)],
                    ),
                  ),
                ),
                Positioned(
                  left: context.horizontalPadding,
                  right: context.horizontalPadding,
                  bottom: 24,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title.type == 'series' ? 'SERIES' : 'MOVIE',
                          style: const TextStyle(
                            color: AppColors.orange,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          title.title,
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${title.year}  •  ★ ${title.rating.toStringAsFixed(1)}  •  ${title.maturity}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: AppColors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Padding(
                padding: EdgeInsets.all(context.horizontalPadding),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 230,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.asset(
                                title.poster,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 28),
                          Expanded(
                            child: _DetailsInfo(
                              title: title,
                              isFavorite: isFavorite,
                              isInWatchlist: isInWatchlist,
                              onFavorite: onFavorite,
                              onWatchlist: onWatchlist,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DetailsInfo(
                            title: title,
                            isFavorite: isFavorite,
                            isInWatchlist: isInWatchlist,
                            onFavorite: onFavorite,
                            onWatchlist: onWatchlist,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 28)),
      ],
    );
  }
}

class _DetailsInfo extends StatelessWidget {
  const _DetailsInfo({
    required this.title,
    required this.isFavorite,
    required this.isInWatchlist,
    required this.onFavorite,
    required this.onWatchlist,
  });

  final TitleModel title;
  final bool isFavorite;
  final bool isInWatchlist;
  final VoidCallback onFavorite;
  final VoidCallback onWatchlist;

  @override
  Widget build(BuildContext context) {
    final bodyStyle = Theme.of(context).textTheme.bodyLarge
        ?.copyWith(height: 1.6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: title.genres
              .map((genre) => Chip(label: Text(genre)))
              .toList(),
        ),
        const SizedBox(height: 16),
        Text(
          title.tagline,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Text(title.overview, style: bodyStyle),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: onFavorite,
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
              ),
              label: Text(isFavorite ? 'Favorited' : 'Add to Favorites'),
            ),
            OutlinedButton.icon(
              onPressed: onWatchlist,
              icon: Icon(
                isInWatchlist
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
              label: Text(isInWatchlist ? 'In Watchlist' : 'Add to Watchlist'),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Text(
          'About this title',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        _MetadataRow(label: 'Genres', value: title.genres.join(', ')),
        _MetadataRow(label: 'Release year', value: '${title.year}'),
        _MetadataRow(
          label: 'Rating',
          value:
              '${title.rating.toStringAsFixed(1)} / 10  (${title.voteCount} votes)',
        ),
        if (title.runtime != null)
          _MetadataRow(label: 'Runtime', value: '${title.runtime} minutes'),
        if (title.seasons != null)
          _MetadataRow(label: 'Seasons', value: '${title.seasons}'),
        _MetadataRow(label: 'Cast', value: title.cast.join(', ')),
        _MetadataRow(
          label: title.type == 'series' ? 'Creator' : 'Director',
          value: title.creator,
        ),
      ],
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.teal,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
