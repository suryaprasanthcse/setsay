import 'decimal.dart';
import 'grammar.dart';
import 'lexer.dart';
import 'model.dart';
import 'unicode.dart';

typedef TypedGroup = ({Group? group, Refusal? refusal});

TypedGroup typeGroup(RawGroup raw, Unit preferredUnit, int? lastLoadGrams) {
  final sets = raw.sets;
  final reps = raw.reps;
  if (reps == null) {
    return (
      group: null,
      refusal: Refusal(RefusalCode.missingReps, sets?.amount.span),
    );
  }
  if (sets != null && !_validInteger(sets.amount, 1, 20)) {
    return _outOfRange([sets.amount]);
  }
  if (!_validInteger(reps.amount, 1, 100)) return _outOfRange([reps.amount]);

  Slot<Load>? load;
  var unusual = false;
  if (raw.load case final syntax?) {
    final amount = syntax.amount?.decimal;
    final unit = syntax.unit ?? preferredUnit;
    if (amount != null && !_validLoad(amount, unit, syntax.bodyweight)) {
      return _outOfRange(syntax.tokens);
    }
    final grams =
        amount?.roundScaled(unit.gramNumerator, unit.gramDenominator) ?? 0;
    unusual =
        amount != null &&
        (_isHundredsMisrecognition(amount) ||
            (lastLoadGrams != null &&
                (grams > lastLoadGrams * 2.0 || grams < lastLoadGrams / 2)));
    final inferred = amount != null && syntax.unit == null;
    final nearLast =
        lastLoadGrams != null &&
        (grams - lastLoadGrams).abs() <= lastLoadGrams * 0.3;
    final origin = raw.positional
        ? Origin.positional
        : inferred
        ? Origin.inferredUnit
        : Origin.explicit;
    var confidence = raw.positional || unusual || (inferred && !nearLast)
        ? Confidence.low
        : inferred || raw.ambiguity?.rule == 'D3'
        ? Confidence.medium
        : Confidence.high;
    if (syntax.tokens.any((token) => token.shorthand)) {
      confidence = confidence.cappedAt(Confidence.medium);
    }
    load = _slot<Load>(
      syntax.bodyweight
          ? BodyweightLoad(grams, amount == null ? null : unit)
          : ExternalLoad(grams, unit),
      origin,
      syntax.tokens,
      confidence,
    );
  }

  Slot<Effort>? effort;
  if (raw.effort case final syntax?) {
    Effort value;
    switch (syntax.kind) {
      case EffortKind.rpe:
        final number = syntax.amount!.decimal;
        if (number.compareToInt(5) < 0 ||
            number.compareToInt(10) > 0 ||
            !number.isIntegralWhenScaled(2)) {
          return _outOfRange(syntax.tokens);
        }
        value = Rpe(number.roundScaled(10));
      case EffortKind.rir:
        if (!_validInteger(syntax.amount!, 0, 6)) {
          return _outOfRange(syntax.tokens);
        }
        value = Rir(syntax.amount!.number.toInt());
      case EffortKind.failure:
        value = const Failure();
    }
    effort = _slot(value, Origin.explicit, syntax.tokens, Confidence.high);
  }

  return (
    group: Group(
      sets: sets == null ? _default(1) : _typedCount(sets),
      reps: _typedCount(reps),
      load: load,
      effort: effort,
      eachSide: raw.each == null
          ? _default(false)
          : _slot(true, Origin.explicit, [raw.each!], Confidence.high),
      unusualLoad: unusual,
    ),
    refusal: null,
  );
}

bool _validInteger(Token token, int min, int max) =>
    token.integer &&
    token.decimal.compareToInt(min) >= 0 &&
    token.decimal.compareToInt(max) <= 0;

bool _validLoad(Decimal amount, Unit unit, bool bodyweight) {
  if (amount.coefficient.isNegative) return false;
  if (bodyweight) {
    return amount.coefficient * BigInt.from(unit.gramNumerator) <=
        amount.scale * BigInt.from(200000 * unit.gramDenominator);
  }
  return amount.compareToInt(unit == Unit.kg ? 500 : 1100) <= 0;
}

bool _isHundredsMisrecognition(Decimal amount) =>
    (amount.compareToInt(1100) >= 0 && amount.compareToInt(1199) <= 0) ||
    (amount.compareToInt(10000) >= 0 && amount.compareToInt(10099) <= 0);

TypedGroup _outOfRange(List<Token> tokens) =>
    (group: null, refusal: Refusal(RefusalCode.outOfRange, _slotSpan(tokens)));

Slot<T> _default<T>(T value) =>
    Slot(value, Origin.grammarDefault, null, Confidence.high);

Slot<int> _typedCount(RawCount count) => _slot(
  count.amount.number.toInt(),
  count.origin,
  count.amount.correctionSpan == null ? count.tokens : [count.amount],
  count.cap,
);

SourceSpan _slotSpan(List<Token> tokens) {
  final corrected = tokens.map((token) => token.correctionSpan).nonNulls;
  if (corrected.isNotEmpty) return coverSpans(corrected);
  return coverSpans(tokens.map((token) => token.span));
}

Slot<T> _slot<T>(T value, Origin origin, List<Token> tokens, Confidence base) {
  final confused = tokens.any((token) => token.confused);
  final low = tokens.any((token) => token.low);
  return Slot(
    value,
    confused ? Origin.confusionMap : origin,
    _slotSpan(tokens),
    base.cappedAt(
      low
          ? Confidence.low
          : confused
          ? Confidence.medium
          : Confidence.high,
    ),
  );
}

bool _canDisagree(Origin origin) =>
    origin == Origin.explicit || origin == Origin.confusionMap;

Slot<ExerciseRef> compareExercise(
  Slot<ExerciseRef> exercise,
  Slot<ExerciseRef> other,
) {
  final a = exercise.value.exerciseId;
  final b = other.value.exerciseId;
  return _canDisagree(exercise.origin) && a != null && b != null && a != b
      ? exercise.cappedAt(Confidence.low)
      : exercise;
}

Slot<T>? _compareSlot<T>(
  Slot<T>? slot,
  Slot<T>? alternative,
  bool Function(T, T) sameValue,
) {
  if (slot == null || alternative == null || !_canDisagree(slot.origin)) {
    return slot;
  }
  return sameValue(slot.value, alternative.value)
      ? slot
      : slot.cappedAt(Confidence.low);
}

Group compareGroup(Group group, Group other) => Group(
  sets: _compareSlot(group.sets, other.sets, (a, b) => a == b)!,
  reps: _compareSlot(group.reps, other.reps, (a, b) => a == b)!,
  load: _compareSlot(
    group.load,
    other.load,
    (a, b) =>
        a.runtimeType == b.runtimeType &&
        a.grams == b.grams &&
        a.unitEntered == b.unitEntered,
  ),
  effort: _compareSlot(
    group.effort,
    other.effort,
    (a, b) => switch ((a, b)) {
      (Rpe(:final tenths), Rpe(tenths: final other)) => tenths == other,
      (Rir(:final reps), Rir(reps: final other)) => reps == other,
      (Failure(), Failure()) => true,
      _ => false,
    },
  ),
  eachSide: _compareSlot(group.eachSide, other.eachSide, (a, b) => a == b)!,
  unusualLoad: group.unusualLoad,
);
