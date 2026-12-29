/// Layer: Data (DataSource implementation — SQLite)
/// Purpose: Executes the raw SQLite queries for user-saved Favorites/Watchlist
/// items and their pending remote-sync queue.
///
/// Every saved row stores a non-sensitive `title_json` snapshot captured when
/// the user saved the item, so offline lists remain readable even though the
/// catalog itself lives only on mockapi.io. All SQL lives ONLY here.
library;

import 'dart:convert';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:movie_showcase/core/database/app_database.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_item.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/domain/entities/pending_sync_operation.dart';
import 'package:movie_showcase/features/title/data/models/title_model.dart';
import 'package:movie_showcase/features/title/domain/entities/title.dart';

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

  /// Reads saved items with their offline title snapshots (null for legacy rows).
  Future<List<CollectionItem>> getItems(CollectionKind kind) async {
    final db = await _databaseProvider();
    final rows = await db.query(
      _tableFor(kind),
      where: 'account_id = ?',
      whereArgs: [accountId],
    );
    return [
      for (final row in rows)
        CollectionItem(
          uid: row['title_uid']! as String,
          title: _parseSnapshot(row['title_json'] as String?),
        ),
    ];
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

  /// Saves [title] and enqueues a remote `add` operation in one transaction,
  /// so local UI and remote mirror can never drift apart on a crash.
  Future<void> add(CollectionKind kind, Title title) async {
    final db = await _databaseProvider();
    final snapshot = _snapshotJson(title);
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.transaction((txn) async {
      await txn.insert(
        _tableFor(kind),
        {
          'account_id': accountId,
          'title_uid': title.uid,
          'title_json': snapshot,
          'updated_at': now,
        },
        // `replace` keeps double-taps / Undo safe and refreshes the snapshot.
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.insert('pending_sync', {
        'account_id': accountId,
        'kind': kind.name,
        'operation': PendingOperation.add.name,
        'title_uid': title.uid,
        'title_json': snapshot,
        'created_at': now,
      });
    });
  }

  /// Deletes the local row and enqueues a remote `remove` operation atomically.
  Future<void> remove(CollectionKind kind, String titleUid) async {
    final db = await _databaseProvider();
    await db.transaction((txn) async {
      await txn.delete(
        _tableFor(kind),
        where: 'account_id = ? AND title_uid = ?',
        whereArgs: [accountId, titleUid],
      );
      await txn.insert('pending_sync', {
        'account_id': accountId,
        'kind': kind.name,
        'operation': PendingOperation.remove.name,
        'title_uid': titleUid,
        'title_json': '',
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });
    });
  }

  /// Returns pending operations in creation order (add/remove order matters).
  Future<List<PendingSyncOperation>> getPendingOperations() async {
    final db = await _databaseProvider();
    final rows = await db.query(
      'pending_sync',
      where: 'account_id = ?',
      whereArgs: [accountId],
      orderBy: 'id ASC',
    );
    return [
      for (final row in rows)
        PendingSyncOperation(
          id: row['id']! as int,
          accountId: row['account_id']! as String,
          kind: CollectionKind.values.byName(row['kind']! as String),
          operation: PendingOperation.values.byName(
            row['operation']! as String,
          ),
          titleUid: row['title_uid']! as String,
          titleJson: row['title_json'] as String? ?? '',
          createdAt: row['created_at']! as int,
        ),
    ];
  }

  /// Deletes one operation after mockapi.io confirmed it.
  Future<void> deletePendingOperation(int id) async {
    final db = await _databaseProvider();
    await db.delete('pending_sync', where: 'id = ?', whereArgs: [id]);
  }

  /// Serializes a [Title] with Freezed's `toJson` (no manual field mapper).
  String _snapshotJson(Title title) {
    final snapshot = title is TitleModel
        ? title
        : TitleModel(
            uid: title.uid,
            title: title.title,
            type: title.type,
            year: title.year,
            releaseDate: title.releaseDate,
            rating: title.rating,
            voteCount: title.voteCount,
            runtime: title.runtime,
            seasons: title.seasons,
            genres: title.genres,
            tagline: title.tagline,
            overview: title.overview,
            poster: title.poster,
            backdrop: title.backdrop,
            cast: title.cast,
            creator: title.creator,
            maturity: title.maturity,
            isPopular: title.isPopular,
            isRecommended: title.isRecommended,
          );
    return jsonEncode(snapshot.toJson());
  }

  /// Returns `null` for empty or unreadable legacy snapshots instead of
  /// crashing the whole saved list.
  Title? _parseSnapshot(String? json) {
    if (json == null || json.isEmpty) return null;
    try {
      return TitleModel.fromJson(
        Map<String, dynamic>.from(jsonDecode(json) as Map),
      );
    } on Object {
      return null;
    }
  }
}
