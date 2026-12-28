/// Layer: Presentation (UI labels & icons for CollectionKind)
/// Purpose: Keeps all Favorites-vs-Watchlist visual differences (icons, titles,
/// snackbars, empty-state text) in ONE switch expression per property.
///
/// Why an extension here instead of getters on the domain enum?
/// Icons (`IconData`) come from Flutter Material — Domain stays pure Dart, while
/// presentation code gets readable helpers like `kind.title` and `kind.emptyIcon`
/// instead of repeating `kind == CollectionKind.favorite ? ... : ...` everywhere.
library;

import 'package:flutter/material.dart';

import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';

extension CollectionKindUi on CollectionKind {
  /// App bar and heading text (`Favorites` or `Watchlist`).
  String get title => switch (this) {
    CollectionKind.favorite => 'Favorites',
    CollectionKind.watchlist => 'Watchlist',
  };

  /// Filled icon shown in the app bar when viewing this collection.
  IconData get icon => switch (this) {
    CollectionKind.favorite => Icons.favorite_rounded,
    CollectionKind.watchlist => Icons.bookmark_rounded,
  };

  /// Outlined icon shown inside the empty-state circle.
  IconData get emptyIcon => switch (this) {
    CollectionKind.favorite => Icons.favorite_border_rounded,
    CollectionKind.watchlist => Icons.bookmark_add_outlined,
  };

  String get emptyTitle => switch (this) {
    CollectionKind.favorite => 'Your favorites will live here',
    CollectionKind.watchlist => 'Your watchlist is ready',
  };

  String get emptyMessage => switch (this) {
    CollectionKind.favorite =>
      'Save the movies and series you love, so they’re easy to find again.',
    CollectionKind.watchlist =>
      'Add something you want to watch later and it’ll be waiting here.',
  };

  /// Snackbar shown right after adding an item from Details.
  String get addedMessage => 'Added to $title';

  /// Snackbar shown right after toggling an item off.
  String get removedMessage => 'Removed from $title';
}
