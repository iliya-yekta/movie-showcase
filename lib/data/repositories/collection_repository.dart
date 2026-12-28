import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../core/database/app_database.dart';

enum CollectionKind { favorite, watchlist }

/// SQLite-backed local collections for the current local profile.
/// The anonymous profile is used until account sign-in is implemented.
class CollectionRepository {
  CollectionRepository({Future<Database> Function()? databaseProvider})
    : _databaseProvider = databaseProvider ?? (() => AppDatabase.instance);

  static const localAccountId = 'local-guest';
  final Future<Database> Function() _databaseProvider;

  String _table(CollectionKind kind) => switch (kind) {
    CollectionKind.favorite => 'favorites',
    CollectionKind.watchlist => 'watchlist',
  };

  Future<Set<String>> getIds(CollectionKind kind) async {
    final db = await _databaseProvider();
    final rows = await db.query(
      _table(kind),
      columns: ['title_uid'],
      where: 'account_id = ?',
      whereArgs: [localAccountId],
    );
    return rows.map((row) => row['title_uid']! as String).toSet();
  }

  Future<bool> contains(CollectionKind kind, String titleUid) async {
    final db = await _databaseProvider();
    final rows = await db.query(
      _table(kind),
      columns: ['title_uid'],
      where: 'account_id = ? AND title_uid = ?',
      whereArgs: [localAccountId, titleUid],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> add(CollectionKind kind, String titleUid) async {
    final db = await _databaseProvider();
    await db.insert(_table(kind), {
      'account_id': localAccountId,
      'title_uid': titleUid,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> remove(CollectionKind kind, String titleUid) async {
    final db = await _databaseProvider();
    await db.delete(
      _table(kind),
      where: 'account_id = ? AND title_uid = ?',
      whereArgs: [localAccountId, titleUid],
    );
  }

  Future<bool> toggle(CollectionKind kind, String titleUid) async {
    final alreadyAdded = await contains(kind, titleUid);
    if (alreadyAdded) {
      await remove(kind, titleUid);
      return false;
    }
    await add(kind, titleUid);
    return true;
  }
}
