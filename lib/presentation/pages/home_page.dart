import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/responsive/responsive.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/title_model.dart';
import '../providers/title_providers.dart';
import '../widgets/connectivity_badge.dart';
import '../widgets/title_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: context.horizontalPadding,
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', width: 38, height: 38),
            const SizedBox(width: 10),
            Text('Movie Showcase', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          ],
        ),
        actions: const [
          ConnectivityBadge(online: true),
          SizedBox(width: 12),
        ],
      ),
      body: catalog.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Could not load local catalog: $error')),
        data: (titles) => _HomeContent(titles: titles),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.titles});
  final List<TitleModel> titles;

  @override
  Widget build(BuildContext context) {
    final popular = titles.where((item) => item.isPopular).toList();
    final recommended = titles.where((item) => item.isRecommended).toList();

    return ResponsiveContent(
      padding: false,
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding),
            sliver: SliverToBoxAdapter(child: _HeroFeature(title: popular.first)),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding),
            sliver: SliverToBoxAdapter(child: _SectionTitle(title: 'Recommended for you')),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverToBoxAdapter(child: SizedBox(height: 284, child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding),
            itemCount: recommended.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, index) => SizedBox(width: context.isMobile ? 164 : 190, child: TitleCard(title: recommended[index], compact: true)),
          ))),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding),
            sliver: SliverToBoxAdapter(child: _SectionTitle(title: 'Popular now')),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: context.titleGridColumns,
                crossAxisSpacing: context.spacing,
                mainAxisSpacing: context.spacing,
                childAspectRatio: context.isMobile ? .68 : .66,
              ),
              delegate: SliverChildBuilderDelegate((_, index) => TitleCard(title: popular[index % popular.length]), childCount: popular.length),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 4, height: 22, decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(999))),
        const SizedBox(width: 10),
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class _HeroFeature extends StatelessWidget {
  const _HeroFeature({required this.title});
  final TitleModel title;

  @override
  Widget build(BuildContext context) {
    final height = context.isMobile ? 390.0 : context.isTablet ? 420.0 : 480.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(title.backdrop, fit: BoxFit.cover),
            DecoratedBox(decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [AppColors.navy.withValues(alpha: .96), AppColors.navy.withValues(alpha: .08)]),
            ), child: const SizedBox.expand()),
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: context.isMobile ? 280 : 520),
                child: Padding(
                  padding: EdgeInsets.all(context.isMobile ? 20 : 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(8)), child: const Text('POPULAR', style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w900, fontSize: 12))),
                      const SizedBox(height: 12),
                      Text(title.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.displaySmall?.copyWith(color: AppColors.white, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      Text('${title.year} • ${title.genres.join(' / ')} • ★ ${title.rating}', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.white)),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.play_arrow_rounded), label: const Text('View details')),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
