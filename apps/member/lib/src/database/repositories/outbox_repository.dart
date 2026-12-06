import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';

/// Most operations one push may carry (COMPILER_PIPELINE.md §13.3).
const int maxPushBatch = 200;

/// Read access to the outbox and bookkeeping for failed attempts. Rows are
/// added by `LocalSetRepository.save` and removed when settled there; this
/// class decides nothing about when or how to send.
class OutboxRepository {
  OutboxRepository(this._db);

  final AppDatabase _db;

  Future<OutboxRow?> byOpId(String opId) => (_db.select(
    _db.outbox,
  )..where((o) => o.opId.equals(opId))).getSingleOrNull();

  Future<int> count() async {
    final n = _db.outbox.opId.count();
    final row = await (_db.selectOnly(_db.outbox)..addColumns([n])).getSingle();
    return row.read(n) ?? 0;
  }

  /// Operations whose `eligible_at` is at or before [now], in send order:
  /// `eligible_at`, then `created_at_client`, then `op_id` (§13.2).
  Future<List<OutboxRow>> eligible(DateTime now, {int limit = maxPushBatch}) {
    final nowMs = now.toUtc().millisecondsSinceEpoch;
    return (_db.select(_db.outbox)
          ..where((o) => o.eligibleAt.isSmallerOrEqualValue(nowMs))
          ..orderBy([
            (o) => OrderingTerm.asc(o.eligibleAt),
            (o) => OrderingTerm.asc(o.createdAtClient),
            (o) => OrderingTerm.asc(o.opId),
          ])
          ..limit(limit))
        .get();
  }

  /// The soonest `eligible_at` of any queued operation, or null if empty.
  Future<DateTime?> earliestEligibleAt() async {
    final soonest = _db.outbox.eligibleAt.min();
    final row = await (_db.selectOnly(
      _db.outbox,
    )..addColumns([soonest])).getSingle();
    final ms = row.read(soonest);
    return ms == null ? null : const EpochMsConverter().fromSql(ms);
  }

  /// Records a failed send: `attempts` + 1, `last_attempt_at`, `last_error`.
  /// If [nextEligibleAt] is given the operation is rescheduled to it. Returns
  /// false if the operation is no longer queued.
  Future<bool> recordAttempt(
    String opId, {
    required DateTime at,
    required String error,
    DateTime? nextEligibleAt,
  }) {
    return _db.transaction(() async {
      final current = await byOpId(opId);
      if (current == null) return false;
      await (_db.update(_db.outbox)..where((o) => o.opId.equals(opId))).write(
        OutboxCompanion(
          attempts: Value(current.attempts + 1),
          lastAttemptAt: Value(at),
          lastError: Value(error),
          eligibleAt: nextEligibleAt == null
              ? const Value.absent()
              : Value(nextEligibleAt),
        ),
      );
      return true;
    });
  }
}
