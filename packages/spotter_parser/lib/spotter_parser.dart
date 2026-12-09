library;

import 'src/exercise.dart';
import 'src/grammar.dart';
import 'src/lexer.dart';
import 'src/lowering.dart';
import 'src/model.dart';
import 'src/normaliser.dart';
import 'src/typing.dart';

export 'src/model.dart';

/// Parses the primary transcript and uses comparable alternatives only to
/// reduce confidence. Alternatives never supply or replace a primary value.
ParseResult parse(ParseInput input, ParseContext context) {
  final resolver = ExerciseResolver(context);
  final primary = _parseTranscript(input, resolver);
  if (primary is! Parsed || input.alternatives.isEmpty) return primary;

  var exercise = primary.exercise;
  var groups = primary.groups;
  for (final text in input.alternatives.toSet()) {
    if (text == input.transcript) continue;
    final alternative = _parseTranscript(
      ParseInput(text, locale: input.locale),
      resolver,
    );
    if (alternative is! Parsed) continue;
    exercise = compareExercise(exercise, alternative.exercise);
    if (alternative.groups.length != groups.length) continue;
    groups = [
      for (var index = 0; index < groups.length; index++)
        compareGroup(groups[index], alternative.groups[index]),
    ];
  }
  return Parsed(
    input,
    primary.normalised,
    primary.spans,
    primary.ambiguities,
    primary.corrections,
    exercise,
    groups,
  );
}

ParseResult _parseTranscript(ParseInput input, ExerciseResolver resolver) {
  final normalised = normalise(input.transcript);
  final grammar = normalised.refusal == null
      ? parseGrammar(lex(normalised, resolver))
      : GrammarResult();
  return lower(input, normalised, grammar, resolver);
}
