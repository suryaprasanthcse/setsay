import 'package:spotter_parser/src/exercise.dart';
import 'package:spotter_parser/src/lexer.dart';
import 'package:spotter_parser/src/normaliser.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  List<Token> scan(String text) =>
      lex(normalise(text), ExerciseResolver(context()));

  test('5.1 longest alias, token kinds, spans and NUM payloads', () {
    final tokens = scan('Bench press 3x8 at 82.5kg rpe 8 each side');
    expect(tokens.map((token) => token.kind), [
      TokenKind.ex,
      TokenKind.num,
      TokenKind.x,
      TokenKind.num,
      TokenKind.at,
      TokenKind.num,
      TokenKind.unit,
      TokenKind.rpe,
      TokenKind.num,
      TokenKind.each,
    ]);
    expect(tokens.first.candidates.single.exercise.id, 'bench_press');
    expect(tokens.first.span, (start: 0, end: 11));
    expect(tokens[1].integer, isTrue);
    expect(tokens[5].integer, isFalse);
    expect(tokens[5].number, 82.5);
    expect(tokens[6].unit?.name, 'kg');
  });

  test(
    '5.1 unsupported tokens have distinct kinds, foreign numerals contextual',
    () {
      final tokens = scan('3 x teen at 80 kg then 6 mins and 2 laps');
      expect(
        tokens.where((token) => token.kind == TokenKind.foreignNum).single.text,
        'teen',
      );
      expect(tokens.any((token) => token.kind == TokenKind.dur), isTrue);
      expect(tokens.any((token) => token.kind == TokenKind.dist), isTrue);
      expect(scan('char bench 3 x 8').first.kind, TokenKind.word);
    },
  );

  test('4.3 lexical ambiguity, literal markers and range remain distinct', () {
    expect(scan('80 for 8')[1].kind, TokenKind.forOrFour);
    expect(scan('80 four 8')[1].kind, TokenKind.forOrFour);
    expect(scan('8 reps for 3 sets')[2].kind, TokenKind.forKeyword);
    expect(scan('8 to 10 reps')[1].kind, TokenKind.range);
    expect(scan('3 x ate').last.confused, isTrue);
  });
}
