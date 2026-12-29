/// Layer: Core (Connectivity)
/// Purpose: Combines platform interface status with real internet reachability
/// and emits a debounced online/offline boolean for the badge and sync triggers.
library;

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import 'package:movie_showcase/core/logging/app_logger.dart';

/// Service that reports whether the device has usable internet access.
///
/// Both probes are injectable so tests never need platform plugins. Any plugin
/// failure degrades safely to `false` (offline) and is logged.
class ConnectivityService {
  ConnectivityService({
    Future<bool> Function()? probe,
    Stream<List<ConnectivityResult>> Function()? connectivityStream,
    this.logger,
  }) : _probe = probe ?? _defaultProbe,
       _connectivityStream =
           connectivityStream ?? (() => Connectivity().onConnectivityChanged);

  final Future<bool> Function() _probe;
  final Stream<List<ConnectivityResult>> Function() _connectivityStream;
  final AppLogger? logger;

  /// Debounce window applied to platform connectivity changes before probing.
  static const debounceDuration = Duration(milliseconds: 400);

  /// One-shot check used before triggering remote requests or sync flushes.
  Future<bool> isOnline() async {
    try {
      return await _probe();
    } on Object catch (error, stackTrace) {
      logger?.error('Connectivity probe failed', error, stackTrace);
      return false;
    }
  }

  /// Emits the initial state, then re-probes after each debounced network change.
  ///
  /// Uses an explicit subscription (rather than `await for` in an `async*`)
  /// so cancelling the returned stream completes promptly even when the
  /// platform stream never closes.
  Stream<bool> watch({Duration debounce = debounceDuration}) {
    late final StreamController<bool> controller;
    StreamSubscription<List<ConnectivityResult>>? eventsSubscription;
    Timer? debounceTimer;

    Future<void> emitProbe() async {
      final online = await isOnline();
      if (!controller.isClosed) controller.add(online);
    }

    controller = StreamController<bool>(
      onListen: () async {
        await emitProbe();

        Stream<List<ConnectivityResult>> events;
        try {
          events = _connectivityStream();
        } on Object catch (error, stackTrace) {
          logger?.error('Connectivity stream unavailable', error, stackTrace);
          if (!controller.isClosed) controller.add(false);
          return;
        }

        eventsSubscription = events.listen(
          (_) {
            // Debounce avoids repeated probes when Wi-Fi/mobile briefly flap.
            debounceTimer?.cancel();
            debounceTimer = Timer(debounce, emitProbe);
          },
          onError: (Object error, StackTrace stackTrace) {
            logger?.error('Connectivity stream failed', error, stackTrace);
            if (!controller.isClosed) controller.add(false);
          },
        );
      },
      onCancel: () async {
        debounceTimer?.cancel();
        await eventsSubscription?.cancel();
      },
    );

    return controller.stream;
  }

  /// Default probe: require a non-`none` interface AND actual reachability.
  static Future<bool> _defaultProbe() async {
    final results = await Connectivity().checkConnectivity();
    if (results.every((result) => result == ConnectivityResult.none)) {
      return false;
    }
    return InternetConnection().hasInternetAccess;
  }
}
