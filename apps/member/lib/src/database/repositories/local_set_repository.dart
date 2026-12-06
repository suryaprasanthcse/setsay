import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';
import 'clock.dart';

/// How long undo is available after a Save (COMPILER_PIPELINE.md §13.1).
const Duration undoWindow = Duration(seconds: 5);

/// The fields of one set version (MASTER_BLUEPRINT.md §7.2 `set_versions`),
/// without the server-assigned or local-only ones.
class SetVersionData {
  const SetVersionData({
    required this.opId,
    required this.entityId,
    required this.versionNo,
    required this.baseOpId,
    required this.memberId,
    required this.exerciseId,
    required this.performedAt,
    required this.setIndex,
    required this.reps,
    required this.loadG,
    required this.unitEntered,
    required this.bodyweight,
    required this.addedLoadG,
    required this.rpeTenths,
    required this.rir,
    required this.eachSide,
    required this.source,
    required this.parserVersion,
    required this.confidence,
    required this.isTombstone,
  });

  final String opId;
  final String entityId;
  final int versionNo;
  final String? baseOpId;
  final String memberId;
  final String exerciseId;
  final DateTime performedAt;
  final int setIndex;
  final int reps;
  final int? loadG;
  final WeightUnit? unitEntered;
  final bool bodyweight;
  final int? addedLoadG;
  final int? rpeTenths;
  final int? rir;
  final bool eachSide;
  final SetSource source;
  final String parserVersion;

  /// Per-field confidence as canonical JSON; null for manual entry.
  final String? confidence;
  final bool isTombstone;

  LocalSetVersionsCompanion _toCompanion({
    required LocalStatus status,
    RejectReason? rejectReason,
    int? serverSeq,
    DateTime? receivedAt,
  }) => LocalSetVersionsCompanion.insert(
    opId: opId,
    entityId: entityId,
    versionNo: versionNo,
    baseOpId: Value(baseOpId),
    memberId: memberId,
    exerciseId: exerciseId,
    performedAt: performedAt,
    setIndex: setIndex,
    reps: reps,
    loadG: Value(loadG),
    unitEntered: Value(unitEntered),
    bodyweight: bodyweight,
    addedLoadG: Value(addedLoadG),
    rpeTenths: Value(rpeTenths),
    rir: Value(rir),
    eachSide: eachSide,
    source: source,
    parserVersion: parserVersion,
    confidence: Value(confidence),
    isTombstone: isTombstone,
    serverSeq: Value(serverSeq),
    receivedAt: Value(receivedAt),
    status: status,
    rejectReason: Value(rejectReason),
  );
}

/// What [LocalSetRepository.save] returns.
class SaveReceipt {
  const SaveReceipt({required this.opId, required this.eligibleAt});
  final String opId;

  /// When the operation may leave the phone; undo ends here.
  final DateTime eligibleAt;
}

/// Set versions and their local status, plus the transactions that tie them
/// to the outbox (COMPILER_PIPELINE.md §13.1). No sync logic: it never talks
/// to the network and never decides what to send.
class LocalSetRepository {
  LocalSetRepository(this._db, {this.clock = systemClock});

  final AppDatabase _db;

  /// Source of "now"; tests pass a fixed one.
  final Clock clock;

  /// SHA-256 of [payload]'s UTF-8 bytes, lower-case hex.
  static String sha256Hex(String payload) =>
      sha256.convert(utf8.encode(payload)).toString();

  /// Save: one transaction that inserts the version with status `saved` and
  /// its outbox row with `eligible_at = now + 5 s` (§13.1).
  ///
  /// [payload] is the canonical JSON of the operation; the hash is computed
  /// here so a row cannot disagree with its hash.
  Future<SaveReceipt> save(SetVersionData version, {required String payload}) {
    return _db.transaction(() async {
      final now = clock();
      final eligibleAt = now.add(undoWindow);
      await _db
          .into(_db.localSetVersions)
          .insert(version._toCompanion(status: LocalStatus.saved));
      await _db
          .into(_db.outbox)
          .insert(
            OutboxCompanion.insert(
              opId: version.opId,
              kind: OutboxKind.setVersion,
              entityId: version.entityId,
              versionNo: version.versionNo,
              baseOpId: Value(version.baseOpId),
              isTombstone: version.isTombstone,
              payload: payload,
              payloadSha256: sha256Hex(payload),
              createdAtClient: now,
              eligibleAt: eligibleAt,
            ),
          );
      return SaveReceipt(opId: version.opId, eligibleAt: eligibleAt);
    });
  }

  /// Undo: deletes the version and its outbox row in one transaction, but only
  /// while the operation is still `saved` and `eligible_at` is in the future.
  /// Returns false, changing nothing, otherwise.
  Future<bool> undo(String opId) {
    return _db.transaction(() async {
      final queued = await (_db.select(
        _db.outbox,
      )..where((o) => o.opId.equals(opId))).getSingleOrNull();
      final local = await byOpId(opId);
      if (queued == null || local == null) return false;
      if (local.status != LocalStatus.saved) return false;
      if (!clock().isBefore(queued.eligibleAt)) return false;
      await (_db.delete(_db.outbox)..where((o) => o.opId.equals(opId))).go();
      await (_db.delete(
        _db.localSetVersions,
      )..where((v) => v.opId.equals(opId))).go();
      return true;
    });
  }

  /// Moves every `saved` version whose undo window has ended to `committed`.
  /// Returns how many changed. Safe to call at start-up and on a timer.
  Future<int> commitExpired() {
    final nowMs = clock().toUtc().millisecondsSinceEpoch;
    final expired = _db.selectOnly(_db.outbox)
      ..addColumns([_db.outbox.opId])
      ..where(_db.outbox.eligibleAt.isSmallerOrEqualValue(nowMs));
    return (_db.update(_db.localSetVersions)..where(
          (v) =>
              v.status.equalsValue(LocalStatus.saved) &
              v.opId.isInQuery(expired),
        ))
        .write(
          const LocalSetVersionsCompanion(status: Value(LocalStatus.committed)),
        );
  }

  /// The server holds this version (applied or duplicate): status `synced`,
  /// server order recorded, outbox row removed, in one transaction.
  /// Returns false if the version is unknown.
  Future<bool> markSynced(String opId, {required int serverSeq}) {
    return _settle(
      opId,
      LocalSetVersionsCompanion(
        status: const Value(LocalStatus.synced),
        rejectReason: const Value(null),
        serverSeq: Value(serverSeq),
      ),
    );
  }

  /// The server refused this version for good (retryable false): status
  /// `rejected` with [reason], outbox row removed. The version row stays so
  /// the member can see it. Returns false if the version is unknown.
  Future<bool> markRejected(String opId, RejectReason reason) {
    return _settle(
      opId,
      LocalSetVersionsCompanion(
        status: const Value(LocalStatus.rejected),
        rejectReason: Value(reason),
      ),
    );
  }

  Future<bool> _settle(String opId, LocalSetVersionsCompanion change) {
    return _db.transaction(() async {
      final changed = await (_db.update(
        _db.localSetVersions,
      )..where((v) => v.opId.equals(opId))).write(change);
      await (_db.delete(_db.outbox)..where((o) => o.opId.equals(opId))).go();
      return changed > 0;
    });
  }

  /// Stores a version the server sent (a pull), keyed by `op_id`, so applying
  /// the same page twice changes nothing (§13.4). Leaves the outbox alone.
  Future<void> upsertServerVersion(
    SetVersionData version, {
    required int serverSeq,
    required DateTime receivedAt,
  }) {
    final row = version._toCompanion(
      status: LocalStatus.synced,
      serverSeq: serverSeq,
      receivedAt: receivedAt,
    );
    return _db
        .into(_db.localSetVersions)
        .insert(
          row,
          onConflict: DoUpdate((_) => row, target: [_db.localSetVersions.opId]),
        );
  }

  Future<LocalSetVersionRow?> byOpId(String opId) => (_db.select(
    _db.localSetVersions,
  )..where((v) => v.opId.equals(opId))).getSingleOrNull();

  /// All versions of one entity: lowest `version_no` first; versions with the
  /// same number (two devices on one base) by `server_seq`, unsynced last.
  Future<List<LocalSetVersionRow>> versionsOfEntity(String entityId) {
    return (_db.select(_db.localSetVersions)
          ..where((v) => v.entityId.equals(entityId))
          ..orderBy([
            (v) => OrderingTerm.asc(v.versionNo),
            (v) => OrderingTerm(
              expression: v.serverSeq.isNull(),
              mode: OrderingMode.asc,
            ),
            (v) => OrderingTerm.asc(v.serverSeq),
            (v) => OrderingTerm.asc(v.opId),
          ]))
        .get();
  }

  /// Every stored version, by `performed_at` then `set_index` then `op_id`.
  Future<List<LocalSetVersionRow>> allVersions() {
    return (_db.select(_db.localSetVersions)..orderBy([
          (v) => OrderingTerm.asc(v.performedAt),
          (v) => OrderingTerm.asc(v.setIndex),
          (v) => OrderingTerm.asc(v.opId),
        ]))
        .get();
  }

  Future<List<LocalSetVersionRow>> withStatus(LocalStatus status) {
    return (_db.select(_db.localSetVersions)
          ..where((v) => v.status.equalsValue(status))
          ..orderBy([(v) => OrderingTerm.asc(v.opId)]))
        .get();
  }
}
