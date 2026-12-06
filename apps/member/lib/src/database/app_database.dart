import 'package:drift/drift.dart';

import 'converters.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The member app's local store (MASTER_BLUEPRINT.md §7.3).
///
/// Schema version 1 is the C-M1 baseline (ORRERY_SPEC.md §9.1). To change the
/// schema: bump [schemaVersion], add the upgrade step to [migration], run
/// `dart run drift_dev schema dump lib/src/database/app_database.dart
/// drift_schemas`, regenerate the test helpers, and add
/// `corpus/history/local_v<N>.json`. See test/database/migration_test.dart.
@DriftDatabase(
  tables: [
    LocalSetVersions,
    Outbox,
    SyncState,
    ExerciseCache,
    Inbox,
    FlagCache,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Version 1 is the first schema, so there is nothing to upgrade from.
      throw StateError('No migration path from schema $from to $to.');
    },
    beforeOpen: (details) async {
      // SQLite leaves foreign keys off unless asked, on every connection.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
