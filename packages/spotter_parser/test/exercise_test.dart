import 'package:spotter_parser/spotter_parser.dart';
import 'package:spotter_parser/src/exercise.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('9 exact aliases and caller-provided custom exercises', () {
    final resolver = ExerciseResolver(
      ParseContext(
        catalog: [
          ...catalog,
          CatalogExercise(
            'member_custom',
            'My custom press',
            aliases: ['special press'],
          ),
        ],
      ),
    );
    final exact = resolver.resolve(
      candidates: resolver.exact(['special', 'press']),
    );
    expect(exact.value.exerciseId, 'member_custom');
    expect(exact.value.match, ExerciseMatch.alias);
    expect(exact.confidence, Confidence.high);
    expect(
      parsed('lat pull down 3 x 8').exercise.value.exerciseId,
      'lat_pulldown',
    );
    expect(parsed('RDL 3 x 8').exercise.value.exerciseId, 'romanian_deadlift');
  });

  test('9 token-set Jaro–Winkler uses the specified threshold and fuzzy confidence', () {
    final resolver = ExerciseResolver(context());
    expect(jaroWinkler('martha', 'marhta'), closeTo(0.961, 0.001));
    expect(resolver.fuzzy(['deadlift', 'romanian']).first.score, 1);
    expect(resolver.fuzzy(['fifth', 'thrust']), isEmpty);
    final result = parsed('romanian deadlfit 3 x 8');
    expect(result.exercise.value.exerciseId, 'romanian_deadlift');
    expect(result.exercise.value.match, ExerciseMatch.fuzzy);
    expect(result.exercise.confidence, Confidence.medium);
  });

  test(
    '9 equal scores rank by most recent use, including on exact alias ties',
    () {
      final resolver = ExerciseResolver(
        ParseContext(
          now: now,
          catalog: [
            CatalogExercise('new', 'Banded row', aliases: ['row']),
            CatalogExercise('old', 'Cable row', aliases: ['row']),
          ],
          history: [
            ExerciseHistory('new', now.subtract(const Duration(minutes: 1))),
            ExerciseHistory('old', now.subtract(const Duration(minutes: 4))),
          ],
        ),
      );
      final candidates = resolver.exact(['row']);
      expect(candidates, hasLength(2));
      expect(resolver.resolve(candidates: candidates).value.exerciseId, 'new');
    },
  );

  test(
    '9 recent fallback includes exactly 30 minutes and excludes future use',
    () {
      final result = parsed(
        '3 x 8',
        withContext: context(
          history: [
            ExerciseHistory(
              'bench_press',
              now.subtract(const Duration(minutes: 30)),
            ),
            ExerciseHistory('squat', now.add(const Duration(minutes: 1))),
          ],
        ),
      );
      expect(result.exercise.value.match, ExerciseMatch.recent);
      expect(result.exercise.value.exerciseId, 'bench_press');
      expect(result.exercise.confidence, Confidence.medium);
      final stale = parsed(
        '3 x 8',
        withContext: context(
          history: [
            ExerciseHistory(
              'bench_press',
              now.subtract(const Duration(minutes: 30, seconds: 1)),
            ),
          ],
        ),
      );
      expect(stale.exercise.value.match, ExerciseMatch.none);
      expect(stale.exercise.value.exerciseId, isNull);
    },
  );

  test('9 unmatched spoken exercise prompts selection even when recent history exists', () {
    final result = parsed(
      'Spinning rocket 3 x 8',
      withContext: context(history: [ExerciseHistory('bench_press', now)]),
    );
    expect(result.exercise.value.toJson(), {
      'exercise_id': null,
      'label': 'Spinning rocket',
      'match': 'none',
    });
    expect(result.exercise.confidence, Confidence.low);
    expect(result.exercise.span, (start: 0, end: 15));
  });
}
