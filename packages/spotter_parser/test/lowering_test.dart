import 'package:spotter_parser/spotter_parser.dart';
import 'package:spotter_parser/src/exercise.dart';
import 'package:spotter_parser/src/grammar.dart';
import 'package:spotter_parser/src/lexer.dart';
import 'package:spotter_parser/src/lowering.dart';
import 'package:spotter_parser/src/normaliser.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('7 lowering attaches provenance and resolved exercise history', () {
    final resolver = ExerciseResolver(
      context(
        history: [
          ExerciseHistory('bench_press', now, loadGrams: 100000),
          ExerciseHistory('squat', now, loadGrams: 30000),
        ],
      ),
    );
    final input = ParseInput('Bench 8 reps 110');
    final normalised = normalise(input.transcript);
    final grammar = parseGrammar(lex(normalised, resolver));
    final result = lower(input, normalised, grammar, resolver) as Parsed;
    expect(result.exercise.value.exerciseId, 'bench_press');
    expect(result.groups.single.load?.value.grams, 110000);
    expect(result.groups.single.load?.confidence, Confidence.medium);
    expect(result.groups.single.unusualLoad, isFalse);
    expect(result.spans, normalised.spans);
  });

  test('7 lowering returns a refusal without partial typed groups', () {
    final resolver = ExerciseResolver(context());
    final input = ParseInput('8 reps at 20 kg then 3 x 101');
    final normalised = normalise(input.transcript);
    final grammar = parseGrammar(lex(normalised, resolver));
    final result = lower(input, normalised, grammar, resolver) as Refused;
    expect(result.refusal.code, RefusalCode.outOfRange);
    expect(result.groups, isEmpty);
    expect(result.exercise, isNull);
    expect(result.normalised, normalised.text);
  });
}
