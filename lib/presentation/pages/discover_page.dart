import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/responsive/responsive.dart';
import '../../core/theme/app_colors.dart';
import '../providers/title_providers.dart';
import '../widgets/title_card.dart';

class DiscoverPage extends ConsumerWidget {
  const DiscoverPage({super.key});

  static const _genres = [
    'All',
    'Action',
    'Adventure',
    'Animation',
    'Comedy',
    'Drama',
    'Fantasy',
    'Mystery',
    'Sci-Fi',
    'Thriller',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titlesAsync = ref.watch(filteredCatalogProvider);
    final selectedGenre = ref.watch(selectedGenreProvider);
    final query = ref.watch(searchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Discover',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.horizontalPadding,
              4,
              context.horizontalPadding,
              12,
            ),
            child: TextField(
              onChanged: ref.read(searchQueryProvider.notifier).set,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search movies, series, or genres',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () =>
                            ref.read(searchQueryProvider.notifier).set(''),
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(
                horizontal: context.horizontalPadding,
              ),
              scrollDirection: Axis.horizontal,
              itemCount: _genres.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final genre = _genres[index];
                final selected = selectedGenre == genre;
                return ChoiceChip(
                  label: Text(genre),
                  selected: selected,
                  onSelected: (_) =>
                      ref.read(selectedGenreProvider.notifier).set(genre),
                  selectedColor: AppColors.teal,
                  labelStyle: TextStyle(
                    color: selected
                        ? AppColors.white
                        : Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: titlesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) =>
                  Center(child: Text('Could not load titles: $error')),
              data: (titles) {
                if (titles.isEmpty) {
                  return const Center(
                    child: Text(
                      'No titles found. Try another search or category.',
                    ),
                  );
                }
                return ResponsiveContent(
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 16),
                          child: Text(
                            '${titles.length} ${titles.length == 1 ? 'result' : 'results'}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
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
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => TitleCard(title: titles[index]),
                          childCount: titles.length,
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
