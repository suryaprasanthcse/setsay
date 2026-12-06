import 'package:flutter_test/flutter_test.dart';
import 'package:spotter_member/src/database/database.dart';

import 'support.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late LocalSetRepository sets;
  late OutboxRepository outbox;

  setUp(() {
    db = openTestDatabase();
    clock = FakeClock();
    sets = LocalSetRepository(db, clock: clock.call);
    outbox = OutboxRepository(db);
  });
  tearDown(() => db.close());

  Future<void> save(String opId) =>
      sets.save(setVersion(opId: opId), payload: payloadFor(opId));

  test('an empty outbox has a count of 0 and no earliest time', () async {
    expect(await outbox.count(), 0);
    expect(await outbox.earliestEligibleAt(), isNull);
    expect(await outbox.eligible(clock()), isEmpty);
  });

  test('eligible returns only due rows, in eligible_at order', () async {
    await save('c');
    clock.advance(const Duration(seconds: 1));
    await save('a');
    clock.advance(const Duration(seconds: 1));
    await save('b');

    // c is due at +5 s, a at +6 s, b at +7 s from the start.
    final start = FakeClock().call();
    expect(
      await outbox.eligible(start.add(const Duration(seconds: 4))),
      isEmpty,
    );
    expect(
      (await outbox.eligible(start.add(const Duration(seconds: 6))))
          .map((o) => o.opId),
      ['c', 'a'],
    );
    expect(
      (await outbox.eligible(start.add(const Duration(seconds: 7))))
          .map((o) => o.opId),
      ['c', 'a', 'b'],
    );
    expect(
      await outbox.earliestEligibleAt(),
      start.add(const Duration(seconds: 5)),
    );
  });

  test('operations saved in the same instant keep op_id order', () async {
    await save('b');
    await save('a');
    final due = await outbox.eligible(clock().add(const Duration(seconds: 5)));
    expect(due.map((o) => o.opId), ['a', 'b']);
  });

  test('eligible honours the limit (a push carries at most 200)', () async {
    expect(maxPushBatch, 200);
    for (final id in ['a', 'b', 'c']) {
      await save(id);
    }
    final due = await outbox.eligible(
      clock().add(const Duration(seconds: 5)),
      limit: 2,
    );
    expect(due, hasLength(2));
  });

  test('recordAttempt counts attempts and keeps the last error', () async {
    await save('op1');
    final at = clock().add(const Duration(minutes: 1));

    expect(await outbox.recordAttempt('op1', at: at, error: 'timeout'), isTrue);
    expect(
      await outbox.recordAttempt(
        'op1',
        at: at.add(const Duration(seconds: 2)),
        error: 'server-error',
        nextEligibleAt: at.add(const Duration(seconds: 4)),
      ),
      isTrue,
    );

    final row = (await outbox.byOpId('op1'))!;
    expect(row.attempts, 2);
    expect(row.lastAttemptAt, at.add(const Duration(seconds: 2)));
    expect(row.lastError, 'server-error');
    expect(row.eligibleAt, at.add(const Duration(seconds: 4)));
  });

  test('recordAttempt leaves eligible_at alone unless told to', () async {
    await save('op1');
    final before = (await outbox.byOpId('op1'))!.eligibleAt;
    await outbox.recordAttempt('op1', at: clock(), error: 'offline');
    expect((await outbox.byOpId('op1'))!.eligibleAt, before);
  });

  test('recordAttempt on a settled op returns false', () async {
    expect(
      await outbox.recordAttempt('gone', at: clock(), error: 'x'),
      isFalse,
    );
  });
}
