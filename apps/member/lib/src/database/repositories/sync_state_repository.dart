import 'package:drift/drift.dart';

import '../app_database.dart';

/// A snapshot of the single `sync_state` row.
class SyncStateData {
  const SyncStateData({
    required this.pullCursor,
    required this.lastPushAt,
    required this.lastPullAt,
    required this.schemaVersion,
    required this.upgradeRequiredMessage,
  });

  /// What a fresh install reads before anything has been recorded.
  const SyncStateData.initial()
    : pullCursor = 0,
      lastPushAt = null,
      lastPullAt = null,
      schemaVersion = null,
      upgradeRequiredMessage = null;

  final int pullCursor;
  final DateTime? lastPushAt;
  final DateTime? lastPullAt;
  final int? schemaVersion;
  final String? upgradeRequiredMessage;
}

/// Pull cursor, last push and pull times, schema version and the last
/// `upgrade_required` message. Stores what it is told; the sync engine
/// (WP08) decides what to record and when.
class SyncStateRepository {
  SyncStateRepository(this._db);

  final AppDatabase _db;

  Future<SyncStateData> read() async {
    final row = await _db.select(_db.syncState).getSingleOrNull();
    if (row == null) return const SyncStateData.initial();
    return SyncStateData(
      pullCursor: row.pullCursor,
      lastPushAt: row.lastPushAt,
      lastPullAt: row.lastPullAt,
      schemaVersion: row.schemaVersion,
      upgradeRequiredMessage: row.upgradeRequiredMessage,
    );
  }

  /// Stores the local schema version that `client_info` will report.
  Future<void> recordSchemaVersion([int? version]) => _write(
    SyncStateCompanion(schemaVersion: Value(version ?? _db.schemaVersion)),
  );

  Future<void> recordPush(DateTime at) =>
      _write(SyncStateCompanion(lastPushAt: Value(at)));

  /// Records a completed pull page: the new cursor and the time.
  Future<void> recordPull(DateTime at, {required int cursor}) => _write(
    SyncStateCompanion(pullCursor: Value(cursor), lastPullAt: Value(at)),
  );

  Future<void> setUpgradeRequired(String message) =>
      _write(SyncStateCompanion(upgradeRequiredMessage: Value(message)));

  Future<void> clearUpgradeRequired() =>
      _write(const SyncStateCompanion(upgradeRequiredMessage: Value(null)));

  /// Creates the row on first use, then applies [change].
  Future<void> _write(SyncStateCompanion change) {
    return _db.transaction(() async {
      await _db
          .into(_db.syncState)
          .insert(
            SyncStateCompanion.insert(schemaVersion: _db.schemaVersion),
            mode: InsertMode.insertOrIgnore,
          );
      await (_db.update(
        _db.syncState,
      )..where((s) => s.id.equals(1))).write(change);
    });
  }
}
