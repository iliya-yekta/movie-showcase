import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class AppDatabase {
  AppDatabase._();
  static Database? _database;

  static Future<void> initialize() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  static Future<Database> get instance async {
    if (_database != null) return _database!;

    await initialize();
    final Directory directory = await getApplicationDocumentsDirectory();
    final databasePath = p.join(directory.path, 'movie_showcase.db');

    _database = await openDatabase(
      databasePath,
      version: 2,
      onCreate: (db, version) => createSchema(db),
      onUpgrade: (db, oldVersion, newVersion) => createSchema(db),
    );
    return _database!;
  }

  /// Creates the app tables without deleting any existing local data.
  static Future<void> createSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS favorites (
        account_id TEXT NOT NULL,
        title_uid TEXT NOT NULL,
        PRIMARY KEY (account_id, title_uid)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS watchlist (
        account_id TEXT NOT NULL,
        title_uid TEXT NOT NULL,
        PRIMARY KEY (account_id, title_uid)
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_favorites_account ON favorites(account_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_watchlist_account ON watchlist(account_id)',
    );
  }

  static Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
