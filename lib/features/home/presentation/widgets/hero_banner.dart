/// Layer: Presentation (Feature widget)
/// Purpose: Large cinematic hero banner at the top of Home for a featured title.
library;

import 'package:flutter/material.dart' hide Title;
import 'package:go_router/go_router.dart';

import 'package:movie_showcase/app/router/route_paths.dart';
import 'package:movie_showcase/core/responsive/responsive.dart';
import 'package:movie_showcase/core/theme/app_colors.dart';
import 'package:movie_showcase/features/catalog/domain/entities/title.dart';

class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key, required this.title});

  final Title title;

  @override
  Widget build(BuildContext context) {
    final height = context.isMobile
        ? 390.0
        : context.isTablet
        ? 420.0
        : 480.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(title.backdrop, fit: BoxFit.cover),
            // Left-to-right gradient keeps text legible over bright backdrops.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.navy.withValues(alpha: .96),
                    AppColors.navy.withValues(alpha: .08),
                  ],
                ),
              ),
              child: const SizedBox.expand(),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: context.isMobile ? 280 : 520,
                ),
                child: Padding(
                  padding: EdgeInsets.all(context.isMobile ? 20 : 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.orange,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'POPULAR',
                          style: TextStyle(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${title.year} • ${title.genres.join(' / ')} • ★ ${title.rating}',
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(color: AppColors.white),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () =>
                            context.push(RoutePaths.details(title.uid)),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('View details'),
                      ),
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
