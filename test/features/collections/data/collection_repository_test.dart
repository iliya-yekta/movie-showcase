import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:movie_showcase/core/database/app_database.dart';
import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/features/collections/data/datasources/collection_local_data_source.dart';
import 'package:movie_showcase/features/collections/data/repositories/collection_repository_impl.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/entities/pending_sync_operation.dart';

import '../../../helpers/test_data.dart';

void main() {
  late Database database;
  late CollectionRepositoryImpl repository;

  final horizon = testTitleModel(uid: 't01', title: 'The Last Horizon');
  final harbor = testTitleModel(
    uid: 't02',
    title: 'Neon Harbor',
    type: 'series',
  );
  final odyssey = testTitleModel(uid: 't05', title: 'Odyssey');

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = await databaseFactory.openDatabase(inMemoryDatabasePath);
    await AppDatabase.createSchema(database);

    // Real SQL datasource + real repository implementation over an in-memory DB.
    final dataSource = CollectionLocalDataSource(
      databaseProvider: () async => database,
    );
    repository = CollectionRepositoryImpl(
      dataSource: dataSource,
      logger: AppLogger(debugMode: false),
    );
  });

  tearDown(() async => database.close());

  test(
    'favorite can be added and removed, queuing remote operations',
    () async {
      expect(await repository.getIds(CollectionKind.favorite), isEmpty);

      final added = await repository.toggle(CollectionKind.favorite, horizon);
      expect(added, isTrue);
      expect(await repository.getIds(CollectionKind.favorite), {'t01'});
      expect(await repository.contains(CollectionKind.favorite, 't01'), isTrue);

      final removed = await repository.toggle(CollectionKind.favorite, horizon);
      expect(removed, isFalse);
      expect(await repository.getIds(CollectionKind.favorite), isEmpty);

      final pending = await repository.getPendingOperations();
      expect(pending.map((op) => op.operation), [
        PendingOperation.add,
        PendingOperation.remove,
      ]);
      expect(pending.first.titleJson, contains('The Last Horizon'));
    },
  );

  test('saved items carry a full offline-readable title snapshot', () async {
    await repository.add(CollectionKind.favorite, horizon);

    final items = await repository.getItems(CollectionKind.favorite);
    expect(items, hasLength(1));
    expect(items.first.uid, 't01');
    expect(items.first.title?.title, 'The Last Horizon');
    expect(items.first.title?.type, 'movie');
    expect(items.first.title?.genres, ['Sci-Fi']);
  });

  test('watchlist is stored independently from favorites', () async {
    await repository.add(CollectionKind.favorite, harbor);
    await repository.add(CollectionKind.watchlist, harbor);
    await repository.add(CollectionKind.watchlist, odyssey);

    expect(await repository.getIds(CollectionKind.favorite), {'t02'});
    expect(await repository.getIds(CollectionKind.watchlist), {'t02', 't05'});

    await repository.remove(CollectionKind.favorite, 't02');
    expect(await repository.getIds(CollectionKind.favorite), isEmpty);
    expect(await repository.getIds(CollectionKind.watchlist), {'t02', 't05'});
  });

  test(
    'explicit add is idempotent and remove of missing item is a no-op',
    () async {
      await repository.add(CollectionKind.favorite, odyssey);
      await repository.add(CollectionKind.favorite, odyssey); // double tap
      expect(await repository.getIds(CollectionKind.favorite), {'t05'});

      await repository.remove(CollectionKind.favorite, 'does-not-exist');
      expect(await repository.getIds(CollectionKind.favorite), {'t05'});
    },
  );

  test('saved items are isolated per account_id', () async {
    await repository.add(CollectionKind.favorite, horizon);

    final otherUserRepo = CollectionRepositoryImpl(
      dataSource: CollectionLocalDataSource(
        databaseProvider: () async => database,
        accountId: 'another-account',
      ),
    );

    expect(await otherUserRepo.getIds(CollectionKind.favorite), isEmpty);
    await otherUserRepo.add(CollectionKind.favorite, odyssey);
    expect(await repository.getIds(CollectionKind.favorite), {'t01'});
    expect(await otherUserRepo.getIds(CollectionKind.favorite), {'t05'});
  });

  test(
    'markSynced removes only the specified operation from the queue',
    () async {
      await repository.add(CollectionKind.favorite, horizon);
      await repository.remove(CollectionKind.favorite, 't01');

      final pending = await repository.getPendingOperations();
      expect(pending, hasLength(2));

      await repository.markSynced(pending.first.id);
      final remaining = await repository.getPendingOperations();
      expect(remaining, hasLength(1));
      expect(remaining.first.operation, PendingOperation.remove);
    },
  );

  test(
    'legacy rows without a snapshot load with null title instead of crashing',
    () async {
      await database.insert('favorites', {
        'account_id': 'local-guest',
        'title_uid': 't99',
        'title_json': '',
      });

      final items = await repository.getItems(CollectionKind.favorite);
      expect(items, hasLength(1));
      expect(items.first.uid, 't99');
      expect(items.first.title, isNull);
    },
  );

  test('SQLite errors are logged and surfaced as StorageFailure', () async {
    await database.close();

    expect(
      repository.getIds(CollectionKind.favorite),
      throwsA(isA<StorageFailure>()),
    );
    expect(
      repository.add(CollectionKind.watchlist, horizon),
      throwsA(isA<StorageFailure>()),
    );
  });
}
