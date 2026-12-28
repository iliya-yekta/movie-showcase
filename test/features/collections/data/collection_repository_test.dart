import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:movie_showcase/core/database/app_database.dart';
import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/core/logging/app_logger.dart';
import 'package:movie_showcase/features/collections/data/datasources/collection_local_data_source.dart';
import 'package:movie_showcase/features/collections/data/repositories/collection_repository_impl.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';

void main() {
  late Database database;
  late CollectionRepositoryImpl repository;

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

  test('favorite can be added and removed', () async {
    expect(await repository.getIds(CollectionKind.favorite), isEmpty);

    final added = await repository.toggle(CollectionKind.favorite, 't01');
    expect(added, isTrue);
    expect(await repository.getIds(CollectionKind.favorite), {'t01'});
    expect(await repository.contains(CollectionKind.favorite, 't01'), isTrue);

    final removed = await repository.toggle(CollectionKind.favorite, 't01');
    expect(removed, isFalse);
    expect(await repository.getIds(CollectionKind.favorite), isEmpty);
  });

  test('watchlist is stored independently from favorites', () async {
    await repository.add(CollectionKind.favorite, 't02');
    await repository.add(CollectionKind.watchlist, 't02');
    await repository.add(CollectionKind.watchlist, 't03');

    expect(await repository.getIds(CollectionKind.favorite), {'t02'});
    expect(await repository.getIds(CollectionKind.watchlist), {'t02', 't03'});

    await repository.remove(CollectionKind.favorite, 't02');
    expect(await repository.getIds(CollectionKind.favorite), isEmpty);
    expect(await repository.getIds(CollectionKind.watchlist), {'t02', 't03'});
  });

  test(
    'explicit add is idempotent and remove of missing item is a no-op',
    () async {
      await repository.add(CollectionKind.favorite, 't05');
      await repository.add(CollectionKind.favorite, 't05'); // double tap
      expect(await repository.getIds(CollectionKind.favorite), {'t05'});

      await repository.remove(CollectionKind.favorite, 'does-not-exist');
      expect(await repository.getIds(CollectionKind.favorite), {'t05'});
    },
  );

  test('saved items are isolated per account_id', () async {
    await repository.add(CollectionKind.favorite, 't01');

    final otherUserRepo = CollectionRepositoryImpl(
      dataSource: CollectionLocalDataSource(
        databaseProvider: () async => database,
        accountId: 'another-account',
      ),
    );

    expect(await otherUserRepo.getIds(CollectionKind.favorite), isEmpty);
    await otherUserRepo.add(CollectionKind.favorite, 't09');
    expect(await repository.getIds(CollectionKind.favorite), {'t01'});
    expect(await otherUserRepo.getIds(CollectionKind.favorite), {'t09'});
  });

  test('SQLite errors are logged and surfaced as StorageFailure', () async {
    await database.close();

    expect(
      repository.getIds(CollectionKind.favorite),
      throwsA(isA<StorageFailure>()),
    );
    expect(
      repository.add(CollectionKind.watchlist, 't01'),
      throwsA(isA<StorageFailure>()),
    );
  });
}
