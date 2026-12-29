import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:movie_showcase/core/database/app_database.dart';

void main() {
  late Database database;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = await databaseFactory.openDatabase(inMemoryDatabasePath);
  });

  tearDown(() async => database.close());

  test('creates only favorites, watchlist, and pending_sync (no local catalog/accounts)', () async {
    await AppDatabase.createSchema(database);

    final tables = await database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'",
    );
    final names = tables.map((row) => row['name']).toSet();
    expect(names, {'favorites', 'watchlist', 'pending_sync'});
    expect(AppDatabase.schemaVersion, 3);
  });

  test(
    'favorites and watchlist have snapshot columns and composite primary keys',
    () async {
      await AppDatabase.createSchema(database);

      for (final table in ['favorites', 'watchlist']) {
        final columns = await database.rawQuery('PRAGMA table_info($table)');
        expect(
          columns.map((c) => c['name']),
          containsAll(['account_id', 'title_uid', 'title_json', 'updated_at']),
        );

        await database.insert(table, {
          'account_id': 'local-guest',
          'title_uid': 't01',
          'title_json': '{"uid":"t01"}',
        });

        // Same (account_id, title_uid) pair cannot be inserted twice.
        await expectLater(
          database.insert(table, {
            'account_id': 'local-guest',
            'title_uid': 't01',
          }),
          throwsA(isA<DatabaseException>()),
        );

        // A different account CAN save the same title.
        await database.insert(table, {
          'account_id': 'acc-1',
          'title_uid': 't01',
        });
      }
    },
  );

  test('pending_sync tracks queued remote operations', () async {
    await AppDatabase.createSchema(database);

    await database.insert('pending_sync', {
      'account_id': 'local-guest',
      'kind': 'favorite',
      'operation': 'add',
      'title_uid': 't01',
      'title_json': '{"uid":"t01"}',
      'created_at': 1000,
    });

    final rows = await database.query('pending_sync');
    expect(rows, hasLength(1));
    expect(rows.first['operation'], 'add');
  });

  test('running createSchema on an existing database preserves saved rows', () async {
    await AppDatabase.createSchema(database);
    await database.insert('favorites', {
      'account_id': 'local-guest',
      'title_uid': 't01',
      'title_json': '{"uid":"t01"}',
    });

    // Mirrors onUpgrade calling createSchema: `IF NOT EXISTS` keeps data safe.
    await AppDatabase.createSchema(database);

    final rows = await database.query('favorites');
    expect(rows, hasLength(1));
  });

  test(
    'v2 → v3 migration preserves saved IDs, adds snapshots, drops accounts',
    () async {
      // Recreate a v2-shaped database before upgrading.
      await database.execute('''
      CREATE TABLE accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');
      await database.execute('''
      CREATE TABLE favorites (
        account_id TEXT NOT NULL,
        title_uid TEXT NOT NULL,
        PRIMARY KEY (account_id, title_uid)
      )
    ''');
      await database.execute('''
      CREATE TABLE watchlist (
        account_id TEXT NOT NULL,
        title_uid TEXT NOT NULL,
        PRIMARY KEY (account_id, title_uid)
      )
    ''');
      await database.insert('accounts', {
        'id': 'acc-1',
        'name': 'Viewer',
        'email': 'viewer@example.test',
        'password': 'secret',
      });
      await database.insert('favorites', {
        'account_id': 'local-guest',
        'title_uid': 't01',
      });
      await database.insert('watchlist', {
        'account_id': 'local-guest',
        'title_uid': 't02',
      });

      await AppDatabase.migrateToV3(database);
      await AppDatabase.createSchema(database);

      final tables = await database.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'",
      );
      expect(tables.map((t) => t['name']), isNot(contains('accounts')));

      final favorites = await database.query('favorites');
      expect(favorites, hasLength(1));
      expect(favorites.first['title_uid'], 't01');
      expect(favorites.first['title_json'], '');

      final watchlist = await database.query('watchlist');
      expect(watchlist, hasLength(1));
      expect(watchlist.first['title_uid'], 't02');
    },
  );
}
