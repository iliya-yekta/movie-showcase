import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Layer: Core (Local database)
/// Purpose: Owns the single SQLite connection and schema definition used by
/// accounts, favorites, and watchlist tables.
///
/// - Android & iOS use the native `sqflite` plugin automatically.
/// - Windows, Linux & macOS require `sqflite_common_ffi` (`sqfliteFfiInit`), which
///   runs SQLite through FFI instead of a platform channel.
class AppDatabase {
  AppDatabase._();

  static Database? _database;

  /// Configures the FFI database factory on desktop platforms only.
  static Future<void> initialize() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  /// Lazily opens (or returns the already-open) app database file.
  static Future<Database> get instance async {
    final existing = _database;
    if (existing != null) return existing;

    await initialize();
    final directory = await getApplicationDocumentsDirectory();
    final databasePath = p.join(directory.path, 'movie_showcase.db');

    _database = await openDatabase(
      databasePath,
      version: 2,
      onCreate: (db, version) => createSchema(db),
      onUpgrade: (db, oldVersion, newVersion) => createSchema(db),
    );
    return _database!;
  }

  /// Creates app tables and indexes without deleting existing local data.
  ///
  /// Every statement uses `IF NOT EXISTS`, which makes this safe to call from
  /// both `onCreate` and `onUpgrade`. Note: if a future version adds *columns* to
  /// an existing table, add an explicit `ALTER TABLE` migration instead.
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

  /// Closes the connection (mainly used by tests or clean shutdown).
  static Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
