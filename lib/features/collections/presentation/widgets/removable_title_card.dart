/// Layer: Presentation (Feature widget)
/// Purpose: A [TitleCard] with a circular remove (✕) button overlaid at the
/// top-right corner, used on Favorites and Watchlist grids.
library;

import 'package:flutter/material.dart' hide Title;

import 'package:movie_showcase/core/theme/app_colors.dart';
import 'package:movie_showcase/features/catalog/domain/entities/title.dart';
import 'package:movie_showcase/shared/widgets/title_card.dart';

class RemovableTitleCard extends StatelessWidget {
  const RemovableTitleCard({
    super.key,
    required this.title,
    required this.onRemove,
  });

  final Title title;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: TitleCard(title: title)),
        Positioned(
          top: 4,
          right: 4,
          child: Material(
            color: AppColors.navy.withValues(alpha: .92),
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Remove ${title.title}',
              onPressed: onRemove,
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.white,
                size: 19,
              ),
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }
}
