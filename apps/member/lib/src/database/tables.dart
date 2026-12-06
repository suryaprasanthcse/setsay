// The six local tables (MASTER_BLUEPRINT.md §7.3), schema version 1.
//
// Storage rules (§7.1): ids are UUID text; loads are integer grams; RPE is in
// tenths; timestamps are integer UTC milliseconds; no REAL columns anywhere.
// Enum values are text and are fixed by `converters.dart`. CHECK constraints
// are written as literals because drift_dev reads them statically.
import 'package:drift/drift.dart';

import 'converters.dart';

/// The member's set versions plus a local status. Append-only: a change or a
/// delete is a new row. The only deletion is undo inside the 5 s window
/// (COMPILER_PIPELINE.md §13.1), done by `LocalSetRepository.undo`.
@DataClassName('LocalSetVersionRow')
@TableIndex(name: 'local_set_versions_entity', columns: {#entityId, #versionNo})
class LocalSetVersions extends Table {
  // Identity and lineage (§7.2 `set_versions`).
  TextColumn get opId => text()();
  TextColumn get entityId => text()();
  IntColumn get versionNo => integer()();
  TextColumn get baseOpId => text().nullable()();
  TextColumn get memberId => text()();

  // The set itself.
  TextColumn get exerciseId => text()();
  IntColumn get performedAt => integer().map(const EpochMsConverter())();
  IntColumn get setIndex => integer()();
  IntColumn get reps => integer()();
  IntColumn get loadG => integer().nullable()();
  TextColumn get unitEntered =>
      text().map(const WeightUnitConverter()).nullable()();
  BoolColumn get bodyweight => boolean()();
  IntColumn get addedLoadG => integer().nullable()();
  IntColumn get rpeTenths => integer().nullable()();
  IntColumn get rir => integer().nullable()();
  BoolColumn get eachSide => boolean()();

  // Provenance.
  TextColumn get source => text().map(const SetSourceConverter())();
  TextColumn get parserVersion => text()();

  /// Per-field confidence as canonical JSON, or null for manual entry.
  TextColumn get confidence => text().nullable()();
  BoolColumn get isTombstone => boolean()();

  // Server-assigned; null until the server has the version.
  IntColumn get serverSeq => integer().nullable()();
  IntColumn get receivedAt =>
      integer().map(const EpochMsConverter()).nullable()();

  // Local only.
  TextColumn get status => text().map(const LocalStatusConverter())();
  TextColumn get rejectReason =>
      text().map(const RejectReasonConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {opId};

  @override
  List<String> get customConstraints => [
    'CHECK (version_no >= 1)',
    'CHECK (set_index >= 1)',
    // First version has no base; every later one names its base (§13.6).
    'CHECK ((version_no = 1) = (base_op_id IS NULL))',
    "CHECK (status IN ('saved', 'committed', 'synced', 'rejected'))",
    // A reject reason exists exactly when the status is rejected.
    "CHECK ((status = 'rejected') = (reject_reason IS NOT NULL))",
    "CHECK (reject_reason IS NULL OR reject_reason IN ('not-owner', 'hash-mismatch', 'out-of-range', 'bad-base', 'deleted', 'server-error'))",
    "CHECK (unit_entered IS NULL OR unit_entered IN ('kg', 'lb'))",
    "CHECK (source IN ('voice', 'manual', 'voice+ai'))",
  ];
}

/// One row per operation not yet settled (COMPILER_PIPELINE.md §13.2). A row
/// leaves when the server answers applied, duplicate, or rejected with
/// retryable false.
@DataClassName('OutboxRow')
@TableIndex(name: 'outbox_eligible', columns: {#eligibleAt})
class Outbox extends Table {
  TextColumn get opId => text().references(LocalSetVersions, #opId)();
  TextColumn get kind => text().map(const OutboxKindConverter())();
  TextColumn get entityId => text()();
  IntColumn get versionNo => integer()();
  TextColumn get baseOpId => text().nullable()();
  BoolColumn get isTombstone => boolean()();

  /// Canonical JSON: sorted keys, no insignificant whitespace.
  TextColumn get payload => text()();

  /// Lower-case hex SHA-256 of the UTF-8 bytes of [payload].
  TextColumn get payloadSha256 => text()();
  IntColumn get createdAtClient => integer().map(const EpochMsConverter())();
  IntColumn get eligibleAt => integer().map(const EpochMsConverter())();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get lastAttemptAt =>
      integer().map(const EpochMsConverter()).nullable()();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {opId};

  @override
  List<String> get customConstraints => [
    'CHECK (version_no >= 1)',
    'CHECK (attempts >= 0)',
    "CHECK (kind IN ('set.version'))",
    'CHECK (length(payload_sha256) = 64)',
  ];
}

/// Exactly one row (`id` = 1): where sync stands (§13.4, §13.7, §13.8).
@DataClassName('SyncStateRow')
class SyncState extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Highest `server_seq` pulled; 0 before the first pull.
  IntColumn get pullCursor => integer().withDefault(const Constant(0))();
  IntColumn get lastPushAt =>
      integer().map(const EpochMsConverter()).nullable()();
  IntColumn get lastPullAt =>
      integer().map(const EpochMsConverter()).nullable()();

  /// The local database schema version, as sent in `client_info`.
  IntColumn get schemaVersion => integer()();

  /// The last `upgrade_required` message; null when sync is not paused.
  TextColumn get upgradeRequiredMessage => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (id = 1)',
    'CHECK (pull_cursor >= 0)',
  ];
}

/// Catalog and custom exercises with aliases, for the parser.
@DataClassName('ExerciseCacheRow')
class ExerciseCache extends Table {
  TextColumn get exerciseId => text()();
  TextColumn get canonicalName => text()();

  /// JSON array of strings.
  TextColumn get aliases => text().map(const StringListConverter())();
  TextColumn get equipment => text().nullable()();

  /// Null for the catalog; the member's id for a custom exercise.
  TextColumn get ownerId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {exerciseId};
}

/// Delivered check-ins (§7.2 `checkins_delivered`, member side).
@DataClassName('InboxRow')
class Inbox extends Table {
  TextColumn get checkinId => text()();
  TextColumn get coachId => text()();

  /// ISO date, `YYYY-MM-DD`.
  TextColumn get weekStart => text()();
  TextColumn get body => text()();
  IntColumn get sentAt => integer().map(const EpochMsConverter())();
  IntColumn get serverSeq => integer()();

  @override
  Set<Column<Object>> get primaryKey => {checkinId};

  @override
  List<String> get customConstraints => [
    "CHECK (week_start GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
  ];
}

/// Feature flags and client policy with their fetch time (§7.2
/// `feature_flags`, `client_policy`).
@DataClassName('FlagCacheRow')
class FlagCache extends Table {
  TextColumn get kind => text().map(const FlagKindConverter())();

  /// Flag key, or platform for a policy row.
  TextColumn get key => text()();

  // Flag rows.
  BoolColumn get enabled => boolean().nullable()();

  // Policy rows.
  IntColumn get minSupportedBuild => integer().nullable()();
  IntColumn get latestBuild => integer().nullable()();
  TextColumn get message => text().nullable()();

  /// The server's own `updated_at`, when it sends one.
  IntColumn get updatedAt =>
      integer().map(const EpochMsConverter()).nullable()();

  /// When this device fetched the row.
  IntColumn get fetchedAt => integer().map(const EpochMsConverter())();

  @override
  Set<Column<Object>> get primaryKey => {kind, key};

  @override
  List<String> get customConstraints => [
    "CHECK (kind IN ('flag', 'policy'))",
    "CHECK (kind <> 'flag' OR enabled IS NOT NULL)",
    "CHECK (kind <> 'policy' OR min_supported_build IS NOT NULL)",
  ];
}
