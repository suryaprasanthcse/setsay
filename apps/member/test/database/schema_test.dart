import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotter_member/src/database/database.dart';

import 'support.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = openTestDatabase());
  tearDown(() => db.close());

  Future<List<QueryRow>> sql(String s) => db.customSelect(s).get();

  test(
    'schema v1 has exactly the six tables of MASTER_BLUEPRINT.md §7.3',
    () async {
      expect(db.schemaVersion, 1);
      final rows = await sql(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' ORDER BY name",
      );
      expect(rows.map((r) => r.read<String>('name')), [
        'exercise_cache',
        'flag_cache',
        'inbox',
        'local_set_versions',
        'outbox',
        'sync_state',
      ]);
    },
  );

  test('integer storage: no column is REAL (§7.1, principle 3)', () async {
    for (final table in db.allTables) {
      final cols = await sql('PRAGMA table_info(${table.actualTableName})');
      for (final c in cols) {
        final type = c.read<String>('type').toUpperCase();
        expect(
          type,
          isNot(anyOf(contains('REAL'), contains('FLOA'), contains('DOUB'))),
          reason: '${table.actualTableName}.${c.read<String>('name')}',
        );
      }
    }
  });

  test('foreign keys are on', () async {
    final rows = await sql('PRAGMA foreign_keys');
    expect(rows.single.read<int>('foreign_keys'), 1);
  });

  group('constraints', () {
    LocalSetRepository sets(AppDatabase d) => LocalSetRepository(d);

    test('an outbox row needs a version row', () async {
      await expectLater(
        db.customInsert(
          'INSERT INTO outbox (op_id, kind, entity_id, version_no, '
          'is_tombstone, payload, payload_sha256, created_at_client, '
          'eligible_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
          variables: [
            Variable('ghost'),
            Variable('set.version'),
            Variable('e'),
            Variable(1),
            Variable(0),
            Variable('{}'),
            Variable('0' * 64),
            Variable(0),
            Variable(0),
          ],
        ),
        throwsA(_constraint),
      );
    });

    test('a first version cannot name a base, a later one must', () async {
      final repo = sets(db);
      await expectLater(
        repo.save(
          setVersion(opId: 'a', baseOpId: 'x'),
          payload: payloadFor('a'),
        ),
        throwsA(_constraint),
      );
      await expectLater(
        repo.save(
          setVersion(opId: 'b', versionNo: 2, baseOpId: null),
          payload: payloadFor('b'),
        ),
        throwsA(_constraint),
      );
    });

    test('a reject reason exists exactly when the status is rejected', () async {
      final repo = sets(db);
      await repo.save(setVersion(opId: 'a'), payload: payloadFor('a'));
      await expectLater(
        db.customUpdate(
          "UPDATE local_set_versions SET status = 'rejected' WHERE op_id = 'a'",
        ),
        throwsA(_constraint),
      );
      await expectLater(
        db.customUpdate(
          "UPDATE local_set_versions SET reject_reason = 'deleted' WHERE op_id = 'a'",
        ),
        throwsA(_constraint),
      );
    });

    test('rejects unknown enum text', () async {
      final repo = sets(db);
      await repo.save(setVersion(opId: 'a'), payload: payloadFor('a'));
      for (final bad in [
        "UPDATE local_set_versions SET status = 'pending'",
        "UPDATE local_set_versions SET source = 'telepathy'",
        "UPDATE local_set_versions SET unit_entered = 'stone'",
      ]) {
        await expectLater(
          db.customUpdate(bad),
          throwsA(_constraint),
          reason: bad,
        );
      }
    });

    test(
      'sync_state is a single row, and the cursor cannot go negative',
      () async {
        await db.customInsert(
          'INSERT INTO sync_state (id, schema_version) VALUES (1, 1)',
        );
        await expectLater(
          db.customInsert(
            'INSERT INTO sync_state (id, schema_version) VALUES (2, 1)',
          ),
          throwsA(_constraint),
        );
        await expectLater(
          db.customUpdate('UPDATE sync_state SET pull_cursor = -1'),
          throwsA(_constraint),
        );
      },
    );

    test('flag_cache rows carry the fields their kind needs', () async {
      await expectLater(
        db.customInsert(
          "INSERT INTO flag_cache (kind, key, fetched_at) VALUES ('flag', 'k', 0)",
        ),
        throwsA(_constraint),
      );
      await expectLater(
        db.customInsert(
          "INSERT INTO flag_cache (kind, key, fetched_at) VALUES ('policy', 'android', 0)",
        ),
        throwsA(_constraint),
      );
    });

    test('inbox week_start must be an ISO date', () async {
      final repo = InboxRepository(db);
      await expectLater(
        repo.upsert(
          CheckinRecord(
            checkinId: 'c',
            coachId: 'k',
            weekStart: 'Monday',
            body: 'b',
            sentAt: DateTime.utc(2026),
            serverSeq: 1,
          ),
        ),
        throwsA(_constraint),
      );
    });
  });
}

/// An error from SQLite naming a failed CHECK or FOREIGN KEY constraint, so
/// a test cannot pass because of some unrelated failure.
final _constraint = predicate<Object>(
  (e) =>
      e.toString().contains('CHECK constraint failed') ||
      e.toString().contains('FOREIGN KEY constraint failed'),
  'a failed CHECK or FOREIGN KEY constraint',
);
