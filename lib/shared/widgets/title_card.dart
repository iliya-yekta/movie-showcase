/// Layer: Presentation (Shared widget)
/// Purpose: Reusable poster card showing artwork, rating pill, type badge, title,
/// year, and up to two genres. Tapping opens the Details screen for that title.
///
/// Shared across Home, Discover, Favorites, and Watchlist — so it lives in
/// `lib/shared/widgets/` rather than belonging to one feature.
library;

// `hide Title` avoids colliding with Flutter Material's own `Title` widget —
// our `Title` entity is the movie/series class imported below.
import 'package:flutter/material.dart' hide Title;
import 'package:go_router/go_router.dart';

import 'package:movie_showcase/app/router/route_paths.dart';
import 'package:movie_showcase/core/theme/app_colors.dart';
import 'package:movie_showcase/features/catalog/domain/entities/title.dart';

class TitleCard extends StatelessWidget {
  const TitleCard({super.key, required this.title, this.compact = false});

  final Title title;

  /// Compact mode (used in horizontal strips) limits the title to one line.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: '${title.title}, ${title.year}, rated ${title.rating}',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(RoutePaths.details(title.uid)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(title.poster, fit: BoxFit.cover),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: _RatingPill(rating: title.rating),
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: _TypePill(label: title.kindLabel),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title.title,
              maxLines: compact ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${title.year} • ${title.genres.take(2).join(' / ')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface
                    .withValues(alpha: .64),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small star + rating pill shown at the top-left of poster artwork.
class _RatingPill extends StatelessWidget {
  const _RatingPill({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 14, color: AppColors.orange),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.white, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// Orange MOVIE / SERIES badge shown at the top-right of poster artwork.
class _TypePill extends StatelessWidget {
  const _TypePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.orange,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w900),
      ),
    );
  }
}
