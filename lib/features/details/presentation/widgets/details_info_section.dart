/// Layer: Presentation (Feature widget)
/// Purpose: Info section on Details — genre chips, tagline, synopsis, Favorite
/// and Watchlist buttons, and the "About this title" metadata rows.
///
/// It receives plain callbacks (`onFavorite`, `onWatchlist`) from `DetailsPage`
/// instead of touching providers itself, keeping this widget purely presentational.
library;

import 'package:flutter/material.dart' hide Title;

import 'package:movie_showcase/features/catalog/domain/entities/title.dart';
import 'package:movie_showcase/features/details/presentation/widgets/metadata_row.dart';

class DetailsInfoSection extends StatelessWidget {
  const DetailsInfoSection({
    super.key,
    required this.title,
    required this.isFavorite,
    required this.isInWatchlist,
    required this.onFavorite,
    required this.onWatchlist,
  });

  final Title title;
  final bool isFavorite;
  final bool isInWatchlist;
  final VoidCallback onFavorite;
  final VoidCallback onWatchlist;

  @override
  Widget build(BuildContext context) {
    final bodyStyle = Theme.of(context).textTheme.bodyLarge
        ?.copyWith(height: 1.6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            for (final genre in title.genres) Chip(label: Text(genre)),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          title.tagline,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Text(title.overview, style: bodyStyle),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: onFavorite,
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
              ),
              label: Text(isFavorite ? 'Favorited' : 'Add to Favorites'),
            ),
            OutlinedButton.icon(
              onPressed: onWatchlist,
              icon: Icon(
                isInWatchlist
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
              label: Text(isInWatchlist ? 'In Watchlist' : 'Add to Watchlist'),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Text(
          'About this title',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        MetadataRow(label: 'Genres', value: title.genres.join(', ')),
        MetadataRow(label: 'Release year', value: '${title.year}'),
        MetadataRow(
          label: 'Rating',
          value:
              '${title.rating.toStringAsFixed(1)} / 10  (${title.voteCount} votes)',
        ),
        if (title.runtime != null)
          MetadataRow(label: 'Runtime', value: '${title.runtime} minutes'),
        if (title.seasons != null)
          MetadataRow(label: 'Seasons', value: '${title.seasons}'),
        MetadataRow(label: 'Cast', value: title.cast.join(', ')),
        MetadataRow(label: title.creatorRoleLabel, value: title.creator),
      ],
    );
  }
}
