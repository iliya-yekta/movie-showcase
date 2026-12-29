import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/core/repositories/repository_mixin.dart';

class _TestRepository with RepositoryMixin {
  @override
  final AppLogger? logger = AppLogger(debugMode: false);

  Future<String> typedFailure() => guard(
    'typedFailure',
    () => throw const NetworkFailure('Offline', endpoint: '/titles'),
  );

  Future<String> unexpected({
    AppFailure Function(Object, StackTrace)? translate,
  }) => guard(
    'unexpected',
    () => throw StateError('boom'),
    context: {'table': 'favorites'},
    translate: translate,
  );
}

void main() {
  test('passes through already typed AppFailure unchanged', () async {
    final repo = _TestRepository();

    await expectLater(
      repo.typedFailure(),
      throwsA(
        isA<NetworkFailure>()
            .having((f) => f.message, 'message', 'Offline')
            .having((f) => f.endpoint, 'endpoint', '/titles'),
      ),
    );
  });

  test('translates unexpected errors to StorageFailure by default', () async {
    final repo = _TestRepository();

    await expectLater(repo.unexpected(), throwsA(isA<StorageFailure>()));
  });

  test('supports a custom failure translator', () async {
    final repo = _TestRepository();

    await expectLater(
      repo.unexpected(
        translate: (_, _) => const ParsingFailure('Could not read titles'),
      ),
      throwsA(isA<ParsingFailure>()),
    );
  });
}
