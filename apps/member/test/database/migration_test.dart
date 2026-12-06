// C-M1: local (Drift) migrations (ORRERY_SPEC.md §9.1).
//
// Reproduce: `flutter test test/database/migration_test.dart`, in apps/member.
//
// Schema version 1 is the first schema, so the baseline has nothing to
// migrate yet. It checks that:
//   1. the committed dump drift_schemas/drift_schema_v1.json is what the app's
//      own code creates (a schema change without a new dump fails here);
//   2. a database built from the dump and filled from
//      corpus/history/local_v1.json opens with the app's code, validates, and
//      keeps every row (counts and per-row field checksums).
// When version 2 exists: add its dump, regenerate test/database/generated,
// add corpus/history/local_v2.json, and add the v1 -> v2 case below
// (`verifier.startAt(1)`, fill from local_v1.json, `migrateAndValidate(db, 2)`,
// then compare against the expected transformation).
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotter_member/src/database/database.dart';

import 'generated/schema.dart';

/// Primary-key columns of each table, to match fixture rows with stored rows.
const _keys = <String, List<String>>{
  'local_set_versions': ['op_id'],
  'outbox': ['op_id'],
  'sync_state': ['id'],
  'exercise_cache': ['exercise_id'],
  'inbox': ['checkin_id'],
  'flag_cache': ['kind', 'key'],
};

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('every schema version has a dump (missing-input otherwise)', () {
    final dumps = Directory('drift_schemas')
        .listSync()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.startsWith('drift_schema_v'))
        .toSet();
    final fixtures = Directory('../../corpus/history')
        .listSync()
        .map((f) => f.uri.pathSegments.last)
        .toSet();
    for (final v in GeneratedHelper.versions) {
      expect(dumps, contains('drift_schema_v$v.json'));
      expect(fixtures, contains('local_v$v.json'));
    }
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(GeneratedHelper.versions.last, db.schemaVersion);
  });

  test('v1: the app creates exactly the dumped schema', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 1);
  });

  test('v1: a filled database opens with the app code and keeps every row', () async {
    final fixture = jsonDecode(
      File('../../corpus/history/local_v1.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    expect(fixture['schema_version'], 1);
    final tables = (fixture['tables'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, (v as List<dynamic>).cast<Map<String, dynamic>>()),
    );
    expect(tables.keys.toSet(), _keys.keys.toSet());

    final schema = await verifier.schemaAt(1);
    _fill(schema.rawDatabase, tables);

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 1);

    // Read back with raw SQL so the check is independent of the app's mappers.
    for (final entry in tables.entries) {
      final expected = {
        for (final row in entry.value) _key(entry.key, row): _checksum(row),
      };
      final stored = await db.customSelect('SELECT * FROM ${entry.key}').get();
      final actual = {
        for (final row in stored)
          _key(entry.key, row.data): _checksum(row.data),
      };
      expect(
        stored,
        hasLength(entry.value.length),
        reason: '${entry.key} row count',
      );
      expect(actual, expected, reason: '${entry.key} row checksums');
    }

    // And through the repositories, as the app will read it.
    final sets = LocalSetRepository(db);
    expect(
      (await sets.versionsOfEntity('e1000000-0000-4000-8000-000000000001'))
          .map((v) => v.versionNo),
      [1, 2, 3],
    );
    expect(
      (await OutboxRepository(db).eligible(DateTime.utc(2027)))
          .map((o) => o.opId),
      [
        '0a000000-0000-4000-8000-000000000003',
        '0a000000-0000-4000-8000-000000000004',
      ],
    );
    expect((await SyncStateRepository(db).read()).pullCursor, 2);
    expect((await ExerciseCacheRepository(db).all()), hasLength(3));
    expect((await InboxRepository(db).all()).first.serverSeq, 9);
    expect(
      (await FlagCacheRepository(db).policy('android'))!.minSupportedBuild,
      1,
    );
  });
}

void _fill(dynamic raw, Map<String, List<Map<String, dynamic>>> tables) {
  // Parents first: outbox references local_set_versions.
  for (final table in _keys.keys) {
    for (final row in tables[table]!) {
      final cols = row.keys.toList();
      raw.execute(
        'INSERT INTO $table (${cols.map((c) => '"$c"').join(', ')}) '
        'VALUES (${List.filled(cols.length, '?').join(', ')})',
        [for (final c in cols) row[c]],
      );
    }
  }
}

String _key(String table, Map<String, dynamic> row) =>
    _keys[table]!.map((c) => '${row[c]}').join('|');

/// SHA-256 over the row's fields, sorted by column name, as JSON.
String _checksum(Map<String, dynamic> row) {
  final sorted = Map.fromEntries(
    row.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
  );
  return sha256.convert(utf8.encode(jsonEncode(sorted))).toString();
}
