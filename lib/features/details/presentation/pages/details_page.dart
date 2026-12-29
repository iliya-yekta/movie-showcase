/// Layer: Presentation (Page)
/// Purpose: Details screen for one movie/series identified by [uid].
///
/// Coordinates the single-title use case (`titleByUidProvider`), saved
/// Favorite/Watchlist IDs, and collection use cases exposed by
/// `collectionActionsProvider`. It
/// never touches SQL, Dio, or repositories directly.
library;

import 'package:flutter/material.dart' hide Title;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/core/responsive/responsive.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/presentation/collection_kind_ui.dart';
import 'package:movie_showcase/features/collections/presentation/providers/collection_providers.dart';
import 'package:movie_showcase/features/details/presentation/widgets/details_backdrop_header.dart';
import 'package:movie_showcase/features/details/presentation/widgets/details_info_section.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';
import 'package:movie_showcase/features/title/presentation/providers/title_providers.dart';
import 'package:movie_showcase/shared/widgets/offline_view.dart';

class DetailsPage extends ConsumerWidget {
  const DetailsPage({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(isOnlineProvider).value ?? false;
    final titleAsync = ref.watch(titleByUidProvider(uid));
    final favorites =
        ref.watch(collectionIdsProvider(CollectionKind.favorite)).value ??
        const <String>{};
    final watchlist =
        ref.watch(collectionIdsProvider(CollectionKind.watchlist)).value ??
        const <String>{};

    return Scaffold(
      body: !online
          ? OfflineView(
              message:
                  'Title details need an internet connection. Your saved '
                  'Favorites and Watchlist are still available on this device.',
              onRetry: () => ref.invalidate(titleByUidProvider(uid)),
            )
          : titleAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => OfflineView(
                message:
                    'We could not load this title right now. Check your '
                    'connection and try again.',
                onRetry: () => ref.invalidate(titleByUidProvider(uid)),
              ),
              data: (title) {
                if (title == null) {
                  return const Center(child: Text('Title not found'));
                }

                return _DetailsContent(
                  title: title,
                  isFavorite: favorites.contains(uid),
                  isInWatchlist: watchlist.contains(uid),
                  onFavorite: () => _toggleCollection(
                    context,
                    ref,
                    title: title,
                    kind: CollectionKind.favorite,
                  ),
                  onWatchlist: () => _toggleCollection(
                    context,
                    ref,
                    title: title,
                    kind: CollectionKind.watchlist,
                  ),
                );
              },
            ),
    );
  }

  /// One shared handler for both buttons instead of two nearly identical closures.
  Future<void> _toggleCollection(
    BuildContext context,
    WidgetRef ref, {
    required Title title,
    required CollectionKind kind,
  }) async {
    // The local snapshot is saved immediately; remote sync runs in background.
    final isAdded = await ref
        .read(collectionActionsProvider)
        .toggleItem(kind, title);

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
