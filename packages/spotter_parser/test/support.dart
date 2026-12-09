import 'package:spotter_parser/spotter_parser.dart';
import 'package:test/test.dart';

final now = DateTime.utc(2026, 12, 9, 12);

final catalog = [
  CatalogExercise('bench_press', 'Bench press', aliases: ['bench']),
  CatalogExercise('deadlift', 'Deadlift'),
  CatalogExercise('romanian_deadlift', 'Romanian deadlift', aliases: ['rdl']),
  CatalogExercise('leg_press', 'Leg press'),
  CatalogExercise('hip_thrust', 'Hip thrust'),
  CatalogExercise('barbell_curl', 'Barbell curl'),
  CatalogExercise('dumbbell_shoulder_press', 'Dumbbell shoulder press'),
  CatalogExercise('incline_dumbbell_press', 'Incline dumbbell press'),
  CatalogExercise('squat', 'Squat'),
  CatalogExercise('front_squat', 'Front squat'),
  CatalogExercise('pull_up', 'Pull up', aliases: ['pullup']),
  CatalogExercise('lat_pulldown', 'Lat pulldown', aliases: ['lat pull down']),
];

ParseContext context({
  Unit unit = Unit.kg,
  Iterable<ExerciseHistory> history = const [],
}) => ParseContext(
  catalog: catalog,
  now: now,
  preferredUnit: unit,
  history: history,
);

Parsed parsed(
  String transcript, {
  ParseContext? withContext,
  List<String> alternatives = const [],
}) {
  final result = parse(
    ParseInput(transcript, alternatives: alternatives),
    withContext ?? context(),
  );
  expect(result, isA<Parsed>(), reason: result.toCanonicalJson());
  return result as Parsed;
}

Refused refused(
  String transcript,
  RefusalCode code, {
  ParseContext? withContext,
}) {
  final result = parse(ParseInput(transcript), withContext ?? context());
  expect(result.refusal?.code, code, reason: result.toCanonicalJson());
  expect(result.groups, isEmpty);
  return result as Refused;
}
