/// Layer: Presentation (Feature widget)
/// Purpose: Friendly placeholder shown when a Favorites or Watchlist collection
/// has no saved items yet, with a shortcut button to Discover.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:movie_showcase/app/router/route_paths.dart';
import 'package:movie_showcase/core/theme/app_colors.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/presentation/collection_kind_ui.dart';

class EmptyCollectionView extends StatelessWidget {
  const EmptyCollectionView({super.key, required this.kind});

  final CollectionKind kind;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: .16),
                  shape: BoxShape.circle,
                ),
                child: Icon(kind.emptyIcon, size: 42, color: AppColors.orange),
              ),
              const SizedBox(height: 22),
              Text(
                kind.emptyTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(
                kind.emptyMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: () => context.go(RoutePaths.discover),
                icon: const Icon(Icons.explore_rounded),
                label: const Text('Explore titles'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
