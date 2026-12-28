/// Layer: Presentation (Feature widget)
/// Purpose: Horizontal row of selectable genre chips on Discover.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/responsive/responsive.dart';
import 'package:movie_showcase/core/theme/app_colors.dart';
import 'package:movie_showcase/features/discover/domain/usecases/filter_titles.dart';
import 'package:movie_showcase/features/discover/presentation/providers/discover_providers.dart';

class GenreChipList extends ConsumerWidget {
  const GenreChipList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedGenre = ref.watch(selectedGenreProvider);
    const genres = FilterTitles.availableGenres;

    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding),
        scrollDirection: Axis.horizontal,
        itemCount: genres.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final genre = genres[index];
          final isSelected = selectedGenre == genre;

          return ChoiceChip(
            label: Text(genre),
            selected: isSelected,
            onSelected: (_) =>
                ref.read(selectedGenreProvider.notifier).set(genre),
            selectedColor: AppColors.teal,
            labelStyle: TextStyle(
              color: isSelected
                  ? AppColors.white
                  : Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          );
        },
      ),
    );
  }
}
