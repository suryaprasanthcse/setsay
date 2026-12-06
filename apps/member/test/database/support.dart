import 'package:drift/native.dart';
import 'package:spotter_member/src/database/database.dart';

/// A fresh in-memory database at the current schema.
AppDatabase openTestDatabase() => AppDatabase(NativeDatabase.memory());

/// A clock the test moves by hand.
class FakeClock {
  FakeClock([DateTime? start])
    : _now = start ?? DateTime.utc(2026, 12, 7, 9, 0, 0);

  DateTime _now;

  DateTime call() => _now;

  void advance(Duration d) => _now = _now.add(d);
}

const memberId = '11111111-1111-4111-8111-111111111111';
const exerciseId = '22222222-2222-4222-8222-222222222222';

/// A well-formed first version of a new entity; override fields as needed.
SetVersionData setVersion({
  required String opId,
  String? entityId,
  int versionNo = 1,
  String? baseOpId,
  bool isTombstone = false,
  int reps = 5,
  int? loadG = 100000,
  DateTime? performedAt,
  int setIndex = 1,
}) => SetVersionData(
  opId: opId,
  entityId: entityId ?? 'e-$opId',
  versionNo: versionNo,
  baseOpId: baseOpId,
  memberId: memberId,
  exerciseId: exerciseId,
  performedAt: performedAt ?? DateTime.utc(2026, 12, 7, 8, 30),
  setIndex: setIndex,
  reps: reps,
  loadG: loadG,
  unitEntered: WeightUnit.kg,
  bodyweight: false,
  addedLoadG: null,
  rpeTenths: 80,
  rir: null,
  eachSide: false,
  source: SetSource.voice,
  parserVersion: '0.0.0-test',
  confidence: '{"load":"high","reps":"high"}',
  isTombstone: isTombstone,
);

/// Canonical-looking payload for tests; the repository only hashes it.
String payloadFor(String opId) => '{"op_id":"$opId"}';
