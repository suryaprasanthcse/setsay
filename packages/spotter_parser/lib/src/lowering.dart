import 'exercise.dart';
import 'grammar.dart';
import 'model.dart';
import 'normaliser.dart';
import 'typing.dart';
import 'unicode.dart';

ParseResult lower(
  ParseInput input,
  Normalisation normalised,
  GrammarResult grammar,
  ExerciseResolver resolver,
) {
  final ambiguities = grammar.groups
      .map((group) => group.ambiguity)
      .nonNulls
      .toList();
  Refused refuse(Refusal refusal) => Refused(
    input,
    normalised.text,
    normalised.spans,
    ambiguities,
    grammar.corrections,
    refusal,
  );

  final refusal = normalised.refusal ?? grammar.refusal;
  if (refusal != null) return refuse(refusal);

  final phrase = grammar.exercise;
  final span = phrase.isEmpty
      ? null
      : coverSpans(phrase.map((token) => token.span));
  final exercise = resolver.resolve(
    candidates: phrase.expand((token) => token.candidates).toList(),
    span: span,
    spoken: span == null
        ? null
        : input.transcript.substring(span.start, span.end),
    confused: phrase.any((token) => token.confused),
  );
  final lastLoad = resolver.lastLoad(exercise.value.exerciseId);
  final groups = <Group>[];
  for (final group in grammar.groups) {
    final typed = typeGroup(group, resolver.context.preferredUnit, lastLoad);
    if (typed.refusal case final refusal?) return refuse(refusal);
    groups.add(typed.group!);
  }
  return Parsed(
    input,
    normalised.text,
    normalised.spans,
    ambiguities,
    grammar.corrections,
    exercise,
    groups,
  );
}
