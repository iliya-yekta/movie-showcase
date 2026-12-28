/// Layer: Data (DataSource implementation — SQLite)
/// Purpose: Executes the raw SQLite queries for favorites and watchlist tables.
///
/// SQL details (table names, column names, conflict rules) live ONLY here, not in
/// the repository or UI, so schema changes have one obvious home.
library;

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:movie_showcase/core/database/app_database.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';

class CollectionLocalDataSource {
  CollectionLocalDataSource({
    Future<Database> Function()? databaseProvider,
    this.accountId = localGuestAccountId,
  }) : _databaseProvider = databaseProvider ?? (() => AppDatabase.instance);

  final Future<Database> Function() _databaseProvider;
  final String accountId;

  /// Maps domain [CollectionKind] to its physical SQLite table name.
  String _tableFor(CollectionKind kind) => switch (kind) {
    CollectionKind.favorite => 'favorites',
    CollectionKind.watchlist => 'watchlist',
  };

  Future<Set<String>> getIds(CollectionKind kind) async {
    final db = await _databaseProvider();
    final rows = await db.query(
      _tableFor(kind),
      columns: const ['title_uid'],
      where: 'account_id = ?',
      whereArgs: [accountId],
    );
    return {for (final row in rows) row['title_uid']! as String};
  }

  Future<bool> contains(CollectionKind kind, String titleUid) async {
    final db = await _databaseProvider();
    final rows = await db.query(
      _tableFor(kind),
      columns: const ['title_uid'],
      where: 'account_id = ? AND title_uid = ?',
      whereArgs: [accountId, titleUid],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> add(CollectionKind kind, String titleUid) async {
    final db = await _databaseProvider();
    await db.insert(
      _tableFor(kind),
      {'account_id': accountId, 'title_uid': titleUid},
      // `ignore` keeps double-taps / Undo safe: inserting an existing row does
      // not throw a UNIQUE constraint exception or duplicate the entry.
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> remove(CollectionKind kind, String titleUid) async {
    final db = await _databaseProvider();
    await db.delete(
      _tableFor(kind),
      where: 'account_id = ? AND title_uid = ?',
      whereArgs: [accountId, titleUid],
    );
  }
}
