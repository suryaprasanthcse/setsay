import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';

/// Feature flags and client policy with the time each was fetched. Upserts by
/// (kind, key). The version gate itself is WP08's; this only stores values.
class FlagCacheRepository {
  FlagCacheRepository(this._db);

  final AppDatabase _db;

  Future<void> upsertFlag(
    String key, {
    required bool enabled,
    DateTime? updatedAt,
    required DateTime fetchedAt,
  }) => _db
      .into(_db.flagCache)
      .insertOnConflictUpdate(
        FlagCacheCompanion.insert(
          kind: FlagKind.flag,
          key: key,
          enabled: Value(enabled),
          updatedAt: Value(updatedAt),
          fetchedAt: fetchedAt,
        ),
      );

  Future<void> upsertPolicy(
    String platform, {
    required int minSupportedBuild,
    int? latestBuild,
    String? message,
    DateTime? updatedAt,
    required DateTime fetchedAt,
  }) => _db
      .into(_db.flagCache)
      .insertOnConflictUpdate(
        FlagCacheCompanion.insert(
          kind: FlagKind.policy,
          key: platform,
          minSupportedBuild: Value(minSupportedBuild),
          latestBuild: Value(latestBuild),
          message: Value(message),
          updatedAt: Value(updatedAt),
          fetchedAt: fetchedAt,
        ),
      );

  Future<FlagCacheRow?> flag(String key) => _byKey(FlagKind.flag, key);

  Future<FlagCacheRow?> policy(String platform) =>
      _byKey(FlagKind.policy, platform);

  Future<List<FlagCacheRow>> allFlags() {
    return (_db.select(_db.flagCache)
          ..where((f) => f.kind.equalsValue(FlagKind.flag))
          ..orderBy([(f) => OrderingTerm.asc(f.key)]))
        .get();
  }

  Future<FlagCacheRow?> _byKey(FlagKind kind, String key) =>
      (_db.select(_db.flagCache)
            ..where((f) => f.kind.equalsValue(kind) & f.key.equals(key)))
          .getSingleOrNull();
}
