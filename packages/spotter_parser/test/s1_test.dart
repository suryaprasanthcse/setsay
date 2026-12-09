import 'package:spotter_parser/spotter_parser.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('S1 quiet 07: 1120 kilos refuses out-of-range', () {
    refused('leg press three sets of 12 at 1120 kilos', RefusalCode.outOfRange);
  });

  test('S1 quiet 10: forces gives 4 sets, with an unresolved exercise', () {
    final result = parsed('fifth thrust forces of 10 at 100 kilos');
    final group = result.groups.single;
    expect(group.sets.value, 4);
    expect(group.sets.confidence, Confidence.medium);
    expect(group.reps.value, 10);
    expect(group.load?.value.grams, 100000);
    expect(result.exercise.value.match, ExerciseMatch.none);
  });

  test('S1 quiet 13: empty capture refuses empty-transcript', () {
    refused('', RefusalCode.emptyTranscript);
  });

  test('S1 quiet 20: truncated effort refuses unparsed-span', () {
    const text = 'bench press four by six at 82.50 kilos repetition of';
    final refusal = refused(text, RefusalCode.unparsedSpan).refusal;
    expect(
      text.substring(refusal.span!.start, refusal.span!.end),
      'repetition of',
    );
  });

  test('S1 quiet 21: empty capture refuses empty-transcript', () {
    refused('', RefusalCode.emptyTranscript);
  });

  test('S1 quiet 23: empty capture refuses empty-transcript', () {
    refused('', RefusalCode.emptyTranscript);
  });

  test('S1 quiet 25: 1100 kilos refuses out-of-range', () {
    refused('squad 5 by 5 at 1100 kilos', RefusalCode.outOfRange);
  });

  test('S1 quiet 26: one 10 KS refuses instead of guessing 110', () {
    refused(
      'squad 5 by 5 at 100 kilos then 3/3 at one 10 KS',
      RefusalCode.unparsedSpan,
    );
  });

  test('S1 gym 07: 1120 kilos refuses out-of-range', () {
    refused('leg press three sets of 12 at 1120 kilos', RefusalCode.outOfRange);
  });

  test('S1 gym 09: or 25 kilos refuses unparsed-span', () {
    refused(
      'incline dumbbell press three by 10 or 25 kilos each arm',
      RefusalCode.unparsedSpan,
    );
  });

  test('S1 gym 10: force of gives 4 sets, with an unresolved exercise', () {
    final result = parsed('fifth trust force of 10 at a 100 kilos');
    final group = result.groups.single;
    expect(group.sets.value, 4);
    expect(group.sets.confidence, Confidence.medium);
    expect(group.reps.value, 10);
    expect(group.load?.value.grams, 100000);
    expect(result.exercise.value.match, ExerciseMatch.none);
  });

  test('S1 gym 13: a 10060 kilos refuses out-of-range', () {
    refused(
      'deadlift one set of five at a 10060 kilos',
      RefusalCode.outOfRange,
    );
  });

  test('S1 gym 16: repetition of n refuses unparsed-span', () {
    refused(
      'squad four by six at 100 kilos repetition of n',
      RefusalCode.unparsedSpan,
    );
  });

  test(
    'S1 gym 18: 9 kg following 90 kg history is unusual and low confidence',
    () {
      final result = parsed(
        'Romanian deadlift three sets of eight at 9 kilos',
        withContext: context(
          history: [
            ExerciseHistory('romanian_deadlift', now, loadGrams: 90000),
          ],
        ),
      );
      final group = result.groups.single;
      expect(group.load?.value.grams, 9000);
      expect(group.load?.confidence, Confidence.low);
      expect(group.unusualLoad, isTrue);
    },
  );

  test('S1 gym 22: empty capture refuses empty-transcript', () {
    refused('', RefusalCode.emptyTranscript);
  });

  test(
    'S1 gym 24: 15 kg following 150 kg history flags the load and reads RPE 9',
    () {
      final result = parsed(
        'deadlift 3 by3 at 15 kilos reputation of 9',
        withContext: context(
          history: [ExerciseHistory('deadlift', now, loadGrams: 150000)],
        ),
      );
      final group = result.groups.single;
      expect(group.load?.value.grams, 15000);
      expect(group.load?.confidence, Confidence.low);
      expect(group.unusualLoad, isTrue);
      expect(group.effort?.value.toJson(), {'kind': 'rpe', 'tenths': 90});
      expect(group.effort?.confidence, Confidence.medium);
    },
  );

  test('S1 gym 26: 12 kg following 100 kg history flags the second load', () {
    final result = parsed(
      'squad 5 / 5 at 100 K then 3 by3 at 12 k',
      withContext: context(
        history: [ExerciseHistory('squat', now, loadGrams: 100000)],
      ),
    );
    expect(result.exercise.value.exerciseId, 'squat');
    expect(result.exercise.confidence, Confidence.medium);
    final [first, second] = result.groups;
    expect(first.load?.value.grams, 100000);
    expect(first.load?.confidence, Confidence.medium);
    expect(second.load?.value.grams, 12000);
    expect(second.load?.confidence, Confidence.low);
    expect(second.unusualLoad, isTrue);
  });

  test('S1 gym 28: the truncated text is a complete medium-confidence slash scheme', () {
    final group = parsed('hip thrust 3/3').groups.single;
    expect(group.sets.value, 3);
    expect(group.reps.value, 3);
    expect(group.load, isNull);
    expect(group.sets.confidence, Confidence.medium);
    expect(group.reps.confidence, Confidence.medium);
  });

  test('S1 7.3: star, slash, KS, adjacent by, and effort phrases keep their provenance', () {
    final result = parsed(
      'squad 3*8 at 80 KS repetitions of 8.5 then 3/8 at 80 k repetition of 9',
    );
    expect(result.groups.map((group) => group.load?.value.grams), [
      80000,
      80000,
    ]);
    expect(result.groups.map((group) => group.reps.confidence), [
      Confidence.medium,
      Confidence.medium,
    ]);
    expect(result.groups.map((group) => group.effort?.confidence), [
      Confidence.medium,
      Confidence.medium,
    ]);
    expect(result.groups.map((group) => (group.effort?.value as Rpe).tenths), [
      85,
      90,
    ]);
    expect(parsed('squad 3 by8 at 80 K').groups.single.reps.value, 8);
  });
}
