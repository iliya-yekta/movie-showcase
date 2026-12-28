/// Layer: Presentation (Page)
/// Purpose: Details screen for one movie/series identified by [uid].
///
/// Coordinates three pieces of state: the shared catalog (`catalogProvider`),
/// saved Favorite IDs (`collectionIdsProvider`), and saved Watchlist IDs.
/// It delegates SQL to [CollectionActions] and never touches the database.
library;

import 'package:flutter/material.dart' hide Title;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/responsive/responsive.dart';
import 'package:movie_showcase/features/catalog/domain/entities/title.dart';
import 'package:movie_showcase/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/presentation/collection_kind_ui.dart';
import 'package:movie_showcase/features/collections/presentation/providers/collection_providers.dart';
import 'package:movie_showcase/features/details/presentation/widgets/details_backdrop_header.dart';
import 'package:movie_showcase/features/details/presentation/widgets/details_info_section.dart';

class DetailsPage extends ConsumerWidget {
  const DetailsPage({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(catalogProvider);
    final favorites =
        ref.watch(collectionIdsProvider(CollectionKind.favorite)).value ??
        const <String>{};
    final watchlist =
        ref.watch(collectionIdsProvider(CollectionKind.watchlist)).value ??
        const <String>{};

    return Scaffold(
      body: catalogAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text('Could not load this title: $error')),
        data: (titles) {
          final title = _findTitle(titles, uid);
          if (title == null) {
            return const Center(child: Text('Title not found'));
          }

          return _DetailsContent(
            title: title,
            isFavorite: favorites.contains(uid),
            isInWatchlist: watchlist.contains(uid),
            onFavorite: () =>
                _toggleCollection(context, ref, kind: CollectionKind.favorite),
            onWatchlist: () =>
                _toggleCollection(context, ref, kind: CollectionKind.watchlist),
          );
        },
      ),
    );
  }

  static Title? _findTitle(List<Title> titles, String uid) {
    for (final item in titles) {
      if (item.uid == uid) return item;
    }
    return null;
  }

  /// One shared handler for both buttons instead of two nearly identical closures.
  Future<void> _toggleCollection(
    BuildContext context,
    WidgetRef ref, {
    required CollectionKind kind,
  }) async {
    final isAdded = await ref.read(collectionActionsProvider).toggle(kind, uid);

    // The user may have navigated back while SQLite was writing.
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(isAdded ? kind.addedMessage : kind.removedMessage),
        ),
      );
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

  final Title title;
  final bool isFavorite;
  final bool isInWatchlist;
  final VoidCallback onFavorite;
  final VoidCallback onWatchlist;

  @override
  Widget build(BuildContext context) {
    final infoSection = DetailsInfoSection(
      title: title,
      isFavorite: isFavorite,
      isInWatchlist: isInWatchlist,
      onFavorite: onFavorite,
      onWatchlist: onWatchlist,
    );

    return CustomScrollView(
      slivers: [
        DetailsBackdropHeader(title: title),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Padding(
                padding: EdgeInsets.all(context.horizontalPadding),
                // Wide screens show poster beside text; phones stack vertically.
                child: context.isMobile
                    ? infoSection
                    : Row(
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
                          Expanded(child: infoSection),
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
