import 'package:flutter_test/flutter_test.dart';
import 'package:spotter_member/src/database/database.dart';

import 'support.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = openTestDatabase());
  tearDown(() => db.close());

  group('exercise_cache', () {
    late ExerciseCacheRepository repo;
    setUp(() => repo = ExerciseCacheRepository(db));

    test('stores catalog and custom exercises with aliases', () async {
      await repo.upsertAll(const [
        ExerciseRecord(
          exerciseId: 'ex-squat',
          canonicalName: 'Back squat',
          aliases: ['squat', 'back squat', 'sq'],
          equipment: 'barbell',
        ),
        ExerciseRecord(
          exerciseId: 'ex-custom',
          canonicalName: 'Zercher carry',
          ownerId: memberId,
        ),
      ]);

      final all = await repo.all();
      expect(all.map((e) => e.exerciseId), ['ex-squat', 'ex-custom']);
      expect(all[0].aliases, ['squat', 'back squat', 'sq']);
      expect(all[0].equipment, 'barbell');
      expect(all[0].ownerId, isNull);
      expect(all[1].aliases, isEmpty);
      expect(all[1].ownerId, memberId);
    });

    test(
      'upsert replaces by exercise_id and applying twice changes nothing',
      () async {
        const v1 = ExerciseRecord(
          exerciseId: 'ex-1',
          canonicalName: 'Bench',
          aliases: ['bench'],
        );
        await repo.upsertAll(const [v1]);
        await repo.upsertAll(const [v1]);
        expect(await repo.all(), hasLength(1));

        await repo.upsertAll(const [
          ExerciseRecord(
            exerciseId: 'ex-1',
            canonicalName: 'Bench press',
            aliases: ['bench', 'bp'],
          ),
        ]);
        final row = (await repo.byId('ex-1'))!;
        expect(row.canonicalName, 'Bench press');
        expect(row.aliases, ['bench', 'bp']);
      },
    );

    test('aliases with quotes and non-ASCII text survive', () async {
      const odd = ['"quoted"', 'rdl, romanian', 'क्लीन'];
      await repo.upsertAll(const [
        ExerciseRecord(exerciseId: 'ex-1', canonicalName: 'X', aliases: odd),
      ]);
      expect((await repo.byId('ex-1'))!.aliases, odd);
    });

    test('remove deletes one exercise', () async {
      await repo.upsertAll(const [
        ExerciseRecord(exerciseId: 'a', canonicalName: 'A'),
        ExerciseRecord(exerciseId: 'b', canonicalName: 'B'),
      ]);
      expect(await repo.remove('a'), 1);
      expect(await repo.remove('a'), 0);
      expect((await repo.all()).map((e) => e.exerciseId), ['b']);
    });
  });

  group('inbox', () {
    late InboxRepository repo;
    setUp(() => repo = InboxRepository(db));

    CheckinRecord checkin(
      String id,
      DateTime sentAt, {
      String body = 'Good week.',
    }) => CheckinRecord(
      checkinId: id,
      coachId: 'coach-1',
      weekStart: '2026-11-30',
      body: body,
      sentAt: sentAt,
      serverSeq: 10,
    );

    test('lists newest first', () async {
      await repo.upsert(checkin('c1', DateTime.utc(2026, 12, 1)));
      await repo.upsert(checkin('c2', DateTime.utc(2026, 12, 8)));
      await repo.upsert(checkin('c3', DateTime.utc(2026, 12, 4)));
      expect((await repo.all()).map((c) => c.checkinId), ['c2', 'c3', 'c1']);
    });

    test('upsert is idempotent and replaces by checkin_id', () async {
      await repo.upsert(checkin('c1', DateTime.utc(2026, 12, 1)));
      await repo.upsert(checkin('c1', DateTime.utc(2026, 12, 1)));
      expect(await repo.all(), hasLength(1));

      await repo.upsert(
        checkin('c1', DateTime.utc(2026, 12, 1), body: 'Edited.'),
      );
      expect((await repo.byId('c1'))!.body, 'Edited.');
    });

    test('keeps every field', () async {
      await repo.upsert(checkin('c1', DateTime.utc(2026, 12, 1, 6, 30)));
      final r = (await repo.byId('c1'))!;
      expect(r.coachId, 'coach-1');
      expect(r.weekStart, '2026-11-30');
      expect(r.sentAt, DateTime.utc(2026, 12, 1, 6, 30));
      expect(r.serverSeq, 10);
    });
  });

  group('flag_cache', () {
    late FlagCacheRepository repo;
    setUp(() => repo = FlagCacheRepository(db));
    final fetched = DateTime.utc(2026, 12, 7, 9);

    test(
      'stores flags with their fetch time and updates them in place',
      () async {
        await repo.upsertFlag('ai_checkin', enabled: false, fetchedAt: fetched);
        await repo.upsertFlag('voice', enabled: true, fetchedAt: fetched);
        await repo.upsertFlag(
          'ai_checkin',
          enabled: true,
          updatedAt: DateTime.utc(2026, 12, 6),
          fetchedAt: fetched.add(const Duration(hours: 1)),
        );

        final flags = await repo.allFlags();
        expect(flags.map((f) => f.key), ['ai_checkin', 'voice']);
        final ai = (await repo.flag('ai_checkin'))!;
        expect(ai.enabled, isTrue);
        expect(ai.updatedAt, DateTime.utc(2026, 12, 6));
        expect(ai.fetchedAt, fetched.add(const Duration(hours: 1)));
        expect(await repo.flag('missing'), isNull);
      },
    );

    test('stores client policy per platform, apart from flags', () async {
      await repo.upsertPolicy(
        'android',
        minSupportedBuild: 12,
        latestBuild: 15,
        message: 'Update soon.',
        fetchedAt: fetched,
      );
      await repo.upsertFlag('android', enabled: true, fetchedAt: fetched);

      final p = (await repo.policy('android'))!;
      expect(p.kind, FlagKind.policy);
      expect(p.minSupportedBuild, 12);
      expect(p.latestBuild, 15);
      expect(p.message, 'Update soon.');
      expect(p.enabled, isNull);
      expect((await repo.flag('android'))!.kind, FlagKind.flag);
      expect(await repo.policy('ios'), isNull);
    });
  });
}
