/// Layer: Presentation (Page)
/// Purpose: Discover tab — search field + genre filter chips + responsive result
/// grid, all driven by `filteredCatalogProvider`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/responsive/responsive.dart';
import 'package:movie_showcase/features/discover/presentation/providers/discover_providers.dart';
import 'package:movie_showcase/features/discover/presentation/widgets/discover_search_field.dart';
import 'package:movie_showcase/features/discover/presentation/widgets/genre_chip_list.dart';
import 'package:movie_showcase/shared/widgets/title_card.dart';

class DiscoverPage extends ConsumerWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titlesAsync = ref.watch(filteredCatalogProvider);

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
          const DiscoverSearchField(),
          const GenreChipList(),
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
