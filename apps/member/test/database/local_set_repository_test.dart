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

  group('save (COMPILER_PIPELINE.md §13.1)', () {
    test(
      'inserts a saved version and an outbox row eligible 5 s later',
      () async {
        final receipt = await sets.save(
          setVersion(opId: 'op1'),
          payload: payloadFor('op1'),
        );

        expect(receipt.eligibleAt, clock().add(const Duration(seconds: 5)));
        final local = await sets.byOpId('op1');
        expect(local!.status, LocalStatus.saved);
        expect(local.serverSeq, isNull);
        final queued = await outbox.byOpId('op1');
        expect(queued!.kind, OutboxKind.setVersion);
        expect(queued.entityId, 'e-op1');
        expect(queued.versionNo, 1);
        expect(queued.baseOpId, isNull);
        expect(queued.isTombstone, isFalse);
        expect(queued.payload, payloadFor('op1'));
        expect(queued.createdAtClient, clock());
        expect(queued.eligibleAt, receipt.eligibleAt);
        expect(queued.attempts, 0);
        expect(queued.lastAttemptAt, isNull);
        expect(queued.lastError, isNull);
      },
    );

    test('stores the SHA-256 of the payload bytes', () async {
      await sets.save(setVersion(opId: 'op1'), payload: 'abc');
      final queued = await outbox.byOpId('op1');
      // Well-known SHA-256 test vector for "abc".
      expect(
        queued!.payloadSha256,
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });

    test(
      'is one transaction: a failing outbox insert leaves no version',
      () async {
        // The version insert succeeds, then the outbox insert is made to fail.
        await db.customStatement(
          'CREATE TRIGGER fail_outbox BEFORE INSERT ON outbox '
          "BEGIN SELECT RAISE(ABORT, 'boom'); END",
        );
        await expectLater(
          sets.save(setVersion(opId: 'op1'), payload: payloadFor('op1')),
          throwsA(predicate((e) => e.toString().contains('boom'))),
        );
        expect(await sets.allVersions(), isEmpty);
        expect(await outbox.count(), 0);
      },
    );

    test(
      'round-trips every field, including integer load and RPE tenths',
      () async {
        final v = SetVersionData(
          opId: 'op1',
          entityId: 'ent',
          versionNo: 1,
          baseOpId: null,
          memberId: memberId,
          exerciseId: exerciseId,
          performedAt: DateTime.utc(2026, 12, 7, 8, 30, 15, 250),
          setIndex: 3,
          reps: 8,
          loadG: 62500,
          unitEntered: WeightUnit.lb,
          bodyweight: true,
          addedLoadG: 10000,
          rpeTenths: 85,
          rir: 2,
          eachSide: true,
          source: SetSource.voiceAi,
          parserVersion: '1.2.3',
          confidence: '{"load":"low"}',
          isTombstone: false,
        );
        await sets.save(v, payload: payloadFor('op1'));
        final r = (await sets.byOpId('op1'))!;
        expect(r.performedAt, DateTime.utc(2026, 12, 7, 8, 30, 15, 250));
        expect(r.setIndex, 3);
        expect(r.reps, 8);
        expect(r.loadG, 62500);
        expect(r.unitEntered, WeightUnit.lb);
        expect(r.bodyweight, isTrue);
        expect(r.addedLoadG, 10000);
        expect(r.rpeTenths, 85);
        expect(r.rir, 2);
        expect(r.eachSide, isTrue);
        expect(r.source, SetSource.voiceAi);
        expect(r.parserVersion, '1.2.3');
        expect(r.confidence, '{"load":"low"}');
      },
    );
  });

  group('undo', () {
    test('before eligible_at deletes both rows', () async {
      await sets.save(setVersion(opId: 'op1'), payload: payloadFor('op1'));
      clock.advance(const Duration(milliseconds: 4999));

      expect(await sets.undo('op1'), isTrue);
      expect(await sets.byOpId('op1'), isNull);
      expect(await outbox.byOpId('op1'), isNull);
    });

    test('at eligible_at or later changes nothing', () async {
      await sets.save(setVersion(opId: 'op1'), payload: payloadFor('op1'));
      clock.advance(const Duration(seconds: 5));

      expect(await sets.undo('op1'), isFalse);
      expect(await sets.byOpId('op1'), isNotNull);
      expect(await outbox.byOpId('op1'), isNotNull);
    });

    test('of an unknown op, or one already committed, returns false', () async {
      expect(await sets.undo('nope'), isFalse);

      await sets.save(setVersion(opId: 'op1'), payload: payloadFor('op1'));
      await sets.markSynced('op1', serverSeq: 1);
      expect(await sets.undo('op1'), isFalse);
      expect((await sets.byOpId('op1'))!.status, LocalStatus.synced);
    });

    test('undoes a delete (a tombstone) the same way', () async {
      await sets.save(setVersion(opId: 'op1'), payload: payloadFor('op1'));
      await sets.save(
        setVersion(
          opId: 'op2',
          entityId: 'e-op1',
          versionNo: 2,
          baseOpId: 'op1',
          isTombstone: true,
        ),
        payload: payloadFor('op2'),
      );
      expect(await sets.undo('op2'), isTrue);
      expect((await sets.versionsOfEntity('e-op1')).map((v) => v.opId), [
        'op1',
      ]);
    });
  });

  group('commitExpired', () {
    test('moves saved versions past their window to committed', () async {
      await sets.save(setVersion(opId: 'old'), payload: payloadFor('old'));
      clock.advance(const Duration(seconds: 3));
      await sets.save(setVersion(opId: 'new'), payload: payloadFor('new'));
      clock.advance(const Duration(seconds: 3)); // old: 6 s, new: 3 s

      expect(await sets.commitExpired(), 1);
      expect((await sets.byOpId('old'))!.status, LocalStatus.committed);
      expect((await sets.byOpId('new'))!.status, LocalStatus.saved);
      // Still queued: committing does not touch the outbox.
      expect(await outbox.count(), 2);
    });

    test('also covers a window that ended while the app was closed', () async {
      await sets.save(setVersion(opId: 'op1'), payload: payloadFor('op1'));
      clock.advance(const Duration(hours: 2));

      expect(await sets.commitExpired(), 1);
      expect(await sets.commitExpired(), 0);
    });
  });

  group('settling', () {
    test('markSynced records server_seq and dequeues', () async {
      await sets.save(setVersion(opId: 'op1'), payload: payloadFor('op1'));

      expect(await sets.markSynced('op1', serverSeq: 42), isTrue);
      final r = (await sets.byOpId('op1'))!;
      expect(r.status, LocalStatus.synced);
      expect(r.serverSeq, 42);
      expect(r.rejectReason, isNull);
      expect(await outbox.byOpId('op1'), isNull);
    });

    test(
      'markRejected keeps the version with its reason and dequeues',
      () async {
        await sets.save(setVersion(opId: 'op1'), payload: payloadFor('op1'));

        expect(await sets.markRejected('op1', RejectReason.deleted), isTrue);
        final r = (await sets.byOpId('op1'))!;
        expect(r.status, LocalStatus.rejected);
        expect(r.rejectReason, RejectReason.deleted);
        expect(await outbox.byOpId('op1'), isNull);
      },
    );

    test('an unknown op reports false', () async {
      expect(await sets.markSynced('nope', serverSeq: 1), isFalse);
      expect(await sets.markRejected('nope', RejectReason.badBase), isFalse);
    });
  });

  group('upsertServerVersion (a pull)', () {
    test('stores a synced version and is idempotent', () async {
      final v = setVersion(opId: 'srv1');
      final at = DateTime.utc(2026, 12, 7, 8, 31);
      await sets.upsertServerVersion(v, serverSeq: 7, receivedAt: at);
      await sets.upsertServerVersion(v, serverSeq: 7, receivedAt: at);

      final all = await sets.allVersions();
      expect(all, hasLength(1));
      expect(all.single.status, LocalStatus.synced);
      expect(all.single.serverSeq, 7);
      expect(all.single.receivedAt, at);
      expect(await outbox.count(), 0);
    });

    test('fills in the server fields of a version this phone saved', () async {
      await sets.save(setVersion(opId: 'op1'), payload: payloadFor('op1'));
      final at = DateTime.utc(2026, 12, 7, 8, 31);
      await sets.upsertServerVersion(
        setVersion(opId: 'op1'),
        serverSeq: 9,
        receivedAt: at,
      );

      final r = (await sets.byOpId('op1'))!;
      expect(r.status, LocalStatus.synced);
      expect(r.serverSeq, 9);
      expect(r.receivedAt, at);
      // Leaves the outbox to the sync engine.
      expect(await outbox.byOpId('op1'), isNotNull);
    });
  });

  group('queries', () {
    test(
      'versionsOfEntity: by version_no, ties by server_seq, unsynced last',
      () async {
        // Two devices edited version 1 (op1); both are version 2.
        await sets.upsertServerVersion(
          setVersion(opId: 'op1', entityId: 'ent'),
          serverSeq: 1,
          receivedAt: clock(),
        );
        await sets.save(
          setVersion(
            opId: 'aaa-local',
            entityId: 'ent',
            versionNo: 2,
            baseOpId: 'op1',
          ),
          payload: payloadFor('aaa-local'),
        );
        await sets.upsertServerVersion(
          setVersion(
            opId: 'zzz-late',
            entityId: 'ent',
            versionNo: 2,
            baseOpId: 'op1',
          ),
          serverSeq: 6,
          receivedAt: clock(),
        );
        await sets.upsertServerVersion(
          setVersion(
            opId: 'mmm-early',
            entityId: 'ent',
            versionNo: 2,
            baseOpId: 'op1',
          ),
          serverSeq: 5,
          receivedAt: clock(),
        );
        await sets.save(
          setVersion(opId: 'other'),
          payload: payloadFor('other'),
        );

        final ops = (await sets.versionsOfEntity('ent')).map((v) => v.opId);
        expect(ops, ['op1', 'mmm-early', 'zzz-late', 'aaa-local']);
      },
    );

    test('withStatus filters', () async {
      await sets.save(setVersion(opId: 'a'), payload: payloadFor('a'));
      await sets.save(setVersion(opId: 'b'), payload: payloadFor('b'));
      await sets.markSynced('b', serverSeq: 1);

      expect((await sets.withStatus(LocalStatus.saved)).map((v) => v.opId), [
        'a',
      ]);
      expect((await sets.withStatus(LocalStatus.synced)).map((v) => v.opId), [
        'b',
      ]);
    });
  });
}
