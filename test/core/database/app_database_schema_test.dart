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

  test('creates the account schema with a required unique email', () async {
    await AppDatabase.createSchema(database);

    final columns = await database.rawQuery('PRAGMA table_info(accounts)');
    final emailColumn = columns.firstWhere(
      (column) => column['name'] == 'email',
    );
    expect(emailColumn['notnull'], 1);

    await database.insert('accounts', {
      'id': 'account-1',
      'name': 'Viewer',
      'email': 'viewer@example.test',
      'password': 'local-only',
    });

    await expectLater(
      database.insert('accounts', {
        'id': 'account-2',
        'name': 'Another Viewer',
        'email': 'viewer@example.test',
        'password': 'local-only',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test(
    'creates favorites and watchlist tables with composite primary keys',
    () async {
      await AppDatabase.createSchema(database);

      for (final table in ['favorites', 'watchlist']) {
        await database.insert(table, {
          'account_id': 'local-guest',
          'title_uid': 't01',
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

  test('running createSchema on an existing database preserves saved rows', () async {
    await AppDatabase.createSchema(database);
    await database.insert('favorites', {
      'account_id': 'local-guest',
      'title_uid': 't01',
    });

    // Mirrors onUpgrade calling createSchema: `IF NOT EXISTS` keeps data safe.
    await AppDatabase.createSchema(database);

    final rows = await database.query('favorites');
    expect(rows, hasLength(1));
  });
}
