import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:movie_showcase/data/repositories/collection_repository.dart';

void main() {
  late Database database;
  late CollectionRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = await databaseFactory.openDatabase(inMemoryDatabasePath);
    await database.execute(
      'CREATE TABLE favorites (account_id TEXT NOT NULL, title_uid TEXT NOT NULL, PRIMARY KEY (account_id, title_uid))',
    );
    await database.execute(
      'CREATE TABLE watchlist (account_id TEXT NOT NULL, title_uid TEXT NOT NULL, PRIMARY KEY (account_id, title_uid))',
    );
    repository = CollectionRepository(databaseProvider: () async => database);
  });

  tearDown(() async => database.close());

  test('favorite can be added and removed', () async {
    final added = await repository.toggle(CollectionKind.favorite, 't01');
    expect(added, isTrue);
    expect(await repository.getIds(CollectionKind.favorite), contains('t01'));

    final removed = await repository.toggle(CollectionKind.favorite, 't01');
    expect(removed, isFalse);
    expect(await repository.getIds(CollectionKind.favorite), isEmpty);
  });

  test('watchlist can be added and removed independently', () async {
    await repository.toggle(CollectionKind.watchlist, 't05');
    await repository.toggle(CollectionKind.favorite, 't01');

    expect(await repository.getIds(CollectionKind.watchlist), contains('t05'));
    await repository.remove(CollectionKind.watchlist, 't05');

    expect(await repository.getIds(CollectionKind.watchlist), isEmpty);
    expect(await repository.getIds(CollectionKind.favorite), contains('t01'));
  });

  test('duplicate add is idempotent', () async {
    await repository.add(CollectionKind.favorite, 't01');
    await repository.add(CollectionKind.favorite, 't01');

    expect(await repository.getIds(CollectionKind.favorite), {'t01'});
  });
}
