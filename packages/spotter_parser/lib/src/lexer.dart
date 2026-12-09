import 'decimal.dart';
import 'exercise.dart';
import 'model.dart';
import 'normaliser.dart';
import 'unicode.dart';

enum TokenKind {
  num,
  x,
  sets,
  reps,
  unit,
  bw,
  add,
  at,
  of,
  forKeyword,
  forOrFour,
  each,
  rpe,
  rir,
  fail,
  corr,
  sep,
  ex,
  dur,
  dist,
  foreignNum,
  range,
  word,
}

class Token {
  Token(
    this.kind,
    this.words, {
    this.candidates = const [],
    this.correctionSpan,
    this.explicitCorrection = false,
  }) : span = words.length == 1
           ? words.single.span
           : coverSpans(words.map((word) => word.span));

  final TokenKind kind;
  final List<Word> words;
  final SourceSpan span;
  final List<ExerciseCandidate> candidates;
  final SourceSpan? correctionSpan;
  final bool explicitCorrection;

  String get text => words.map((word) => word.text).join(' ');
  double get number => words.single.number!;
  late final Decimal decimal = Decimal.parse(words.single.text);
  bool get integer => decimal.isIntegralWhenScaled(1);
  Unit? get unit => switch (words.single.text) {
    'kg' => Unit.kg,
    'lb' => Unit.lb,
    _ => null,
  };
  bool get confused => words.any((word) => word.confused);
  bool get low => words.any((word) => word.low);
  bool get shorthand => words.any((word) => word.shorthand);
  bool get comma => kind == TokenKind.sep && words.single.comma;
}

const _keywords = {
  'x': TokenKind.x,
  'sets': TokenKind.sets,
  'reps': TokenKind.reps,
  'kg': TokenKind.unit,
  'lb': TokenKind.unit,
  'bw': TokenKind.bw,
  'add': TokenKind.add,
  'at': TokenKind.at,
  'of': TokenKind.of,
  'for': TokenKind.forKeyword,
  'each': TokenKind.each,
  'rpe': TokenKind.rpe,
  'rir': TokenKind.rir,
  'fail': TokenKind.fail,
  '⟨corr⟩': TokenKind.corr,
  '⟨sep⟩': TokenKind.sep,
  'seconds': TokenKind.dur,
  'secs': TokenKind.dur,
  'minutes': TokenKind.dur,
  'mins': TokenKind.dur,
  'km': TokenKind.dist,
  'metres': TokenKind.dist,
  'meters': TokenKind.dist,
  'laps': TokenKind.dist,
};
final _number = RegExp(r'^-?(?:[0-9]+(?:\.[0-9]+)?|\.[0-9]+)$');
final _letters = RegExp(r'^[\p{L}\p{M}]+$', unicode: true);

List<Token> lex(Normalisation normalised, ExerciseResolver resolver) {
  final words = normalised.words;
  final result = <Token>[];
  for (var index = 0; index < words.length;) {
    final exercise = _exerciseAt(words, index, resolver);
    if (exercise != null) {
      result.add(exercise);
      index += exercise.words.length;
    } else {
      result.add(Token(_kind(words, index), [words[index]]));
      index++;
    }
  }
  return result;
}

Token? _exerciseAt(List<Word> words, int start, ExerciseResolver resolver) {
  var end = start + resolver.maxAliasWords;
  if (end > words.length) end = words.length;
  var fuzzyEnd = start;
  while (fuzzyEnd < end &&
      _kind(words, fuzzyEnd) == TokenKind.word &&
      _letters.hasMatch(words[fuzzyEnd].text)) {
    fuzzyEnd++;
  }
  while (end > start) {
    final phrase = words.sublist(start, end);
    final text = phrase.map((word) => word.text).toList();
    final exact = resolver.exact(text);
    if (exact.isNotEmpty) return Token(TokenKind.ex, phrase, candidates: exact);
    if (end <= fuzzyEnd) {
      final fuzzy = resolver.fuzzy(text);
      if (fuzzy.isNotEmpty) {
        return Token(TokenKind.ex, phrase, candidates: fuzzy);
      }
    }
    end--;
  }
  return null;
}

TokenKind _kind(List<Word> words, int index) {
  final word = words[index];
  final before = index > 0 ? words[index - 1].text : '';
  final after = index + 1 < words.length ? words[index + 1].text : '';
  if (word.alternateFor) return TokenKind.forOrFour;
  if (_number.hasMatch(word.text)) return TokenKind.num;
  if (word.text == 'to' &&
      _number.hasMatch(before) &&
      _number.hasMatch(after)) {
    return TokenKind.range;
  }
  if (foreignNumbers.contains(word.text) &&
      (_number.hasMatch(before) ||
          _number.hasMatch(after) ||
          _numericPrefixes.contains(before) ||
          _numericSuffixes.contains(after))) {
    return TokenKind.foreignNum;
  }
  return _keywords[word.text] ?? TokenKind.word;
}

const _numericPrefixes = {'x', 'at', 'of', 'add', 'for', 'rpe', '⟨corr⟩'};
const _numericSuffixes = {'x', 'sets', 'reps', 'kg', 'lb', 'rir', 'to'};
