import 'dart:convert';

import 'package:spotter_parser/spotter_parser.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('8 a corrected count takes the new reading’s confidence', () {
    final group = parsed('3 sits of 8 no 4 sets').groups.single;
    expect(group.sets.value, 4);
    expect(group.sets.confidence, Confidence.high);
  });

  for (final (:text, :slot, :value) in [
    (text: '3 x ate', slot: 'reps', value: 8),
    (text: '3 x to', slot: 'reps', value: 2),
    (text: '3 x too', slot: 'reps', value: 2),
    (text: '3 x two', slot: 'reps', value: 2),
    (text: 'won x 8', slot: 'sets', value: 1),
    (text: '3 sits of 8', slot: 'sets', value: 3),
    (text: '3 sex of 8', slot: 'sets', value: 3),
    (text: '8 wraps', slot: 'reps', value: 8),
    (text: '8 reputations', slot: 'reps', value: 8),
  ]) {
    test('4.3 $text maps to the right number with reduced confidence', () {
      final group = parsed(text).groups.single;
      final field = slot == 'sets' ? group.sets : group.reps;
      expect(field.value, value);
      expect(field.origin, Origin.confusionMap);
      expect(field.confidence, Confidence.medium);
    });
  }

  for (final spelling in ['dumble', 'dumbel']) {
    test(
      '4.3 $spelling in an exercise phrase maps with reduced confidence',
      () {
        final exercise = parsed('$spelling shoulder press 3 x 8').exercise;
        expect(exercise.value.exerciseId, 'dumbbell_shoulder_press');
        expect(exercise.origin, Origin.confusionMap);
        expect(exercise.confidence, Confidence.medium);
      },
    );
  }

  for (final marker in ['for', 'four']) {
    test('4.3 $marker uses D3 and refuses a low unqualified left number', () {
      final group = parsed('80 kg $marker 8').groups.single;
      expect(group.load?.value.grams, 80000);
      expect(group.load?.confidence, Confidence.medium);
      expect(group.reps.value, 8);
      expect(group.reps.confidence, Confidence.medium);
      refused('8 $marker 9', RefusalCode.ambiguousScheme);
    });
  }

  test(
    '7 lowers a typed set log to stable JSON, spans, and set candidates',
    () {
      const transcript =
          'Ｂench three × eight at eighty kilos then 2 x 5 at 70 kg';
      final input = ParseInput(
        transcript,
        locale: 'en-IN',
        source: InputSource.manual,
      );
      final result = parse(input, context()) as Parsed;
      final json = jsonDecode(result.toCanonicalJson()) as Map<String, dynamic>;
      expect(result.version, parserVersion);
      expect(json.keys, [
        'parser_version',
        'input',
        'normalised',
        'spans',
        'status',
        'exercise',
        'groups',
        'refusal',
        'ambiguities',
        'corrections',
      ]);
      expect(json['input'], {
        'transcript': transcript,
        'alternatives': [],
        'locale': 'en-IN',
      });
      expect(result.normalised, 'bench 3 x 8 at 80 kg ⟨sep⟩ 2 x 5 at 70 kg');
      final span = result.groups.first.load!.span!;
      expect(transcript.substring(span.start, span.end), 'at eighty kilos');
      expect(result.expand().map((candidate) => candidate.setIndex), [
        1,
        2,
        3,
        1,
        2,
      ]);
      final candidate = result.expand().first;
      expect(candidate.toJson(), {
        'exercise': {
          'exercise_id': 'bench_press',
          'label': 'Bench press',
          'match': 'alias',
        },
        'set_index': 1,
        'reps': 8,
        'load': {'kind': 'external', 'grams': 80000, 'unit_entered': 'kg'},
        'effort': null,
        'each_side': false,
        'confidence': {
          'exercise': 'high',
          'sets': 'high',
          'reps': 'high',
          'load': 'high',
          'effort': 'high',
          'each_side': 'high',
        },
        'source': 'manual',
        'parser_version': parserVersion,
        'prompt_version': null,
        'model_id': null,
      });
      expect(candidate.overallConfidence, Confidence.high);
      expect(
        result.toCanonicalJson(),
        parse(input, context()).toCanonicalJson(),
      );
    },
  );

  test(
    '7 corrected slots underline the new value and retain an audit record',
    () {
      const transcript = 'bench 3 x 8 at 80 kg, no 85';
      final result = parsed(transcript);
      final load = result.groups.single.load!;
      expect(transcript.substring(load.span!.start, load.span!.end), '85');
      expect(load.value.grams, 85000);
      expect(result.corrections.single.toJson(), {
        'slot': 'load',
        'from': 80,
        'to': 85,
      });
    },
  );

  test('8 comparable alternatives lower explicit and confusion fields individually', () {
    final result = parsed(
      'bench 3 sets of ate reps at 80 kg rpe 9',
      alternatives: [
        'bench 3 sets of 9 reps at 80 kg rpe 9',
        'bench 3 sets of 8 reps at 85 kg rpe 9',
        'squat 3 sets of 8 reps at 80 kg rpe 8',
        'junk',
      ],
    );
    final group = result.groups.single;
    expect(result.exercise.confidence, Confidence.low);
    expect(group.sets.confidence, Confidence.high);
    expect(group.reps.confidence, Confidence.low);
    expect(group.reps.value, 8);
    expect(group.load?.confidence, Confidence.low);
    expect(group.load?.value.grams, 80000);
    expect(group.effort?.confidence, Confidence.low);
    expect(result.expand().first.overallConfidence, Confidence.low);
    final swap = parsed('8 x 3', alternatives: ['3 x 8']);
    expect(swap.groups.single.sets.confidence, Confidence.medium);
  });

  for (final (:text, :code) in [
    (text: '', code: RefusalCode.emptyTranscript),
    (text: 'um okay done.', code: RefusalCode.emptyTranscript),
    (text: 'a' * 501, code: RefusalCode.tooLong),
    for (final number in ['teen', 'char', 'moonu', 'naalu'])
      (text: '3 x $number', code: RefusalCode.unsupportedLanguage),
    for (final unit in ['seconds', 'secs', 'minutes', 'mins'])
      (text: '2 $unit', code: RefusalCode.unsupportedDuration),
    for (final unit in ['km', 'metres', 'meters', 'laps'])
      (text: '2 $unit', code: RefusalCode.unsupportedDistance),
    (text: '8 to 10 reps', code: RefusalCode.unsupportedRange),
    (text: 'bench 3 x 8 squat', code: RefusalCode.multipleExercises),
    (text: '3 for 8', code: RefusalCode.ambiguousScheme),
    (text: '3 sets', code: RefusalCode.missingReps),
    (text: '3 x 8 at 80 kg lb', code: RefusalCode.conflictingUnits),
    (text: '3 x 8 at 501 kg', code: RefusalCode.outOfRange),
    (text: '3 x 8 mystery at 80 kg', code: RefusalCode.unparsedSpan),
  ]) {
    test('12 ${code.code} for $text', () {
      final result = refused(text, code);
      expect(result.toJson()['status'], 'refused');
      expect(result.refusal.toJson()['code'], code.code);
    });
  }

  test('12 unparsed word span points at the offending transcript text', () {
    final refusal = refused('3 x 8 mystery at 80 kg', RefusalCode.unparsedSpan);
    expect(refusal.refusal.span, (start: 6, end: 13));
  });

  test('15 equivalent surface forms yield the same values', () {
    final expected = parsed('bench 3 x 8 at 80 kg');
    for (final text in [
      'BENCH, 3 x 8 at 80 kg.',
      'bench um three x eight at eighty kay gee',
      'bench three into eight with eighty kilos',
      'bench 3 × 8 at ８０㎏',
    ]) {
      final variant = parsed(text);
      expect(
        variant.exercise.value.exerciseId,
        expected.exercise.value.exerciseId,
      );
      expect(
        variant.groups.single.sets.value,
        expected.groups.single.sets.value,
      );
      expect(
        variant.groups.single.reps.value,
        expected.groups.single.reps.value,
      );
      expect(
        variant.groups.single.load?.value.toJson(),
        expected.groups.single.load?.value.toJson(),
      );
    }
  });

  test('15 arbitrary Unicode smoke inputs always emit a named result', () {
    for (final transcript in [
      '🦾' * 500,
      'ष ⚡ ⟨corr⟩',
      '١٢ x 八',
      '\u0000\u202e\u030a',
      String.fromCharCodes([0xd800, 0xdc00, 0xd800, 0x61]),
      '९' * 501,
      '1' * 500,
      '3 x ${'9' * 496}',
      '\uffff',
    ]) {
      expect(
        parse(ParseInput(transcript), context()).toCanonicalJson(),
        isNotEmpty,
      );
    }
  });
}
