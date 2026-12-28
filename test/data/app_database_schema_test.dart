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
}
