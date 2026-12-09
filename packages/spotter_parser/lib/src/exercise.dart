import 'model.dart';
import 'normaliser.dart';

class ExerciseCandidate {
  const ExerciseCandidate(this.exercise, this.score, this.match);

  final CatalogExercise exercise;
  final double score;
  final ExerciseMatch match;
}

class _Alias {
  _Alias(this.exercise, this.words) : key = _tokenSet(words);
  final CatalogExercise exercise;
  final List<String> words;
  final String key;
}

String _tokenSet(Iterable<String> words) =>
    (words.toSet().toList()..sort()).join(' ');

final _indexes = Expando<_ExerciseIndex>();

class _ExerciseIndex {
  _ExerciseIndex(ParseContext context) {
    for (final exercise in context.catalog) {
      byId[exercise.id] = exercise;
      final seen = <String>{};
      for (final alias in [exercise.label, ...exercise.aliases]) {
        final words = aliasWords(alias);
        if (words.isEmpty) continue;
        final phrase = words.join(' ');
        if (!seen.add(phrase)) continue;
        final entry = _Alias(exercise, words);
        (exact[phrase] ??= []).add(entry);
        fuzzy.add(entry);
        if (words.length > maxWords) maxWords = words.length;
      }
    }
    for (final event in context.history) {
      if (context.now != null && event.at.isAfter(context.now!)) continue;
      final last = usedAt[event.exerciseId];
      if (last == null || event.at.isAfter(last)) {
        usedAt[event.exerciseId] = event.at;
      }
      if (event.loadGrams == null) continue;
      final lastLoad = loads[event.exerciseId];
      if (lastLoad == null || event.at.isAfter(lastLoad.at)) {
        loads[event.exerciseId] = event;
      }
    }
  }

  final byId = <String, CatalogExercise>{};
  final exact = <String, List<_Alias>>{};
  final fuzzy = <_Alias>[];
  final usedAt = <String, DateTime>{};
  final loads = <String, ExerciseHistory>{};
  int maxWords = 0;
}

class ExerciseResolver {
  ExerciseResolver(this.context)
    : _index = _indexes[context] ??= _ExerciseIndex(context);

  final ParseContext context;
  final _ExerciseIndex _index;
  int get maxAliasWords => _index.maxWords;

  List<ExerciseCandidate> exact(List<String> words) => [
    for (final alias in _index.exact[words.join(' ')] ?? const <_Alias>[])
      ExerciseCandidate(alias.exercise, 1, ExerciseMatch.alias),
  ];

  List<ExerciseCandidate> fuzzy(List<String> words) {
    final key = _tokenSet(words);
    final byExercise = <String, ExerciseCandidate>{};
    for (final alias in _index.fuzzy) {
      final score = jaroWinkler(key, alias.key);
      if (score < 0.92) continue;
      final id = alias.exercise.id;
      if (score > (byExercise[id]?.score ?? 0)) {
        byExercise[id] = ExerciseCandidate(
          alias.exercise,
          score,
          ExerciseMatch.fuzzy,
        );
      }
    }
    return byExercise.values.toList();
  }

  Slot<ExerciseRef> resolve({
    List<ExerciseCandidate> candidates = const [],
    SourceSpan? span,
    String? spoken,
    bool confused = false,
  }) {
    if (candidates.isNotEmpty) {
      final ranked = candidates.toList()..sort(_compare);
      final best = ranked.first;
      return Slot(
        ExerciseRef(best.exercise.id, best.exercise.label, best.match),
        confused ? Origin.confusionMap : Origin.explicit,
        span,
        best.match == ExerciseMatch.alias && !confused
            ? Confidence.high
            : Confidence.medium,
      );
    }
    final now = context.now;
    if (spoken == null && now != null) {
      final recent = [
        for (final id in _index.usedAt.keys)
          if (_index.byId.containsKey(id) &&
              now.difference(_index.usedAt[id]!) <= const Duration(minutes: 30))
            ExerciseCandidate(_index.byId[id]!, 0, ExerciseMatch.recent),
      ]..sort(_compare);
      if (recent.isNotEmpty) {
        final exercise = recent.first.exercise;
        return Slot(
          ExerciseRef(exercise.id, exercise.label, ExerciseMatch.recent),
          Origin.grammarDefault,
          null,
          Confidence.medium,
        );
      }
    }
    return Slot(
      ExerciseRef(null, spoken ?? '', ExerciseMatch.none),
      spoken == null ? Origin.grammarDefault : Origin.explicit,
      span,
      Confidence.low,
    );
  }

  int? lastLoad(String? exerciseId) => _index.loads[exerciseId]?.loadGrams;

  int _compare(ExerciseCandidate a, ExerciseCandidate b) {
    final score = b.score.compareTo(a.score);
    if (score != 0) return score;
    final lastA = _index.usedAt[a.exercise.id];
    final lastB = _index.usedAt[b.exercise.id];
    if (lastA != null && lastB != null) {
      final recency = lastB.compareTo(lastA);
      if (recency != 0) return recency;
    } else if (lastA != lastB) {
      return lastA == null ? 1 : -1;
    }
    return a.exercise.id.compareTo(b.exercise.id);
  }
}

double jaroWinkler(String a, String b) {
  if (a == b) return 1;
  if (a.isEmpty || b.isEmpty) return 0;
  final left = a.runes.toList();
  final right = b.runes.toList();
  final longest = left.length > right.length ? left.length : right.length;
  final radius = longest ~/ 2 - 1;
  final leftMatched = List.filled(left.length, false);
  final rightMatched = List.filled(right.length, false);
  var matches = 0;
  for (var i = 0; i < left.length; i++) {
    for (
      var j = i - radius < 0 ? 0 : i - radius;
      j <= i + radius && j < right.length;
      j++
    ) {
      if (rightMatched[j] || left[i] != right[j]) continue;
      leftMatched[i] = rightMatched[j] = true;
      matches++;
      break;
    }
  }
  if (matches == 0) return 0;
  var j = 0;
  var transpositions = 0;
  for (var i = 0; i < left.length; i++) {
    if (!leftMatched[i]) continue;
    while (!rightMatched[j]) {
      j++;
    }
    if (left[i] != right[j++]) transpositions++;
  }
  final jaro =
      (matches / left.length +
          matches / right.length +
          (matches - transpositions / 2) / matches) /
      3;
  var prefix = 0;
  while (prefix < 4 &&
      prefix < left.length &&
      prefix < right.length &&
      left[prefix] == right[prefix]) {
    prefix++;
  }
  return jaro > 0.7 ? jaro + prefix * 0.1 * (1 - jaro) : jaro;
}
