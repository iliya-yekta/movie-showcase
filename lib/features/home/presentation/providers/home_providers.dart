/// Layer: Presentation (Derived providers)
/// Purpose: Derives Home-specific sections (Popular and Recommended lists) from
/// the shared [catalogProvider] so `HomePage` doesn't filter lists inside `build`.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/features/catalog/domain/entities/title.dart';
import 'package:movie_showcase/features/catalog/presentation/providers/catalog_providers.dart';

/// Titles flagged `isPopular: true` in the catalog (empty while loading/error).
final popularTitlesProvider = Provider<List<Title>>((ref) {
  final titles = ref.watch(catalogProvider).value ?? const <Title>[];
  return [
    for (final title in titles)
      if (title.isPopular) title,
  ];
});

/// Titles flagged `isRecommended: true` in the catalog.
final recommendedTitlesProvider = Provider<List<Title>>((ref) {
  final titles = ref.watch(catalogProvider).value ?? const <Title>[];
  return [
    for (final title in titles)
      if (title.isRecommended) title,
  ];
});
