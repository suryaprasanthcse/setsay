import 'package:drift/drift.dart';

import '../app_database.dart';

/// One exercise as the parser needs it.
class ExerciseRecord {
  const ExerciseRecord({
    required this.exerciseId,
    required this.canonicalName,
    this.aliases = const [],
    this.equipment,
    this.ownerId,
  });

  final String exerciseId;
  final String canonicalName;
  final List<String> aliases;
  final String? equipment;

  /// Null for the catalog; the member's id for a custom exercise.
  final String? ownerId;
}

/// Catalog and custom exercises with aliases, for the parser. Upserts by
/// `exercise_id`, so applying the same rows twice changes nothing.
class ExerciseCacheRepository {
  ExerciseCacheRepository(this._db);

  final AppDatabase _db;

  Future<void> upsertAll(Iterable<ExerciseRecord> exercises) {
    return _db.batch((b) {
      b.insertAllOnConflictUpdate(_db.exerciseCache, [
        for (final e in exercises)
          ExerciseCacheCompanion.insert(
            exerciseId: e.exerciseId,
            canonicalName: e.canonicalName,
            aliases: e.aliases,
            equipment: Value(e.equipment),
            ownerId: Value(e.ownerId),
          ),
      ]);
    });
  }

  Future<ExerciseCacheRow?> byId(String exerciseId) => (_db.select(
    _db.exerciseCache,
  )..where((e) => e.exerciseId.equals(exerciseId))).getSingleOrNull();

  /// Every cached exercise, by canonical name then id.
  Future<List<ExerciseCacheRow>> all() {
    return (_db.select(_db.exerciseCache)..orderBy([
          (e) => OrderingTerm.asc(e.canonicalName),
          (e) => OrderingTerm.asc(e.exerciseId),
        ]))
        .get();
  }

  Future<int> remove(String exerciseId) => (_db.delete(
    _db.exerciseCache,
  )..where((e) => e.exerciseId.equals(exerciseId))).go();
}
