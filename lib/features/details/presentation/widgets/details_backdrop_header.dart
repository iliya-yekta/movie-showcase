/// Layer: Presentation (Feature widget)
/// Purpose: Pinned collapsing header on Details with backdrop artwork, a dark
/// bottom gradient, and the title's type, name, year, rating, and maturity tag.
library;

import 'package:flutter/material.dart' hide Title;
import 'package:go_router/go_router.dart';

import 'package:movie_showcase/app/router/route_paths.dart';
import 'package:movie_showcase/core/responsive/responsive.dart';
import 'package:movie_showcase/core/theme/app_colors.dart';
import 'package:movie_showcase/features/catalog/domain/entities/title.dart';

class DetailsBackdropHeader extends StatelessWidget {
  const DetailsBackdropHeader({super.key, required this.title});

  final Title title;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: context.isMobile ? 300 : 440,
      leading: IconButton.filledTonal(
        tooltip: 'Back',
        // Handles both normal push navigation and direct deep links into details.
        onPressed: () =>
            context.canPop() ? context.pop() : context.go(RoutePaths.home),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(title.backdrop, fit: BoxFit.cover),
            // Strict palette gradient (alpha variants of AppColors.navy only).
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.navy.withValues(alpha: .13),
                    AppColors.navy.withValues(alpha: .95),
                  ],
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
                      title.kindLabel,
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
    );
  }
}
