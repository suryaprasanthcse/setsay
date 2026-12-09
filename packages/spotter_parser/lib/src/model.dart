import 'dart:convert';

const parserVersion = '0.1.0';

enum Unit {
  kg(1000, 1),
  lb(45359237, 100000);

  const Unit(this.gramNumerator, this.gramDenominator);
  final int gramNumerator;
  final int gramDenominator;

  double get gramsPerUnit => gramNumerator / gramDenominator;
}

enum Confidence {
  low,
  medium,
  high;

  Confidence cappedAt(Confidence limit) => index <= limit.index ? this : limit;
}

enum Origin {
  explicit('explicit'),
  positional('positional'),
  grammarDefault('grammar_default'),
  inferredUnit('inferred_unit'),
  confusionMap('confusion_map'),
  ai('ai');

  const Origin(this.code);
  final String code;
}

enum RefusalCode {
  emptyTranscript('empty-transcript'),
  tooLong('too-long'),
  unsupportedLanguage('unsupported-language'),
  unsupportedDuration('unsupported-duration'),
  unsupportedDistance('unsupported-distance'),
  unsupportedRange('unsupported-range'),
  multipleExercises('multiple-exercises'),
  ambiguousScheme('ambiguous-scheme'),
  missingReps('missing-reps'),
  conflictingUnits('conflicting-units'),
  outOfRange('out-of-range'),
  unparsedSpan('unparsed-span');

  const RefusalCode(this.code);
  final String code;
}

enum InputSource { voice, manual }

enum ExerciseMatch { alias, fuzzy, recent, none }

enum ParseStatus { parsed, refused }

/// Half-open UTF-16 offsets suitable for String.substring on the transcript.
typedef SourceSpan = ({int start, int end});
typedef TokenSpan = ({int token, int start, int end});

List<int>? _spanJson(SourceSpan? span) =>
    span == null ? null : [span.start, span.end];

class ParseInput {
  ParseInput(
    this.transcript, {
    Iterable<String> alternatives = const [],
    this.locale = 'en-IN',
    this.source = InputSource.voice,
  }) : alternatives = List.unmodifiable(alternatives);

  final String transcript;
  final List<String> alternatives;
  final String locale;
  final InputSource source;

  Map<String, Object?> toJson() => {
    'transcript': transcript,
    'alternatives': alternatives,
    'locale': locale,
  };
}

/// A shared or member-created exercise supplied by the caller's catalog.
class CatalogExercise {
  CatalogExercise(this.id, this.label, {Iterable<String> aliases = const []})
    : aliases = List.unmodifiable(aliases);

  final String id;
  final String label;
  final List<String> aliases;
}

/// An observed use of an exercise. Loads are stored in grams.
class ExerciseHistory {
  const ExerciseHistory(this.exerciseId, this.at, {this.loadGrams});

  final String exerciseId;
  final DateTime at;
  final int? loadGrams;
}

/// The exercise catalog and history snapshot used to interpret a transcript.
class ParseContext {
  ParseContext({
    this.preferredUnit = Unit.kg,
    Iterable<CatalogExercise> catalog = const [],
    Iterable<ExerciseHistory> history = const [],
    this.now,
  }) : catalog = List.unmodifiable(catalog),
       history = List.unmodifiable(history);

  final Unit preferredUnit;
  final List<CatalogExercise> catalog;
  final List<ExerciseHistory> history;

  /// Enables the 30-minute fallback. Supplied by the caller for determinism.
  final DateTime? now;
}

class ExerciseRef {
  const ExerciseRef(this.exerciseId, this.label, this.match);

  final String? exerciseId;
  final String label;
  final ExerciseMatch match;

  Map<String, Object?> toJson() => {
    'exercise_id': exerciseId,
    'label': label,
    'match': match.name,
  };
}

class Slot<T> {
  const Slot(this.value, this.origin, this.span, this.confidence);

  final T value;
  final Origin origin;
  final SourceSpan? span;
  final Confidence confidence;

  Slot<T> cappedAt(Confidence limit) =>
      Slot(value, origin, span, confidence.cappedAt(limit));

  Map<String, Object?> toJson([Object? Function(T)? encode]) => {
    'value': encode == null ? value : encode(value),
    'origin': origin.code,
    'span': _spanJson(span),
    'confidence': confidence.name,
  };
}

sealed class Load {
  const Load();
  int get grams;
  Unit? get unitEntered;
  Map<String, Object?> toJson();

  /// Value for display in the entered unit, leaving the stored grams intact.
  double? get displayAmount {
    final unit = unitEntered;
    if (unit == null) return null;
    final increments = unit == Unit.kg ? 4 : 2;
    return (grams / unit.gramsPerUnit * increments).round() / increments;
  }
}

final class ExternalLoad extends Load {
  const ExternalLoad(this.grams, this.unitEntered);

  @override
  final int grams;
  @override
  final Unit unitEntered;

  @override
  Map<String, Object?> toJson() => {
    'kind': 'external',
    'grams': grams,
    'unit_entered': unitEntered.name,
  };
}

final class BodyweightLoad extends Load {
  const BodyweightLoad(this.addedGrams, this.unitEntered);

  final int addedGrams;
  @override
  int get grams => addedGrams;
  @override
  final Unit? unitEntered;

  @override
  Map<String, Object?> toJson() => {
    'kind': 'bodyweight',
    'added_grams': addedGrams,
    'unit_entered': unitEntered?.name,
  };
}

sealed class Effort {
  const Effort();
  Map<String, Object?> toJson();
}

final class Rpe extends Effort {
  const Rpe(this.tenths);
  final int tenths;

  @override
  Map<String, Object?> toJson() => {'kind': 'rpe', 'tenths': tenths};
}

final class Rir extends Effort {
  const Rir(this.reps);
  final int reps;

  @override
  Map<String, Object?> toJson() => {'kind': 'rir', 'reps': reps};
}

final class Failure extends Effort {
  const Failure();

  @override
  Map<String, Object?> toJson() => {'kind': 'failure'};
}

class Group {
  const Group({
    required this.sets,
    required this.reps,
    required this.load,
    required this.effort,
    required this.eachSide,
    required this.unusualLoad,
  });

  final Slot<int> sets;
  final Slot<int> reps;
  final Slot<Load>? load;
  final Slot<Effort>? effort;
  final Slot<bool> eachSide;

  /// The confirm card flags this load using the member's exercise history.
  final bool unusualLoad;

  Map<String, Object?> toJson() => {
    'sets': sets.toJson(),
    'reps': reps.toJson(),
    'load': load?.toJson((value) => value.toJson()),
    'effort': effort?.toJson((value) => value.toJson()),
    'each_side': eachSide.toJson(),
  };
}

class Refusal {
  const Refusal(this.code, [this.span]);

  final RefusalCode code;
  final SourceSpan? span;

  Map<String, Object?> toJson() => {'code': code.code, 'span': _spanJson(span)};
}

class Ambiguity {
  Ambiguity(this.slot, Iterable<Object> readings, this.chosen, this.rule)
    : readings = List.unmodifiable(readings);

  final String slot;
  final List<Object> readings;
  final int chosen;
  final String rule;

  Map<String, Object?> toJson() => {
    'slot': slot,
    'readings': readings,
    'chosen': chosen,
    'rule': rule,
  };
}

class Correction {
  const Correction(this.slot, this.from, this.to);

  final String slot;
  final Object from;
  final Object to;

  Map<String, Object?> toJson() => {'slot': slot, 'from': from, 'to': to};
}

sealed class ParseResult {
  ParseResult(
    this.input,
    this.normalised,
    Iterable<TokenSpan> spans,
    Iterable<Ambiguity> ambiguities,
    Iterable<Correction> corrections,
  ) : spans = List.unmodifiable(spans),
      ambiguities = List.unmodifiable(ambiguities),
      corrections = List.unmodifiable(corrections);

  final ParseInput input;
  final String normalised;
  final List<TokenSpan> spans;
  final List<Ambiguity> ambiguities;
  final List<Correction> corrections;
  ParseStatus get status;
  Slot<ExerciseRef>? get exercise;
  List<Group> get groups;
  Refusal? get refusal;
  String get version => parserVersion;

  Map<String, Object?> toJson() => {
    'parser_version': version,
    'input': input.toJson(),
    'normalised': normalised,
    'spans': [
      for (final span in spans)
        {'token': span.token, 'start': span.start, 'end': span.end},
    ],
    'status': status.name,
    'exercise': exercise?.toJson((value) => value.toJson()),
    'groups': [for (final group in groups) group.toJson()],
    'refusal': refusal?.toJson(),
    'ambiguities': [for (final ambiguity in ambiguities) ambiguity.toJson()],
    'corrections': [for (final correction in corrections) correction.toJson()],
  };

  String toCanonicalJson() => jsonEncode(toJson());
}

final class Parsed extends ParseResult {
  Parsed(
    super.input,
    super.normalised,
    super.spans,
    super.ambiguities,
    super.corrections,
    this.exercise,
    Iterable<Group> groups,
  ) : groups = List.unmodifiable(groups);

  @override
  final Slot<ExerciseRef> exercise;
  @override
  final List<Group> groups;
  @override
  ParseStatus get status => ParseStatus.parsed;
  @override
  Refusal? get refusal => null;

  Iterable<SetCandidate> expand() sync* {
    for (final group in groups) {
      for (var index = 1; index <= group.sets.value; index++) {
        yield SetCandidate(exercise, group, index, input.source);
      }
    }
  }
}

final class Refused extends ParseResult {
  Refused(
    super.input,
    super.normalised,
    super.spans,
    super.ambiguities,
    super.corrections,
    this.refusal,
  );

  @override
  final Refusal refusal;
  @override
  ParseStatus get status => ParseStatus.refused;
  @override
  Slot<ExerciseRef>? get exercise => null;
  @override
  List<Group> get groups => const [];
}

class SetCandidate {
  const SetCandidate(this._exercise, this._group, this.setIndex, this.source);

  final Slot<ExerciseRef> _exercise;
  final Group _group;
  final int setIndex;
  final InputSource source;
  ExerciseRef get exercise => _exercise.value;
  int get reps => _group.reps.value;
  Load? get load => _group.load?.value;
  Effort? get effort => _group.effort?.value;
  bool get eachSide => _group.eachSide.value;
  String get version => parserVersion;
  String? get promptVersion => null;
  String? get modelId => null;

  /// An absent optional field does not lower the candidate's overall level.
  Map<String, Confidence> get confidence => {
    'exercise': _exercise.confidence,
    'sets': _group.sets.confidence,
    'reps': _group.reps.confidence,
    'load': _group.load?.confidence ?? Confidence.high,
    'effort': _group.effort?.confidence ?? Confidence.high,
    'each_side': _group.eachSide.confidence,
  };

  Confidence get overallConfidence =>
      confidence.values.reduce((lowest, next) => lowest.cappedAt(next));

  Map<String, Object?> toJson() => {
    'exercise': exercise.toJson(),
    'set_index': setIndex,
    'reps': reps,
    'load': load?.toJson(),
    'effort': effort?.toJson(),
    'each_side': eachSide,
    'confidence': confidence.map((key, value) => MapEntry(key, value.name)),
    'source': source.name,
    'parser_version': version,
    'prompt_version': promptVersion,
    'model_id': modelId,
  };
}
