import 'lexer.dart';
import 'model.dart';
import 'normaliser.dart';
import 'unicode.dart';

enum EffortKind { rpe, rir, failure }

class RawCount {
  const RawCount(this.amount, this.origin, this.cap, [this.marker]);
  final Token amount;
  final Origin origin;
  final Confidence cap;
  final Token? marker;
  List<Token> get tokens => [amount, ?marker];
}

class RawLoad {
  const RawLoad(this.tokens, this.amount, this.unit, {this.bodyweight = false});
  final List<Token> tokens;
  final Token? amount;
  final Unit? unit;
  final bool bodyweight;
}

class RawEffort {
  const RawEffort(this.tokens, this.kind, this.amount);
  final List<Token> tokens;
  final EffortKind kind;
  final Token? amount;
}

class RawGroup {
  const RawGroup({
    required this.sets,
    required this.reps,
    this.load,
    this.effort,
    this.each,
    this.ambiguity,
    this.positional = false,
    this.forLoad = false,
  });

  final RawCount? sets;
  final RawCount? reps;
  final RawLoad? load;
  final RawEffort? effort;
  final Token? each;
  final Ambiguity? ambiguity;
  final bool positional;
  final bool forLoad;
}

class GrammarResult {
  GrammarResult({
    this.groups = const [],
    this.exercise = const [],
    this.corrections = const [],
    this.refusal,
  });

  final List<RawGroup> groups;
  final List<Token> exercise;
  final List<Correction> corrections;
  final Refusal? refusal;
}

typedef _Match<T> = ({T value, int end});
typedef _Scheme = ({RawCount? sets, RawCount? reps, Ambiguity? ambiguity});

TokenKind? _kind(List<Token> tokens, int index) =>
    index < tokens.length ? tokens[index].kind : null;

bool _has(List<Token> tokens, int index, TokenKind kind) =>
    _kind(tokens, index) == kind;

RawCount _count(
  Token number, {
  Token? marker,
  Confidence? cap,
  bool bound = false,
}) => RawCount(
  number,
  bound || marker != null || number.explicitCorrection
      ? Origin.explicit
      : Origin.positional,
  cap ?? Confidence.high,
  marker,
);

Object _reading(Token token) {
  if (token.kind != TokenKind.num) return token.text;
  final number = token.number;
  return number.isFinite ? number : token.text;
}

Iterable<_Match<_Scheme>> _schemes(List<Token> tokens, int start) sync* {
  if (!_has(tokens, start, TokenKind.num)) return;
  final a = tokens[start];
  final marker = _kind(tokens, start + 1);
  if (marker == TokenKind.x && _has(tokens, start + 2, TokenKind.num)) {
    final b = tokens[start + 2];
    final swap =
        a.decimal.compareTo(b.decimal) > 0 && a.decimal.compareToInt(6) >= 0;
    final cap = swap || tokens[start + 1].confused
        ? Confidence.medium
        : Confidence.high;
    yield (
      value: (
        sets: _count(a, cap: cap),
        reps: _count(b, cap: cap),
        ambiguity: swap
            ? Ambiguity(
                'scheme',
                [
                  {'sets': _reading(a), 'reps': _reading(b)},
                  {'sets': _reading(b), 'reps': _reading(a)},
                ],
                0,
                'D1',
              )
            : null,
      ),
      end: start + 3,
    );
  } else if (marker == TokenKind.sets) {
    final sets = _count(a, marker: tokens[start + 1]);
    var end = start + 2;
    if (_has(tokens, end, TokenKind.of)) end++;
    if (_has(tokens, end, TokenKind.num)) {
      final b = tokens[end++];
      final repsMarker = _has(tokens, end, TokenKind.reps)
          ? tokens[end++]
          : null;
      yield (
        value: (
          sets: sets,
          reps: _count(b, marker: repsMarker, bound: true),
          ambiguity: null,
        ),
        end: end,
      );
    }
    yield (
      value: (sets: sets, reps: null, ambiguity: null),
      end: _has(tokens, start + 2, TokenKind.of) ? start + 3 : start + 2,
    );
  } else if (marker == TokenKind.reps) {
    final reps = _count(a, marker: tokens[start + 1]);
    final operator = _kind(tokens, start + 2);
    if ((operator == TokenKind.x || operator == TokenKind.forKeyword) &&
        _has(tokens, start + 3, TokenKind.num) &&
        _has(tokens, start + 4, TokenKind.sets)) {
      yield (
        value: (
          sets: _count(tokens[start + 3], marker: tokens[start + 4]),
          reps: reps,
          ambiguity: null,
        ),
        end: start + 5,
      );
    }
    yield (value: (sets: null, reps: reps, ambiguity: null), end: start + 2);
  }
}

_Match<RawLoad>? _load(List<Token> tokens, int start) {
  var end = start;
  if (_has(tokens, end, TokenKind.at)) end++;
  final bodyweight = _has(tokens, end, TokenKind.bw);
  if (bodyweight) {
    end++;
    if (!_has(tokens, end, TokenKind.add)) {
      return (
        value: RawLoad(
          tokens.sublist(start, end),
          null,
          null,
          bodyweight: true,
        ),
        end: end,
      );
    }
    end++;
  }
  if (!_has(tokens, end, TokenKind.num)) return null;
  final amount = tokens[end++];
  final unit = _has(tokens, end, TokenKind.unit) ? tokens[end++].unit : null;
  return (
    value: RawLoad(
      tokens.sublist(start, end),
      amount,
      unit,
      bodyweight: bodyweight,
    ),
    end: end,
  );
}

_Match<RawEffort>? _effort(List<Token> tokens, int start) {
  if (_has(tokens, start, TokenKind.rpe) &&
      _has(tokens, start + 1, TokenKind.num)) {
    return (
      value: RawEffort(
        tokens.sublist(start, start + 2),
        EffortKind.rpe,
        tokens[start + 1],
      ),
      end: start + 2,
    );
  }
  if (_has(tokens, start, TokenKind.num) &&
      _has(tokens, start + 1, TokenKind.rir)) {
    return (
      value: RawEffort(
        tokens.sublist(start, start + 2),
        EffortKind.rir,
        tokens[start],
      ),
      end: start + 2,
    );
  }
  if (_has(tokens, start, TokenKind.fail)) {
    return (
      value: RawEffort([tokens[start]], EffortKind.failure, null),
      end: start + 1,
    );
  }
  return null;
}

_Match<RawGroup> _withSuffix(
  List<Token> tokens,
  _Scheme scheme,
  RawLoad? load,
  int end, {
  bool forLoad = false,
}) {
  final effort = _effort(tokens, end);
  end = effort?.end ?? end;
  final each = _has(tokens, end, TokenKind.each) ? tokens[end++] : null;
  return (
    value: RawGroup(
      sets: scheme.sets,
      reps: scheme.reps,
      load: load,
      effort: effort?.value,
      each: each,
      ambiguity: scheme.ambiguity,
      forLoad: forLoad,
    ),
    end: end,
  );
}

Iterable<_Match<RawGroup>> _groups(List<Token> tokens, int start) sync* {
  for (final scheme in _schemes(tokens, start)) {
    yield _withSuffix(tokens, scheme.value, null, scheme.end);
    final load = _load(tokens, scheme.end);
    if (load != null) {
      yield _withSuffix(tokens, scheme.value, load.value, load.end);
    }
  }
  final load = _load(tokens, start);
  if (load != null) {
    for (final scheme in _schemes(tokens, load.end)) {
      yield _withSuffix(tokens, scheme.value, load.value, scheme.end);
    }
    final operator = _kind(tokens, load.end);
    final ambiguous = operator == TokenKind.forOrFour;
    if ((operator == TokenKind.forKeyword || ambiguous) &&
        _has(tokens, load.end + 1, TokenKind.num) &&
        (!ambiguous ||
            load.value.unit != null ||
            load.value.amount!.decimal.compareToInt(20) >= 0)) {
      var end = load.end + 2;
      final marker = _has(tokens, end, TokenKind.reps) ? tokens[end++] : null;
      yield _withSuffix(
        tokens,
        (
          sets: null,
          reps: _count(
            tokens[load.end + 1],
            marker: marker,
            bound: true,
            cap: ambiguous ? Confidence.medium : Confidence.high,
          ),
          ambiguity: ambiguous
              ? Ambiguity('scheme', ['load_for_reps', 4], 0, 'D3')
              : null,
        ),
        load.value,
        end,
        forLoad: true,
      );
    }
  }
  if (_has(tokens, start, TokenKind.num) &&
      _has(tokens, start + 1, TokenKind.num) &&
      _has(tokens, start + 2, TokenKind.num)) {
    final amount = tokens[start + 2];
    yield (
      value: RawGroup(
        sets: _count(tokens[start], cap: Confidence.low),
        reps: _count(tokens[start + 1], cap: Confidence.low),
        load: RawLoad([amount], amount, null),
        positional: true,
      ),
      end: start + 3,
    );
  }
}

class _Path {
  const _Path(this.group, this.next);
  final RawGroup group;
  final _Path? next;
}

({List<RawGroup> groups, Refusal? refusal}) _parseGroups(List<Token> tokens) {
  final repeated = <int, List<_Path>>{};
  final complete = <_Path>[];
  Token? missing;
  var farthest = 0;
  for (var start = tokens.length - 1; start >= 0; start--) {
    for (final match in _groups(tokens, start)) {
      if (start == 0 && match.end > farthest) farthest = match.end;
      if (match.value.reps == null) {
        if (start == 0 && match.end == tokens.length) {
          missing = match.value.sets?.marker;
        }
        continue;
      }
      final paths = <_Path>[
        if (match.end == tokens.length)
          _Path(match.value, null)
        else if (match.value.forLoad)
          for (final next in repeated[match.end] ?? const <_Path>[])
            _Path(match.value, next),
      ];
      if (match.value.forLoad && paths.isNotEmpty) {
        (repeated[start] ??= []).addAll(
          paths.take(2 - (repeated[start]?.length ?? 0)),
        );
      }
      if (start == 0 && paths.isNotEmpty) complete.addAll(paths);
    }
  }
  if (complete.length == 1) {
    final groups = <RawGroup>[];
    for (_Path? path = complete.single; path != null; path = path.next) {
      groups.add(path.group);
    }
    return (groups: groups, refusal: null);
  }
  if (complete.length > 1) {
    // D10 is defensive. Complete group forms are disjoint, and only the
    // deterministic load FOR reps form can repeat within a segment.
    return (
      groups: [],
      refusal: Refusal(RefusalCode.ambiguousScheme, _span(tokens)),
    );
  }
  for (var index = 1; index < tokens.length; index++) {
    if (tokens[index].kind != TokenKind.forOrFour) continue;
    final left = tokens[index - 1];
    if (left.kind == TokenKind.num && left.decimal.compareToInt(20) < 0) {
      return (
        groups: [],
        refusal: Refusal(RefusalCode.ambiguousScheme, tokens[index].span),
      );
    }
  }
  final units = tokens.where((token) => token.kind == TokenKind.unit).toList();
  if (units.map((token) => token.unit).toSet().length > 1) {
    return (
      groups: [],
      refusal: Refusal(RefusalCode.conflictingUnits, _span(units)),
    );
  }
  final word = tokens
      .where((token) => token.kind == TokenKind.word)
      .firstOrNull;
  if (word != null) {
    return (groups: [], refusal: Refusal(RefusalCode.unparsedSpan, word.span));
  }
  if (missing != null) {
    return (
      groups: [],
      refusal: Refusal(RefusalCode.missingReps, missing.span),
    );
  }
  return (
    groups: [],
    refusal: Refusal(
      RefusalCode.unparsedSpan,
      tokens.isEmpty
          ? null
          : tokens[farthest < tokens.length ? farthest : tokens.length - 1]
                .span,
    ),
  );
}

SourceSpan _span(Iterable<Token> tokens) =>
    coverSpans(tokens.map((token) => token.span));

typedef _Field = ({String slot, List<Token> tokens, Token? amount});

Iterable<_Field> _fields(RawGroup group) sync* {
  if (group.sets case final sets?) {
    yield (slot: 'sets', tokens: sets.tokens, amount: sets.amount);
  }
  if (group.reps case final reps?) {
    yield (slot: 'reps', tokens: reps.tokens, amount: reps.amount);
  }
  if (group.load case final load?) {
    yield (slot: 'load', tokens: load.tokens, amount: load.amount);
  }
  if (group.effort case final effort?) {
    yield (slot: 'effort', tokens: effort.tokens, amount: effort.amount);
  }
  if (group.each case final each?) {
    yield (slot: 'each_side', tokens: [each], amount: null);
  }
}

_Field? _replacement(List<Token> tokens, int start) {
  final effort = _effort(tokens, start);
  if (effort != null) {
    return (
      slot: 'effort',
      tokens: effort.value.tokens,
      amount: effort.value.amount,
    );
  }
  final load = _load(tokens, start);
  if (load != null &&
      (load.value.unit != null ||
          load.value.bodyweight ||
          _has(tokens, start, TokenKind.at))) {
    return (slot: 'load', tokens: load.value.tokens, amount: load.value.amount);
  }
  final kind = _kind(tokens, start);
  if (kind == TokenKind.each) {
    return (slot: 'each_side', tokens: [tokens[start]], amount: null);
  }
  if (kind != TokenKind.num) return null;
  final slot = switch (_kind(tokens, start + 1)) {
    TokenKind.reps => 'reps',
    TokenKind.sets => 'sets',
    _ => '',
  };
  return (
    slot: slot,
    tokens: tokens.sublist(start, start + (slot.isEmpty ? 1 : 2)),
    amount: tokens[start],
  );
}

_Field? _target(List<Token> shape, int marker, String slot) {
  _Field? best;
  var start = 0;
  while (start < marker) {
    _Match<RawGroup>? furthest;
    for (final match in _groups(shape, start)) {
      if (furthest == null ||
          match.end > furthest.end ||
          (match.end == furthest.end && furthest.value.reps == null)) {
        furthest = match;
      }
    }
    if (furthest == null) break;
    best = null;
    var latest = -1;
    for (final field in _fields(furthest.value)) {
      if (slot.isEmpty && field.amount == null ||
          slot.isNotEmpty && slot != field.slot) {
        continue;
      }
      final index = field.tokens
          .map(shape.indexOf)
          .reduce((a, b) => a > b ? a : b);
      if (index < marker && index > latest) {
        latest = index;
        best = field;
      }
    }
    if (!furthest.value.forLoad || furthest.end >= marker) break;
    // Move into a later implicit pyramid group only if it begins before CORR.
    if (!_groups(shape, furthest.end).any((match) => match.value.forLoad)) {
      break;
    }
    start = furthest.end;
  }
  return best;
}

typedef _Repair = ({
  List<Token> tokens,
  List<Correction> corrections,
  Refusal? refusal,
});

Iterable<Token> _tailWithoutCorrections(List<Token> tokens, int start) sync* {
  for (var index = start; index < tokens.length; index++) {
    if (tokens[index].kind != TokenKind.corr) {
      yield tokens[index];
      continue;
    }
    final replacement = _replacement(tokens, index + 1);
    if (replacement == null) return;
    index += replacement.tokens.length;
  }
}

_Repair _repair(List<Token> input) {
  final tokens = input.toList();
  final corrections = <Correction>[];
  var marker = tokens.indexWhere((token) => token.kind == TokenKind.corr);
  while (marker >= 0) {
    final replacement = _replacement(tokens, marker + 1);
    if (replacement == null) {
      return (
        tokens: tokens,
        corrections: corrections,
        refusal: Refusal(RefusalCode.unparsedSpan, tokens[marker].span),
      );
    }
    final after = marker + 1 + replacement.tokens.length;
    final prefix = tokens.sublist(0, marker);
    final shape = [...prefix, ..._tailWithoutCorrections(tokens, after)];
    final target =
        _target(shape, marker, replacement.slot) ??
        _target(prefix, marker, replacement.slot);
    if (target == null) {
      return (
        tokens: tokens,
        corrections: corrections,
        refusal: Refusal(RefusalCode.unparsedSpan, tokens[marker].span),
      );
    }
    final numberOnly =
        replacement.slot.isEmpty ||
        target.slot == 'sets' ||
        target.slot == 'reps';
    final old = numberOnly ? [target.amount!] : target.tokens;
    final received = numberOnly ? [replacement.amount!] : replacement.tokens;
    final span = _span(replacement.tokens);
    final changed = [
      for (final token in received)
        Token(
          token.kind,
          token == replacement.amount && numberOnly
              ? [
                  Word(
                    token.words.single.text,
                    token.span,
                    confused: replacement.tokens.any((part) => part.confused),
                    low: token.low,
                    shorthand: token.shorthand,
                  ),
                ]
              : token.words,
          correctionSpan: span,
          explicitCorrection: replacement.slot.isNotEmpty,
        ),
    ];
    corrections.add(
      Correction(
        target.slot,
        _correctionValue(old),
        _correctionValue(received),
      ),
    );
    final anchor = tokens.indexOf(old.first);
    tokens.removeRange(marker, after);
    tokens.removeWhere(old.contains);
    tokens.insertAll(anchor, changed);
    marker = tokens.indexWhere((token) => token.kind == TokenKind.corr);
  }
  return (tokens: tokens, corrections: corrections, refusal: null);
}

Object _correctionValue(List<Token> tokens) => tokens.length == 1
    ? _reading(tokens.single)
    : tokens.map((token) => token.text).join(' ');

GrammarResult parseGrammar(List<Token> tokens) {
  for (final token in tokens) {
    final code = switch (token.kind) {
      TokenKind.dur => RefusalCode.unsupportedDuration,
      TokenKind.dist => RefusalCode.unsupportedDistance,
      TokenKind.foreignNum => RefusalCode.unsupportedLanguage,
      TokenKind.range => RefusalCode.unsupportedRange,
      _ => null,
    };
    if (code != null) return GrammarResult(refusal: Refusal(code, token.span));
  }
  final exercises = tokens
      .where((token) => token.kind == TokenKind.ex)
      .toList();
  if (exercises.length > 1) {
    return GrammarResult(
      refusal: Refusal(RefusalCode.multipleExercises, exercises[1].span),
    );
  }
  var begin = 0;
  if (_has(tokens, 0, TokenKind.ex)) {
    begin = 1;
  } else if (exercises.isEmpty) {
    while (_has(tokens, begin, TokenKind.word) &&
        _exerciseWord.hasMatch(tokens[begin].text)) {
      begin++;
    }
    if (begin == tokens.length) begin = 0;
  }
  final exercise = tokens.sublist(0, begin);
  final groupTokens = tokens.sublist(begin);
  final literal = _segments(groupTokens, exercise);
  if (literal.refusal == null || !groupTokens.any((token) => token.comma)) {
    return literal;
  }
  // Full stops and commas may also be speech punctuation (Orrery P5).
  final withoutCommas = _segments(
    groupTokens.where((token) => !token.comma).toList(),
    exercise,
  );
  return withoutCommas.refusal == null ? withoutCommas : literal;
}

final _exerciseWord = RegExp(r'^[\p{L}\p{M}]+$', unicode: true);

GrammarResult _segments(List<Token> tokens, List<Token> exercise) {
  final groups = <RawGroup>[];
  final corrections = <Correction>[];
  var start = 0;
  for (var end = 0; end <= tokens.length; end++) {
    if (end < tokens.length && tokens[end].kind != TokenKind.sep) continue;
    final repaired = _repair(tokens.sublist(start, end));
    corrections.addAll(repaired.corrections);
    final parsed = repaired.refusal == null
        ? _parseGroups(repaired.tokens)
        : null;
    final refusal = repaired.refusal ?? parsed?.refusal;
    if (refusal != null) {
      return GrammarResult(
        refusal: refusal,
        exercise: exercise,
        corrections: corrections,
      );
    }
    groups.addAll(parsed!.groups);
    start = end + 1;
  }
  return GrammarResult(
    groups: groups,
    exercise: exercise,
    corrections: corrections,
  );
}
