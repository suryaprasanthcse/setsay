import 'dart:convert';

import 'package:drift/drift.dart';

/// An enum stored as text. [wire] is the stable stored value; it never
/// changes once a schema version has shipped, even if the Dart name does.
abstract interface class WireEnum {
  String get wire;
}

/// Local status of a set version (MASTER_BLUEPRINT.md §7.3).
enum LocalStatus implements WireEnum {
  /// Inside the undo window; the outbox row is not yet eligible.
  saved('saved'),

  /// Undo window passed; waiting for the server.
  committed('committed'),

  /// The server holds this version (applied or duplicate).
  synced('synced'),

  /// The server refused it for good; see the reject reason.
  rejected('rejected');

  const LocalStatus(this.wire);
  @override
  final String wire;
}

/// Server reject reasons (COMPILER_PIPELINE.md §13.3).
enum RejectReason implements WireEnum {
  notOwner('not-owner'),
  hashMismatch('hash-mismatch'),
  outOfRange('out-of-range'),
  badBase('bad-base'),
  deleted('deleted'),
  serverError('server-error');

  const RejectReason(this.wire);
  @override
  final String wire;
}

/// The unit the member used (COMPILER_PIPELINE.md §7, `unit_entered`).
enum WeightUnit implements WireEnum {
  kg('kg'),
  lb('lb');

  const WeightUnit(this.wire);
  @override
  final String wire;
}

/// How a set was captured (COMPILER_PIPELINE.md §7, `source`).
enum SetSource implements WireEnum {
  voice('voice'),
  manual('manual'),
  voiceAi('voice+ai');

  const SetSource(this.wire);
  @override
  final String wire;
}

/// Kind of an outbox operation (COMPILER_PIPELINE.md §13.2). v1 has one.
enum OutboxKind implements WireEnum {
  setVersion('set.version');

  const OutboxKind(this.wire);
  @override
  final String wire;
}

/// What a `flag_cache` row holds.
enum FlagKind implements WireEnum {
  /// A feature flag: [key] is the flag key.
  flag('flag'),

  /// Client policy: [key] is the platform.
  policy('policy');

  const FlagKind(this.wire);
  @override
  final String wire;
}

/// Shared by the enum converters below.
abstract class WireEnumConverter<T extends WireEnum>
    extends TypeConverter<T, String> {
  const WireEnumConverter();

  List<T> get values;

  @override
  T fromSql(String fromDb) => values.firstWhere(
    (v) => v.wire == fromDb,
    orElse: () => throw StateError('Unknown stored value "$fromDb"'),
  );

  @override
  String toSql(T value) => value.wire;
}

class LocalStatusConverter extends WireEnumConverter<LocalStatus> {
  const LocalStatusConverter();
  @override
  List<LocalStatus> get values => LocalStatus.values;
}

class RejectReasonConverter extends WireEnumConverter<RejectReason> {
  const RejectReasonConverter();
  @override
  List<RejectReason> get values => RejectReason.values;
}

class WeightUnitConverter extends WireEnumConverter<WeightUnit> {
  const WeightUnitConverter();
  @override
  List<WeightUnit> get values => WeightUnit.values;
}

class SetSourceConverter extends WireEnumConverter<SetSource> {
  const SetSourceConverter();
  @override
  List<SetSource> get values => SetSource.values;
}

class OutboxKindConverter extends WireEnumConverter<OutboxKind> {
  const OutboxKindConverter();
  @override
  List<OutboxKind> get values => OutboxKind.values;
}

class FlagKindConverter extends WireEnumConverter<FlagKind> {
  const FlagKindConverter();
  @override
  List<FlagKind> get values => FlagKind.values;
}

/// A timestamp stored as integer milliseconds since the Unix epoch (UTC).
/// Integer storage only (MASTER_BLUEPRINT.md §7.1, principle 3).
class EpochMsConverter extends TypeConverter<DateTime, int> {
  const EpochMsConverter();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.toUtc().millisecondsSinceEpoch;
}

/// A list of strings stored as a JSON array.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}
