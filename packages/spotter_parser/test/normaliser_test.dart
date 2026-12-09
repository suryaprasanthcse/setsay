import 'package:spotter_parser/spotter_parser.dart';
import 'package:spotter_parser/src/normaliser.dart';
import 'package:spotter_parser/src/unicode.dart';
import 'package:test/test.dart';

void main() {
  test('N1/N2 compatibility forms, case, punctuation and UTF-16 spans', () {
    const transcript = '𝔹ＥＮＣＨ — ３×８ at ８０㎏.';
    final normalised = normalise(transcript);
    expect(normalised.text, 'bench - 3 x 8 at 80 kg');
    expect(
      normalised.spans.map(
        (span) => transcript.substring(span.start, span.end),
      ),
      ['𝔹ＥＮＣＨ', '—', '３', '×', '８', 'at', '８０', '㎏'],
    );
  });

  test('NFKC composes accents and Hangul and merges their source spans', () {
    expect(unicodeNormalise('Cafe\u0301 \u1100\u1161\u11a8').text, 'café 각');
    expect(unicodeNormalise('e\u0301').spans, [(start: 0, end: 2)]);
    expect(unicodeNormalise('\u1100\u1161\u11a8').spans, [(start: 0, end: 3)]);
    expect(unicodeNormalise('\u0061\u0315\u0300').text, '\u00e0\u0315');
    expect(unicodeNormalise('\u201cﬃ\u201d').text, '"ffi"');
  });

  test('4.2 number words, hundreds, articles, and ascending compounds', () {
    expect(normalise('twenty-two').text, '22');
    expect(normalise('a hundred and five').text, '105');
    expect(normalise('nine hundred eighty five').text, '985');
    expect(normalise('eight eighty').text, '8 80');
    expect(normalise('a set of a rep').text, '1 sets of 1 reps');
    expect(normalise('a set of one rep').text, '1 sets of 1 reps');
    expect(normalise('dozen reps').text, '12 reps');
    expect(normalise('couple of').words.first.low, isTrue);
  });

  test('N4 fractions and decimal provenance', () {
    const transcript =
        'three x eight at eighty and a half kg at rpe eight point five';
    final normalised = normalise(transcript);
    expect(normalised.text, '3 x 8 at 80.5 kg rpe 8.5');
    expect(
      transcript.substring(
        normalised.words[4].span.start,
        normalised.words[4].span.end,
      ),
      'eighty and a half',
    );
    expect(normalise('point five').text, '.5');
    expect(normalise('eight point zero five').text, '8.05');
  });

  test('N5 shorthand is confined to load positions', () {
    final load = normalise('3 x 8 at one twenty five kg');
    expect(load.text, '3 x 8 at 125 kg');
    expect(load.words[4].shorthand, isTrue);
    expect(normalise('one twenty five reps').text, '1 25 reps');
    expect(normalise('3 x eight eighty kg').text, '3 x 8 80 kg');
  });

  for (final (:utterance, :expected) in [
    for (final synonym in [
      'kg',
      'kgs',
      'k g',
      'kilo',
      'kilos',
      'kilogram',
      'kilograms',
      'kay gee',
    ])
      (utterance: '80 $synonym', expected: '80 kg'),
    for (final synonym in ['lb', 'lbs', 'pound', 'pounds'])
      (utterance: '80 $synonym', expected: '80 lb'),
    for (final synonym in ['bodyweight', 'body weight', 'bw', 'own weight'])
      (utterance: '8 reps $synonym', expected: '8 reps bw'),
    for (final synonym in ['plus', 'with', 'added', 'extra'])
      (utterance: 'bw $synonym 10 kg', expected: 'bw add 10 kg'),
    for (final synonym in ['at', '@', 'with'])
      (utterance: '8 reps $synonym 80 kg', expected: '8 reps at 80 kg'),
    for (final synonym in [
      'each side',
      'per side',
      'each arm',
      'each leg',
      'per hand',
      'each hand',
      'per arm',
    ])
      (utterance: '8 reps $synonym', expected: '8 reps each'),
    for (final synonym in ['rpe', 'r p e', 'at rpe'])
      (utterance: '$synonym 8', expected: 'rpe 8'),
    for (final synonym in [
      'rir',
      'in reserve',
      'in the tank',
      'reps in reserve',
    ])
      (utterance: '2 $synonym', expected: '2 rir'),
    for (final synonym in ['to failure', 'till failure', 'failure'])
      (utterance: '8 reps $synonym', expected: '8 reps fail'),
    for (final synonym in ['set', 'sets', 'rounds'])
      (utterance: '3 $synonym of 8', expected: '3 sets of 8'),
    for (final synonym in ['rep', 'reps', 'repetitions', 'times'])
      (utterance: '8 $synonym', expected: '8 reps'),
    for (final marker in ['x', 'by', 'into', 'times', '×'])
      (utterance: '3 $marker 8', expected: '3 x 8'),
  ]) {
    test(
      '4.1/N7 $utterance',
      () => expect(normalise(utterance).text, expected),
    );
  }

  test('N8–N11 corrections, fillers and separators', () {
    expect(
      normalise('um UH okay so like just did done').refusal?.code,
      RefusalCode.emptyTranscript,
    );
    for (final correction in [
      'no',
      'sorry',
      'I mean',
      'make that',
      'actually',
      'wait',
    ]) {
      expect(normalise('8 reps $correction 9').text, '8 reps ⟨corr⟩ 9');
    }
    for (final separator in [',', 'and', 'then']) {
      expect(normalise('8 reps $separator 9 reps').text, '8 reps ⟨sep⟩ 9 reps');
    }
  });

  test('N12 counts the original Unicode scalars', () {
    expect(normalise('🦾' * 500).refusal, isNull);
    expect(normalise('🦾' * 501).refusal?.code, RefusalCode.tooLong);
    expect(normalise(' ' * 501).refusal?.code, RefusalCode.tooLong);
  });
}
