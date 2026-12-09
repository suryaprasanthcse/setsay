import 'package:spotter_parser/spotter_parser.dart';
import 'package:spotter_parser/src/exercise.dart';
import 'package:spotter_parser/src/grammar.dart';
import 'package:spotter_parser/src/lexer.dart';
import 'package:spotter_parser/src/normaliser.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  GrammarResult read(String text) =>
      parseGrammar(lex(normalise(text), ExerciseResolver(context())));

  test('5.2/6.1 binds markers on their specified side', () {
    final result = read(
      'bench @ 85 lb 8 reps for 3 sets 2 in reserve each hand',
    );
    expect(result.refusal, isNull);
    final group = result.groups.single;
    expect(group.sets?.amount.number, 3);
    expect(group.reps?.amount.number, 8);
    expect(group.load?.amount?.number, 85);
    expect(group.load?.unit, Unit.lb);
    expect(group.effort?.kind, EffortKind.rir);
    expect(group.effort?.amount?.number, 2);
    expect(group.each, isNotNull);
  });

  test('D1 sets × reps in spoken order, with the swap reading recorded', () {
    final group = read('8 x 3').groups.single;
    expect(group.sets?.amount.number, 8);
    expect(group.reps?.amount.number, 3);
    expect(group.ambiguity?.toJson(), {
      'slot': 'scheme',
      'readings': [
        {'sets': 8, 'reps': 3},
        {'sets': 3, 'reps': 8},
      ],
      'chosen': 0,
      'rule': 'D1',
    });
    expect(read('5 x 3').groups.single.ambiguity, isNull);
    expect(read('6 x 6').groups.single.ambiguity, isNull);
  });

  test(
    'D2 explicit separators and repeated load FOR reps, independent units',
    () {
      final result = read('80 kg for 8 180 lb for 9 and 3 sets of 10');
      expect(result.refusal, isNull);
      expect(result.groups.map((group) => group.reps?.amount.number), [
        8,
        9,
        10,
      ]);
      expect(result.groups.map((group) => group.load?.unit), [
        Unit.kg,
        Unit.lb,
        null,
      ]);
    },
  );

  test(
    'D3 selects a load with a unit or at least 20 and refuses other cases',
    () {
      for (final text in ['20 for 8', '10 kg for 8', '20 four 8']) {
        final group = read(text).groups.single;
        expect(group.sets, isNull);
        expect(group.reps?.amount.number, 8);
        expect(group.ambiguity?.rule, 'D3');
      }
      expect(read('19.9 for 8').refusal?.code, RefusalCode.ambiguousScheme);
      expect(read('3 four 8').refusal?.code, RefusalCode.ambiguousScheme);
      expect(read('8 reps x 3 sets').groups.single.sets?.amount.number, 3);
    },
  );

  test('D4 keeps three bare numbers in the specified order', () {
    final group = read('3 8 80').groups.single;
    expect(group.positional, isTrue);
    expect(group.sets?.amount.number, 3);
    expect(group.reps?.amount.number, 8);
    expect(group.load?.amount?.number, 80);
  });

  test('D5 selects the latest value of the same slot and preserves group boundaries', () {
    final result = read(
      '3 x 8 at 80 kg rpe 7 no 4 sets sorry 9 reps wait rpe 8 and 6 reps',
    );
    expect(result.refusal, isNull);
    expect(result.groups.first.sets?.amount.number, 4);
    expect(result.groups.first.reps?.amount.number, 9);
    expect(result.groups.first.effort?.amount?.number, 8);
    expect(result.groups.last.reps?.amount.number, 6);
    expect(result.corrections.map((correction) => correction.slot), [
      'sets',
      'reps',
      'effort',
    ]);
    final pyramid = read('80 for 8 75 for 9 no 10');
    expect(pyramid.groups.map((group) => group.reps?.amount.number), [8, 10]);
    expect(
      read('8 reps and sorry 9 reps').refusal?.code,
      RefusalCode.unparsedSpan,
    );
  });

  test('D5 corrections can appear before the rest of the scheme', () {
    expect(read('3 sorry 4 x 8').groups.single.sets?.amount.number, 4);
    expect(read('3 sorry 4 wait 5 x 8').groups.single.sets?.amount.number, 5);
    expect(read('80 kg no 85 kg 3 x 8').groups.single.load?.amount?.number, 85);
    expect(read('3 x 8 at 80 kg no 185 lb').groups.single.load?.unit, Unit.lb);
  });

  test('D6–D9 distinguish missing reps, range, units and exercises', () {
    for (final (:text, :code) in [
      (text: 'bench 3 sets', code: RefusalCode.missingReps),
      (text: '3 sets at 80 kg', code: RefusalCode.missingReps),
      (text: '8 to 10 reps', code: RefusalCode.unsupportedRange),
      (text: '3 x 8 at 80 kg lb', code: RefusalCode.conflictingUnits),
      (
        text: 'bench 3 x 8 then squat 4 x 10',
        code: RefusalCode.multipleExercises,
      ),
    ]) {
      expect(read(text).refusal?.code, code, reason: text);
    }
  });
}
