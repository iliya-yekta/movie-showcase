/// Layer: Presentation (Page)
/// Purpose: Home tab — shows a featured hero banner, a horizontal Recommended
/// strip, and a responsive Popular grid.
///
/// Reads its data from shared catalog providers (`catalogProvider`,
/// `popularTitlesProvider`, `recommendedTitlesProvider`); when offline it shows
/// a friendly [OfflineView] instead of attempting remote catalog requests.
library;

import 'package:flutter/material.dart' hide Title;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/constants/asset_paths.dart';
import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/core/responsive/responsive.dart';
import 'package:movie_showcase/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:movie_showcase/features/home/presentation/providers/home_providers.dart';
import 'package:movie_showcase/features/home/presentation/widgets/hero_banner.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';
import 'package:movie_showcase/shared/widgets/connectivity_badge.dart';
import 'package:movie_showcase/shared/widgets/offline_view.dart';
import 'package:movie_showcase/shared/widgets/section_header.dart';
import 'package:movie_showcase/shared/widgets/title_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(isOnlineProvider).value ?? false;
    final catalog = ref.watch(catalogProvider);
    final popular = ref.watch(popularTitlesProvider);
    final recommended = ref.watch(recommendedTitlesProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: context.horizontalPadding,
        title: Row(
          children: [
            Image.asset(AssetPaths.appLogo, width: 38, height: 38),
            const SizedBox(width: 10),
            // Flexible + ellipsis prevents overflow on narrow phones where the
            // Online/Offline badge shares AppBar horizontal space.
            Flexible(
              child: Text(
                'Movie Showcase',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        actions: [
          ConnectivityBadge(online: online),
          const SizedBox(width: 12),
        ],
      ),
      // Offline check comes first: never show raw network errors or trigger
      // unnecessary remote requests while disconnected.
      body: !online
          ? OfflineView(onRetry: () => ref.invalidate(catalogProvider))
          : catalog.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => OfflineView(
                message:
                    'We could not load titles right now. Check your connection '
                    'and try again — your saved lists are still available.',
                onRetry: () => ref.invalidate(catalogProvider),
              ),
              data: (_) =>
                  _HomeContent(popular: popular, recommended: recommended),
            ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.popular, required this.recommended});

  final List<Title> popular;
  final List<Title> recommended;

  @override
  Widget build(BuildContext context) {
    // Falls back to the first popular item; hidden gracefully if catalog has none.
    final heroTitle = recommended.isNotEmpty
        ? recommended.first
        : popular.firstOrNull;

    return ResponsiveContent(
      padding: false,
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
          if (heroTitle != null) ...[
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: context.horizontalPadding,
              ),
              sliver: SliverToBoxAdapter(child: HeroBanner(title: heroTitle)),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
          if (recommended.isNotEmpty) ...[
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: context.horizontalPadding,
              ),
              sliver: const SliverToBoxAdapter(
                child: SectionHeader(title: 'Recommended for you'),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 284,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(
                    horizontal: context.horizontalPadding,
                  ),
                  itemCount: recommended.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, index) => SizedBox(
                    width: context.isMobile ? 164 : 190,
                    child: TitleCard(title: recommended[index], compact: true),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
          if (popular.isNotEmpty) ...[
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: context.horizontalPadding,
              ),
              sliver: const SliverToBoxAdapter(
                child: SectionHeader(title: 'Popular now'),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: context.horizontalPadding,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: context.titleGridColumns,
                  crossAxisSpacing: context.spacing,
                  mainAxisSpacing: context.spacing,
                  childAspectRatio: context.isMobile ? .68 : .66,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, index) => TitleCard(title: popular[index]),
                  childCount: popular.length,
                ),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}
