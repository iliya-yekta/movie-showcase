import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Layer: Core (Local database)
/// Purpose: Owns the single SQLite connection and schema used ONLY for
/// user-saved Favorites/Watchlist items plus their pending remote-sync queue.
///
/// Catalog titles and accounts are remote-only (mockapi.io) and are never
/// written to this database.
///
/// - Android & iOS use the native `sqflite` plugin automatically.
/// - Windows, Linux & macOS require `sqflite_common_ffi` (`sqfliteFfiInit`), which
///   runs SQLite through FFI instead of a platform channel.
class AppDatabase {
  AppDatabase._();

  static Database? _database;

  /// Current schema version.
  ///
  /// v2 had `accounts`, `favorites(account_id, title_uid)`, `watchlist(...)`.
  /// v3 removes local `accounts` (remote-only now), adds a non-sensitive
  /// `title_json` snapshot to each saved row so offline favorites remain
  /// readable, and adds `pending_sync` for offline add/remove operations.
  static const schemaVersion = 3;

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
      version: schemaVersion,
      onCreate: (db, version) => createSchema(db),
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          await migrateToV3(db);
        }
        await createSchema(db);
      },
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
      CREATE TABLE IF NOT EXISTS favorites (
        account_id TEXT NOT NULL,
        title_uid TEXT NOT NULL,
        title_json TEXT NOT NULL DEFAULT '',
        updated_at INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (account_id, title_uid)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS watchlist (
        account_id TEXT NOT NULL,
        title_uid TEXT NOT NULL,
        title_json TEXT NOT NULL DEFAULT '',
        updated_at INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (account_id, title_uid)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pending_sync (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        account_id TEXT NOT NULL,
        kind TEXT NOT NULL,
        operation TEXT NOT NULL,
        title_uid TEXT NOT NULL,
        title_json TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_favorites_account ON favorites(account_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_watchlist_account ON watchlist(account_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_pending_sync_account ON pending_sync(account_id)',
    );
  }

  /// Non-destructive v2 → v3 migration: preserves saved favorites/watchlist UIDs,
  /// adds nullable-compatible snapshot columns, and removes local account rows
  /// (passwords must not live on the device now that accounts are remote).
  static Future<void> migrateToV3(DatabaseExecutor db) async {
    for (final table in const ['favorites', 'watchlist']) {
      await _addColumnIfMissing(
        db,
        table: table,
        column: 'title_json',
        definition: "title_json TEXT NOT NULL DEFAULT ''",
      );
      await _addColumnIfMissing(
        db,
        table: table,
        column: 'updated_at',
        definition: 'updated_at INTEGER NOT NULL DEFAULT 0',
      );
    }
    await db.execute('DROP TABLE IF EXISTS accounts');
  }

  /// Adds one column to [table] only when it is not already present.
  static Future<void> _addColumnIfMissing(
    DatabaseExecutor db, {
    required String table,
    required String column,
    required String definition,
  }) async {
    final info = await db.rawQuery('PRAGMA table_info($table)');
    final exists = info.any((row) => row['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $definition');
    }
  }

  /// Closes the connection (mainly used by tests or clean shutdown).
  static Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
