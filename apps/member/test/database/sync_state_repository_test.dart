import 'package:flutter_test/flutter_test.dart';
import 'package:spotter_member/src/database/database.dart';

import 'support.dart';

void main() {
  late AppDatabase db;
  late SyncStateRepository repo;

  setUp(() {
    db = openTestDatabase();
    repo = SyncStateRepository(db);
  });
  tearDown(() => db.close());

  test('reads defaults before anything is recorded', () async {
    final s = await repo.read();
    expect(s.pullCursor, 0);
    expect(s.lastPushAt, isNull);
    expect(s.lastPullAt, isNull);
    expect(s.schemaVersion, isNull);
    expect(s.upgradeRequiredMessage, isNull);
  });

  test('records the pull cursor and the pull time', () async {
    final at = DateTime.utc(2026, 12, 7, 9);
    await repo.recordPull(at, cursor: 1234567890123);
    final s = await repo.read();
    expect(s.pullCursor, 1234567890123);
    expect(s.lastPullAt, at);
    expect(s.lastPushAt, isNull);
  });

  test('records the push time without touching the pull fields', () async {
    final pulled = DateTime.utc(2026, 12, 7, 9);
    final pushed = DateTime.utc(2026, 12, 7, 9, 5);
    await repo.recordPull(pulled, cursor: 10);
    await repo.recordPush(pushed);
    final s = await repo.read();
    expect(s.lastPushAt, pushed);
    expect(s.lastPullAt, pulled);
    expect(s.pullCursor, 10);
  });

  test('keeps the last upgrade_required message until cleared', () async {
    await repo.setUpgradeRequired('Please update to build 12.');
    expect(
      (await repo.read()).upgradeRequiredMessage,
      'Please update to build 12.',
    );

    await repo.setUpgradeRequired('Please update to build 13.');
    expect(
      (await repo.read()).upgradeRequiredMessage,
      'Please update to build 13.',
    );

    await repo.clearUpgradeRequired();
    expect((await repo.read()).upgradeRequiredMessage, isNull);
  });

  test('records the local schema version', () async {
    await repo.recordSchemaVersion();
    expect((await repo.read()).schemaVersion, db.schemaVersion);
    expect(db.schemaVersion, 1);
  });

  test('there is only ever one row', () async {
    await repo.recordPush(DateTime.utc(2026, 12, 7));
    await repo.recordPull(DateTime.utc(2026, 12, 7), cursor: 1);
    await repo.setUpgradeRequired('x');
    expect(await db.select(db.syncState).get(), hasLength(1));
  });
}
