import 'package:spotter_parser/spotter_parser.dart';
import 'package:spotter_parser/src/exercise.dart';
import 'package:spotter_parser/src/grammar.dart';
import 'package:spotter_parser/src/lexer.dart';
import 'package:spotter_parser/src/normaliser.dart';
import 'package:spotter_parser/src/typing.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  TypedGroup type(String text, {Unit unit = Unit.kg, int? last}) {
    final syntax = parseGrammar(
      lex(normalise(text), ExerciseResolver(context())),
    );
    expect(syntax.refusal, isNull);
    return typeGroup(syntax.groups.single, unit, last);
  }

  for (final text in [
    '0 x 8',
    '21 x 8',
    '1.5 x 8',
    '1.0000000000000000001 x 8',
    '3 x 0',
    '3 x 101',
    '3 x 8.5',
    '8 reps at -1 kg',
    '8 reps at 500.001 kg',
    '8 reps at 500.0000000000000000001 kg',
    '8 reps at 1100.01 lb',
    '8 reps bw plus -1 kg',
    '8 reps bw plus 200.001 kg',
    '8 reps bw plus 441 lb',
    '8 reps rpe 4.5',
    '8 reps rpe 10.5',
    '8 reps rpe 8.25',
    '8 reps rpe 8.5000000000000000001',
    '8 reps -1 rir',
    '8 reps 7 rir',
    '8 reps 1.5 rir',
    '8 reps at ${'9' * 400} kg',
  ]) {
    test('6.3 refuses $text at typing', () {
      final result = type(text);
      expect(result.refusal?.code, RefusalCode.outOfRange);
      expect(result.refusal?.span, isNotNull);
      expect(result.group, isNull);
    });
  }

  for (final load in ['1150 lb', '1120 kg', '10060 kg']) {
    test('6.3 refuses $load before checking plausibility', () {
      final result = type('8 reps at $load');
      expect(result.refusal?.code, RefusalCode.outOfRange);
      expect(result.group, isNull);
    });
  }

  test('6.3 flags 1100 lb as unusual at low confidence without history', () {
    final group = type('8 reps at 1100 lb').group!;
    expect(group.load?.value.grams, 498952);
    expect(group.load?.confidence, Confidence.low);
    expect(group.unusualLoad, isTrue);
  });

  test('6.3 keeps 1099 lb at high confidence without an unusual flag', () {
    final group = type('8 reps at 1099 lb').group!;
    expect(group.load?.confidence, Confidence.high);
    expect(group.unusualLoad, isFalse);
  });

  test('6.3 flags the entered amount when lb is inferred', () {
    final group = type('8 reps at 1100', unit: Unit.lb, last: 498000).group!;
    expect(group.load?.value.unitEntered, Unit.lb);
    expect(group.load?.confidence, Confidence.low);
    expect(group.unusualLoad, isTrue);
  });

  for (final text in [
    '1 x 1 at 0 kg rpe 5',
    '20 x 100 at 500 kg rpe 10',
    '8 reps 1100 lb 0 rir',
    '8 reps bw plus 200 kg 6 rir',
    '8 reps bw plus 440 lb',
    '8 reps bw plus 0 kg',
    '8 reps rpe 8.5',
  ]) {
    test('6.3 accepts inclusive bounds for $text', () {
      expect(type(text).refusal, isNull);
    });
  }

  test(
    '7 typed load/effort store exact grams and tenths with entered unit',
    () {
      final group = type('3 x 8 at 185.2 lb rpe 8.5 each arm').group!;
      expect(group.load?.value.toJson(), {
        'kind': 'external',
        'grams': 84005,
        'unit_entered': 'lb',
      });
      expect(group.load?.value.displayAmount, 185);
      expect(group.effort?.value.toJson(), {'kind': 'rpe', 'tenths': 85});
      expect(group.eachSide.value, isTrue);

      final bodyweight = type('8 reps at own weight extra 12.63 kg to failure')
          .group!;
      expect(bodyweight.load?.value.toJson(), {
        'kind': 'bodyweight',
        'added_grams': 12630,
        'unit_entered': 'kg',
      });
      expect(bodyweight.load?.value.displayAmount, 12.75);
      expect(bodyweight.effort?.value.toJson(), {'kind': 'failure'});
      expect(type('8 reps bw').group?.load?.value.unitEntered, isNull);
    },
  );

  test('7 rounds exact half grams up after validating entered bounds', () {
    expect(type('8 reps 1.0055 kg').group?.load?.value.grams, 1006);
    expect(
      type('8 reps 1.00549999999999999999 kg').group?.load?.value.grams,
      1005,
    );
  });

  test('8 origins and D1/D3/D4 confidence caps', () {
    final swap = type('8 x 3').group!;
    expect(swap.sets.origin, Origin.positional);
    expect(swap.sets.confidence, Confidence.medium);
    expect(swap.reps.confidence, Confidence.medium);
    final forLoad = type('80 kg for 8').group!;
    expect(forLoad.sets.origin, Origin.grammarDefault);
    expect(forLoad.sets.confidence, Confidence.high);
    expect(forLoad.reps.confidence, Confidence.medium);
    expect(forLoad.load?.confidence, Confidence.medium);
    final positional = type('3 8 80', last: 80000).group!;
    expect(positional.sets.confidence, Confidence.low);
    expect(positional.reps.confidence, Confidence.low);
    expect(positional.load?.confidence, Confidence.low);
    expect(
      type('8 reps at one twenty five kilos').group?.load?.confidence,
      Confidence.medium,
    );
    expect(type('couple reps').group?.reps.confidence, Confidence.low);
  });

  test('8 inferred confidence and unusual thresholds use exercise history in grams', () {
    final inferred = type('8 reps 130', last: 100000).group!;
    expect(inferred.load?.origin, Origin.inferredUnit);
    expect(inferred.load?.confidence, Confidence.medium);
    expect(
      type('8 reps 131', last: 100000).group?.load?.confidence,
      Confidence.low,
    );
    expect(type('8 reps 80', unit: Unit.lb).group?.load?.value.grams, 36287);
    expect(type('8 reps 80').group?.load?.confidence, Confidence.low);
    for (final load in [50, 200]) {
      expect(type('8 reps $load kg', last: 100000).group?.unusualLoad, isFalse);
    }
    for (final load in [49, 201]) {
      final group = type('8 reps $load kg', last: 100000).group!;
      expect(group.unusualLoad, isTrue);
      expect(group.load?.confidence, Confidence.low);
      expect(group.load?.value.grams, load * 1000);
    }
  });
}
