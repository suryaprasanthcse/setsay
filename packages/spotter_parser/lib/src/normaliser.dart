import 'decimal.dart';
import 'model.dart';
import 'unicode.dart';

class Word {
  const Word(
    this.text,
    this.span, {
    this.confused = false,
    this.low = false,
    this.shorthand = false,
    this.alternateFor = false,
    this.comma = false,
  });

  final String text;
  final SourceSpan span;
  final bool confused;
  final bool low;
  final bool shorthand;
  final bool alternateFor;
  final bool comma;

  double? get number => double.tryParse(text);
}

class Normalisation {
  Normalisation(Iterable<Word> words, {this.refusal})
    : words = List.unmodifiable(words);

  final List<Word> words;
  final Refusal? refusal;
  String get text => words.map((word) => word.text).join(' ');
  Iterable<TokenSpan> get spans sync* {
    for (var index = 0; index < words.length; index++) {
      final span = words[index].span;
      yield (token: index, start: span.start, end: span.end);
    }
  }
}

final _atom = RegExp(
  r'-?(?:[0-9]+(?:\.[0-9]+)?|\.[0-9]+)|[\p{L}\p{M}]+|[^\s]',
  unicode: true,
);
final _finalPunctuation = RegExp(r'''[.!?,;:'"…]+$''');
const _fillers = {'um', 'uh', 'okay', 'so', 'like', 'just', 'did', 'done'};
const _small = {
  'zero': 0,
  'one': 1,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
  'seven': 7,
  'eight': 8,
  'nine': 9,
  'ten': 10,
  'eleven': 11,
  'twelve': 12,
  'thirteen': 13,
  'fourteen': 14,
  'fifteen': 15,
  'sixteen': 16,
  'seventeen': 17,
  'eighteen': 18,
  'nineteen': 19,
};
const _tens = {
  'twenty': 20,
  'thirty': 30,
  'forty': 40,
  'fifty': 50,
  'sixty': 60,
  'seventy': 70,
  'eighty': 80,
  'ninety': 90,
};
const foreignNumbers = {'teen', 'char', 'moonu', 'naalu'};
const _unitForms = {
  'kg',
  'kgs',
  'kilo',
  'kilos',
  'kilogram',
  'kilograms',
  'k',
  'ks',
  'lb',
  'lbs',
  'pound',
  'pounds',
};
const _setForms = {'set', 'sets', 'rounds', 'sits', 'sex'};
const _repForms = {'rep', 'reps', 'repetitions', 'wraps', 'reputations'};
const _multipliers = {'x', 'by', 'into', 'times', '×', '/', '*'};
const _numericConfusions = {'ate': '8', 'to': '2', 'too': '2', 'won': '1'};
const _countFollowers = {..._setForms, ..._repForms, ..._unitForms, 'rir'};
const _numberIntroducers = {
  'at',
  '@',
  'with',
  'of',
  'for',
  'add',
  'plus',
  'extra',
  'added',
  'rpe',
  '⟨corr⟩',
  ..._multipliers,
};

Normalisation normalise(String input) {
  // N12 counts the transcript, independent of expansion or filler removal.
  if (input.runes.take(501).length > 500) {
    return Normalisation([], refusal: const Refusal(RefusalCode.tooLong));
  }
  final raw = _surfaceWords(input);
  final words = _confusions(_synonyms(_fractions(_numbers(raw))));
  if (words.isEmpty) {
    return Normalisation(
      [],
      refusal: const Refusal(RefusalCode.emptyTranscript),
    );
  }
  return Normalisation(words);
}

/// Shared spelling rules for catalog keys. Scheme rules never rewrite aliases.
List<String> aliasWords(String alias) => [
  for (final word in _surfaceWords(alias)) _exerciseSpelling(word.text),
];

List<Word> _surfaceWords(String input) {
  final canonical = unicodeNormalise(input);
  final text = canonical.text.trimRight().replaceFirst(_finalPunctuation, '');
  return [
    for (final match in _atom.allMatches(text))
      if (!_fillers.contains(match[0]) && match[0] != '.')
        Word(
          match[0]!,
          coverSpans(canonical.spans.getRange(match.start, match.end)),
        ),
  ];
}

String _exerciseSpelling(String word) => switch (word) {
  'dumble' || 'dumbel' => 'dumbbell',
  'squad' => 'squat',
  _ => word,
};

String? _at(List<Word> words, int index) =>
    index >= 0 && index < words.length ? words[index].text : null;

bool _isNumber(Word? word) => word != null && _digitWord.hasMatch(word.text);

final _digitWord = RegExp(r'^-?(?:[0-9]+(?:\.[0-9]+)?|\.[0-9]+)$');

bool _looksNumeric(List<Word> words, int index) {
  final text = _at(words, index);
  return text != null &&
      (_digitWord.hasMatch(text) ||
          _numericConfusions.containsKey(text) ||
          foreignNumbers.contains(text));
}

Word _combine(
  List<Word> words,
  int start,
  int end,
  String text, {
  bool confused = false,
  bool low = false,
  bool shorthand = false,
  bool alternateFor = false,
  bool comma = false,
}) => Word(
  text,
  coverSpans(words.getRange(start, end).map((word) => word.span)),
  confused: confused,
  low: low,
  shorthand: shorthand,
  alternateFor: alternateFor,
  comma: comma,
);

({int value, int end})? _underHundred(List<Word> words, int start) {
  final first = _at(words, start);
  final tens = _tens[first];
  if (tens != null) {
    final next = _at(words, start + 1) == '-' ? start + 2 : start + 1;
    final units = _small[_at(words, next)];
    return units != null && units > 0 && units < 10
        ? (value: tens + units, end: next + 1)
        : (value: tens, end: start + 1);
  }
  final value = _small[first];
  return value == null ? null : (value: value, end: start + 1);
}

List<Word> _numbers(List<Word> words) {
  final result = <Word>[];
  for (var index = 0; index < words.length;) {
    final first = words[index].text;
    // S1 recorded "a 10060" and "a 100" in an explicitly introduced load.
    if (first == 'a' &&
        {'at', '@', 'with'}.contains(result.lastOrNull?.text) &&
        index + 2 < words.length &&
        _isNumber(words[index + 1]) &&
        _unitForms.contains(words[index + 2].text)) {
      result.add(_combine(words, index, index + 2, words[index + 1].text));
      index += 2;
      continue;
    }
    final units = _small[first] ?? (first == 'a' ? 1 : null);
    var end = index + 1;
    int? value;
    var shorthand = false;
    if (units != null &&
        units > 0 &&
        units < 10 &&
        _at(words, end) == 'hundred') {
      end++;
      final remainderStart = _at(words, end) == 'and' ? end + 1 : end;
      final remainder = _underHundred(words, remainderStart);
      final digits = int.tryParse(_at(words, remainderStart) ?? '');
      value = units * 100;
      if (remainder != null) {
        value += remainder.value;
        end = remainder.end;
      } else if (digits != null &&
          digits >= 0 &&
          digits < 100 &&
          (_at(words, end) == 'and' ||
              _unitForms.contains(_at(words, end + 1)))) {
        value += digits;
        end = remainderStart + 1;
      }
    } else if (units != null &&
        first != 'a' &&
        units > 0 &&
        units < 10 &&
        _tens.containsKey(_at(words, end))) {
      final remainder = _underHundred(words, end)!;
      if (_loadPosition(result, words, remainder.end)) {
        value = units * 100 + remainder.value;
        end = remainder.end;
        shorthand = true;
      }
    }
    if (value == null) {
      final simple = _underHundred(words, index);
      value = simple?.value;
      end = simple?.end ?? end;
      if (first == 'dozen') value = 12;
      if (first == 'couple') value = 2;
      if (first == 'a' &&
          (_setForms.contains(_at(words, end)) ||
              _repForms.contains(_at(words, end)) ||
              _at(words, end) == 'times')) {
        value = 1;
      }
    }
    result.add(
      value == null
          ? words[index]
          : _combine(
              words,
              index,
              end,
              value.toString(),
              confused: first == 'two' && end == index + 1,
              low: first == 'couple',
              shorthand: shorthand,
              alternateFor: first == 'four' && end == index + 1,
            ),
    );
    index = end;
  }
  return result;
}

bool _loadPosition(List<Word> prefix, List<Word> words, int following) {
  final before = _at(prefix, prefix.length - 1);
  final after = _at(words, following);
  if (_multipliers.contains(before) ||
      _setForms.contains(before) ||
      {'of', 'for', 'rpe'}.contains(before)) {
    return false;
  }
  if (_unitForms.contains(after) ||
      (after == 'kay' && _at(words, following + 1) == 'gee') ||
      (after == 'k' && _at(words, following + 1) == 'g') ||
      {'at', '@'}.contains(before) ||
      (before == 'with' && _at(prefix, prefix.length - 2) != 'bw') ||
      {'for', 'four'}.contains(after)) {
    return true;
  }
  if ({'add', 'plus', 'with', 'added', 'extra'}.contains(before) &&
      {'bw', 'weight', 'bodyweight'}.contains(_at(prefix, prefix.length - 2))) {
    return true;
  }
  if (after != null &&
      !{'rpe', 'each', 'to', 'till', ',', 'then', 'and'}.contains(after)) {
    return false;
  }
  final last = prefix.length - 1;
  if (_repForms.contains(before)) return true;
  return _looksNumeric(prefix, last) &&
      (_multipliers.contains(_at(prefix, last - 1)) ||
          _setForms.contains(_at(prefix, last - 1)) ||
          _at(prefix, last - 1) == 'of' ||
          _looksNumeric(prefix, last - 1));
}

List<Word> _fractions(List<Word> words) {
  final result = <Word>[];
  for (var index = 0; index < words.length; index++) {
    final word = words[index];
    final previous = result.lastOrNull;
    if (word.text == 'and' &&
        _at(words, index + 1) == 'a' &&
        _at(words, index + 2) == 'half' &&
        _isNumber(previous)) {
      result.removeLast();
      result.add(
        Word(
          Decimal.parse(previous!.text).plusHalf(),
          coverSpans([previous.span, words[index + 2].span]),
          confused: previous.confused,
          low: previous.low,
          shorthand: previous.shorthand,
        ),
      );
      index += 2;
      continue;
    }
    if (word.text == 'point' &&
        _looksNumeric(words, index + 1) &&
        _isNumber(words[index + 1]) &&
        !words[index + 1].text.contains('.') &&
        !words[index + 1].text.startsWith('-')) {
      final whole = _isNumber(previous) && !previous!.text.contains('.')
          ? result.removeLast()
          : null;
      var end = index + 2;
      final fraction = StringBuffer(words[index + 1].text);
      if (fraction.length == 1) {
        while (_at(words, end)?.isSingleDigit ?? false) {
          fraction.write(words[end++].text);
        }
      }
      final parts = words.getRange(index, end);
      result.add(
        Word(
          '${whole?.text ?? ''}.$fraction',
          coverSpans([
            if (whole != null) whole.span,
            ...parts.map((word) => word.span),
          ]),
          confused:
              whole?.confused == true || parts.any((word) => word.confused),
          low: whole?.low == true || parts.any((word) => word.low),
          shorthand: whole?.shorthand == true,
        ),
      );
      index = end - 1;
      continue;
    }
    result.add(word);
  }
  return result;
}

extension on String {
  bool get isSingleDigit => length == 1 && _digitWord.hasMatch(this);
}

const _phrases = {
  'reps in reserve': 'rir',
  'in the tank': 'rir',
  'in reserve': 'rir',
  'each side': 'each',
  'per side': 'each',
  'each arm': 'each',
  'each leg': 'each',
  'per hand': 'each',
  'each hand': 'each',
  'per arm': 'each',
  'body weight': 'bw',
  'own weight': 'bw',
  'bodyweight': 'bw',
  'k g': 'kg',
  'kay gee': 'kg',
  'r p e': 'rpe',
  'at rpe': 'rpe',
  'at r p e': 'rpe',
  'to failure': 'fail',
  'till failure': 'fail',
  'failure': 'fail',
  'i mean': '⟨corr⟩',
  'make that': '⟨corr⟩',
  'no': '⟨corr⟩',
  'sorry': '⟨corr⟩',
  'actually': '⟨corr⟩',
  'wait': '⟨corr⟩',
};

List<Word> _synonyms(List<Word> words) {
  final result = <Word>[];
  for (var index = 0; index < words.length; index++) {
    final text = words[index].text;
    final previous = result.lastOrNull?.text;
    final afterNumber = _looksNumeric(result, result.length - 1);
    String? canonical;
    var matchedLength = 1;
    for (var length = 4; length >= 1; length--) {
      final end = index + length;
      if (end > words.length) continue;
      final phrase = words
          .getRange(index, end)
          .map((word) => word.text)
          .join(' ');
      final mapped = _phrases[phrase];
      if (mapped == null || (mapped == 'rir' && !afterNumber)) continue;
      canonical = mapped;
      matchedLength = length;
      break;
    }
    canonical ??= switch (text) {
      'kgs' || 'kilo' || 'kilos' || 'kilogram' || 'kilograms' => 'kg',
      'lbs' || 'pound' || 'pounds' => 'lb',
      'plus' || 'with' || 'added' || 'extra' when previous == 'bw' => 'add',
      'with' || '@'
          when _looksNumeric(words, index + 1) ||
              {
                'bw',
                'bodyweight',
                'body',
                'own',
              }.contains(_at(words, index + 1)) =>
        'at',
      'set' || 'sets' || 'rounds' when afterNumber => 'sets',
      'rep' || 'reps' when afterNumber => 'reps',
      'repetitions' when afterNumber && _at(words, index + 1) != 'of' => 'reps',
      _ => null,
    };
    if (canonical != null) {
      result.add(_combine(words, index, index + matchedLength, canonical));
      index += matchedLength - 1;
    } else {
      result.add(words[index]);
    }
  }
  return result;
}

List<Word> _confusions(List<Word> words) {
  final result = <Word>[];
  var seenNumber = false;
  for (var index = 0; index < words.length; index++) {
    final word = words[index];
    final text = word.text;
    final before = result.lastOrNull?.text;
    final after = _at(words, index + 1);
    final afterNumber = _looksNumeric(result, result.length - 1);
    final beforeNumber = _looksNumeric(words, index + 1);
    final afterLoad =
        afterNumber ||
        (_unitForms.contains(before) &&
            _looksNumeric(result, result.length - 2));
    final afterReps =
        before == 'reps' && _looksNumeric(result, result.length - 2);
    if (_multipliers.contains(text) &&
        (afterNumber || afterReps) &&
        beforeNumber) {
      result.add(Word('x', word.span, confused: text == '/' || text == '*'));
    } else if (text == 'times' && afterNumber) {
      result.add(Word('reps', word.span));
    } else if ((text == 'for' || word.alternateFor) &&
        afterLoad &&
        beforeNumber) {
      result.add(Word(text, word.span, alternateFor: true));
    } else if (text == 'to' && afterNumber && beforeNumber) {
      result.add(word);
    } else if (_numericConfusions.containsKey(text) &&
        (afterNumber ||
            beforeNumber ||
            _countFollowers.contains(after) ||
            {'x', 'by', 'into', 'times', 'to'}.contains(after) ||
            _numberIntroducers.contains(before))) {
      result.add(Word(_numericConfusions[text]!, word.span, confused: true));
    } else if (afterNumber &&
        {'sits', 'sex', 'wraps', 'reputations'}.contains(text)) {
      final keyword = _setForms.contains(text) ? 'sets' : 'reps';
      result.add(Word(keyword, word.span, confused: true));
    } else if (afterNumber && (text == 'k' || text == 'ks')) {
      result.add(Word('kg', word.span, confused: true));
    } else if (!seenNumber &&
        (text == 'forces' || text == 'force') &&
        (after == 'of' && _looksNumeric(words, index + 2) ||
            text == 'forces' && beforeNumber)) {
      result.add(Word('4', word.span, confused: true));
      result.add(Word('sets', word.span, confused: true));
    } else if (seenNumber &&
        after == 'of' &&
        {'repetition', 'repetitions', 'reputation'}.contains(text)) {
      result.add(_combine(words, index, index + 2, 'rpe', confused: true));
      index++;
    } else if (!seenNumber && _exerciseSpelling(text) != text) {
      result.add(Word(_exerciseSpelling(text), word.span, confused: true));
    } else if (text == ',' || text == 'and' || text == 'then') {
      result.add(Word('⟨sep⟩', word.span, comma: text == ','));
    } else {
      result.add(word.alternateFor ? Word(text, word.span) : word);
    }
    seenNumber = seenNumber || _looksNumeric(result, result.length - 1);
  }
  return result;
}
