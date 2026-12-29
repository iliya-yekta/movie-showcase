/// Layer: Presentation (Connectivity-driven sync listener)
/// Purpose: Watches live connectivity and drains any queued local collection
/// changes to mockapi.io as soon as the device comes back online.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/features/collections/presentation/providers/collection_providers.dart';

/// Keeping this provider watched (in `MovieShowcaseApp`) keeps the reconnect
/// listener alive for the entire app lifetime.
final collectionSyncListenerProvider = Provider<bool>((ref) {
  ref.listen(isOnlineProvider, (previous, next) {
    if (next.value == true) {
      unawaited(ref.read(collectionSyncActionsProvider).syncNow());
    }
  });
  return true;
});
