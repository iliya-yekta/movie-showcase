import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/connectivity/connectivity_service.dart';

void main() {
  test('isOnline returns the probe result', () async {
    final service = ConnectivityService(probe: () async => true);

    expect(await service.isOnline(), isTrue);
  });

  test('isOnline degrades safely to false when the probe throws', () async {
    final service = ConnectivityService(
      probe: () => throw StateError('plugin missing'),
    );

    expect(await service.isOnline(), isFalse);
  });

  test(
    'watch yields initial state and re-probes after debounced changes',
    () async {
      final controller = StreamController<List<ConnectivityResult>>();
      var probes = 0;
      final service = ConnectivityService(
        probe: () async {
          probes++;
          return probes == 1 ? false : true;
        },
        connectivityStream: () => controller.stream,
      );

      final emissions = <bool>[];
      final subscription = service
          .watch(debounce: Duration.zero)
          .listen(emissions.add);
      // Let the initial async probe complete.
      await Future<void>.delayed(Duration.zero);
      expect(emissions, [false]);

      controller.add(const [ConnectivityResult.wifi]);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(emissions, [false, true]);

      await subscription.cancel();
      await controller.close();
    },
  );
}
