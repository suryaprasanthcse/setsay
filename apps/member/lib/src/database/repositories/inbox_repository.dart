import 'package:drift/drift.dart';

import '../app_database.dart';

/// A delivered check-in.
class CheckinRecord {
  const CheckinRecord({
    required this.checkinId,
    required this.coachId,
    required this.weekStart,
    required this.body,
    required this.sentAt,
    required this.serverSeq,
  });

  final String checkinId;
  final String coachId;

  /// ISO date, `YYYY-MM-DD`.
  final String weekStart;
  final String body;
  final DateTime sentAt;
  final int serverSeq;
}

/// Delivered check-ins. Upserts by `checkin_id`, so applying the same page
/// twice changes nothing.
class InboxRepository {
  InboxRepository(this._db);

  final AppDatabase _db;

  Future<void> upsert(CheckinRecord c) => _db
      .into(_db.inbox)
      .insertOnConflictUpdate(
        InboxCompanion.insert(
          checkinId: c.checkinId,
          coachId: c.coachId,
          weekStart: c.weekStart,
          body: c.body,
          sentAt: c.sentAt,
          serverSeq: c.serverSeq,
        ),
      );

  Future<InboxRow?> byId(String checkinId) => (_db.select(
    _db.inbox,
  )..where((c) => c.checkinId.equals(checkinId))).getSingleOrNull();

  /// Newest first: `sent_at`, then `checkin_id`.
  Future<List<InboxRow>> all() {
    return (_db.select(_db.inbox)..orderBy([
          (c) => OrderingTerm.desc(c.sentAt),
          (c) => OrderingTerm.desc(c.checkinId),
        ]))
        .get();
  }
}
