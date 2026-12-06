// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalSetVersionsTable extends LocalSetVersions
    with TableInfo<$LocalSetVersionsTable, LocalSetVersionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSetVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionNoMeta = const VerificationMeta(
    'versionNo',
  );
  @override
  late final GeneratedColumn<int> versionNo = GeneratedColumn<int>(
    'version_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseOpIdMeta = const VerificationMeta(
    'baseOpId',
  );
  @override
  late final GeneratedColumn<String> baseOpId = GeneratedColumn<String>(
    'base_op_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> performedAt =
      GeneratedColumn<int>(
        'performed_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($LocalSetVersionsTable.$converterperformedAt);
  static const VerificationMeta _setIndexMeta = const VerificationMeta(
    'setIndex',
  );
  @override
  late final GeneratedColumn<int> setIndex = GeneratedColumn<int>(
    'set_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loadGMeta = const VerificationMeta('loadG');
  @override
  late final GeneratedColumn<int> loadG = GeneratedColumn<int>(
    'load_g',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<WeightUnit?, String> unitEntered =
      GeneratedColumn<String>(
        'unit_entered',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<WeightUnit?>(
        $LocalSetVersionsTable.$converterunitEnteredn,
      );
  static const VerificationMeta _bodyweightMeta = const VerificationMeta(
    'bodyweight',
  );
  @override
  late final GeneratedColumn<bool> bodyweight = GeneratedColumn<bool>(
    'bodyweight',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bodyweight" IN (0, 1))',
    ),
  );
  static const VerificationMeta _addedLoadGMeta = const VerificationMeta(
    'addedLoadG',
  );
  @override
  late final GeneratedColumn<int> addedLoadG = GeneratedColumn<int>(
    'added_load_g',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rpeTenthsMeta = const VerificationMeta(
    'rpeTenths',
  );
  @override
  late final GeneratedColumn<int> rpeTenths = GeneratedColumn<int>(
    'rpe_tenths',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rirMeta = const VerificationMeta('rir');
  @override
  late final GeneratedColumn<int> rir = GeneratedColumn<int>(
    'rir',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eachSideMeta = const VerificationMeta(
    'eachSide',
  );
  @override
  late final GeneratedColumn<bool> eachSide = GeneratedColumn<bool>(
    'each_side',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("each_side" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<SetSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SetSource>($LocalSetVersionsTable.$convertersource);
  static const VerificationMeta _parserVersionMeta = const VerificationMeta(
    'parserVersion',
  );
  @override
  late final GeneratedColumn<String> parserVersion = GeneratedColumn<String>(
    'parser_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<String> confidence = GeneratedColumn<String>(
    'confidence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isTombstoneMeta = const VerificationMeta(
    'isTombstone',
  );
  @override
  late final GeneratedColumn<bool> isTombstone = GeneratedColumn<bool>(
    'is_tombstone',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_tombstone" IN (0, 1))',
    ),
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> receivedAt =
      GeneratedColumn<int>(
        'received_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($LocalSetVersionsTable.$converterreceivedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<LocalStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalStatus>($LocalSetVersionsTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<RejectReason?, String>
  rejectReason =
      GeneratedColumn<String>(
        'reject_reason',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<RejectReason?>(
        $LocalSetVersionsTable.$converterrejectReasonn,
      );
  @override
  List<GeneratedColumn> get $columns => [
    opId,
    entityId,
    versionNo,
    baseOpId,
    memberId,
    exerciseId,
    performedAt,
    setIndex,
    reps,
    loadG,
    unitEntered,
    bodyweight,
    addedLoadG,
    rpeTenths,
    rir,
    eachSide,
    source,
    parserVersion,
    confidence,
    isTombstone,
    serverSeq,
    receivedAt,
    status,
    rejectReason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_set_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSetVersionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('version_no')) {
      context.handle(
        _versionNoMeta,
        versionNo.isAcceptableOrUnknown(data['version_no']!, _versionNoMeta),
      );
    } else if (isInserting) {
      context.missing(_versionNoMeta);
    }
    if (data.containsKey('base_op_id')) {
      context.handle(
        _baseOpIdMeta,
        baseOpId.isAcceptableOrUnknown(data['base_op_id']!, _baseOpIdMeta),
      );
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('set_index')) {
      context.handle(
        _setIndexMeta,
        setIndex.isAcceptableOrUnknown(data['set_index']!, _setIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_setIndexMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('load_g')) {
      context.handle(
        _loadGMeta,
        loadG.isAcceptableOrUnknown(data['load_g']!, _loadGMeta),
      );
    }
    if (data.containsKey('bodyweight')) {
      context.handle(
        _bodyweightMeta,
        bodyweight.isAcceptableOrUnknown(data['bodyweight']!, _bodyweightMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyweightMeta);
    }
    if (data.containsKey('added_load_g')) {
      context.handle(
        _addedLoadGMeta,
        addedLoadG.isAcceptableOrUnknown(
          data['added_load_g']!,
          _addedLoadGMeta,
        ),
      );
    }
    if (data.containsKey('rpe_tenths')) {
      context.handle(
        _rpeTenthsMeta,
        rpeTenths.isAcceptableOrUnknown(data['rpe_tenths']!, _rpeTenthsMeta),
      );
    }
    if (data.containsKey('rir')) {
      context.handle(
        _rirMeta,
        rir.isAcceptableOrUnknown(data['rir']!, _rirMeta),
      );
    }
    if (data.containsKey('each_side')) {
      context.handle(
        _eachSideMeta,
        eachSide.isAcceptableOrUnknown(data['each_side']!, _eachSideMeta),
      );
    } else if (isInserting) {
      context.missing(_eachSideMeta);
    }
    if (data.containsKey('parser_version')) {
      context.handle(
        _parserVersionMeta,
        parserVersion.isAcceptableOrUnknown(
          data['parser_version']!,
          _parserVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parserVersionMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('is_tombstone')) {
      context.handle(
        _isTombstoneMeta,
        isTombstone.isAcceptableOrUnknown(
          data['is_tombstone']!,
          _isTombstoneMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isTombstoneMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {opId};
  @override
  LocalSetVersionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSetVersionRow(
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      versionNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_no'],
      )!,
      baseOpId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_op_id'],
      ),
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      performedAt: $LocalSetVersionsTable.$converterperformedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}performed_at'],
        )!,
      ),
      setIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_index'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      loadG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}load_g'],
      ),
      unitEntered: $LocalSetVersionsTable.$converterunitEnteredn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unit_entered'],
        ),
      ),
      bodyweight: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bodyweight'],
      )!,
      addedLoadG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_load_g'],
      ),
      rpeTenths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rpe_tenths'],
      ),
      rir: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rir'],
      ),
      eachSide: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}each_side'],
      )!,
      source: $LocalSetVersionsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      parserVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parser_version'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confidence'],
      ),
      isTombstone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_tombstone'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      receivedAt: $LocalSetVersionsTable.$converterreceivedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}received_at'],
        ),
      ),
      status: $LocalSetVersionsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      rejectReason: $LocalSetVersionsTable.$converterrejectReasonn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reject_reason'],
        ),
      ),
    );
  }

  @override
  $LocalSetVersionsTable createAlias(String alias) {
    return $LocalSetVersionsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterperformedAt =
      const EpochMsConverter();
  static TypeConverter<WeightUnit, String> $converterunitEntered =
      const WeightUnitConverter();
  static TypeConverter<WeightUnit?, String?> $converterunitEnteredn =
      NullAwareTypeConverter.wrap($converterunitEntered);
  static TypeConverter<SetSource, String> $convertersource =
      const SetSourceConverter();
  static TypeConverter<DateTime, int> $converterreceivedAt =
      const EpochMsConverter();
  static TypeConverter<DateTime?, int?> $converterreceivedAtn =
      NullAwareTypeConverter.wrap($converterreceivedAt);
  static TypeConverter<LocalStatus, String> $converterstatus =
      const LocalStatusConverter();
  static TypeConverter<RejectReason, String> $converterrejectReason =
      const RejectReasonConverter();
  static TypeConverter<RejectReason?, String?> $converterrejectReasonn =
      NullAwareTypeConverter.wrap($converterrejectReason);
}

class LocalSetVersionRow extends DataClass
    implements Insertable<LocalSetVersionRow> {
  final String opId;
  final String entityId;
  final int versionNo;
  final String? baseOpId;
  final String memberId;
  final String exerciseId;
  final DateTime performedAt;
  final int setIndex;
  final int reps;
  final int? loadG;
  final WeightUnit? unitEntered;
  final bool bodyweight;
  final int? addedLoadG;
  final int? rpeTenths;
  final int? rir;
  final bool eachSide;
  final SetSource source;
  final String parserVersion;

  /// Per-field confidence as canonical JSON, or null for manual entry.
  final String? confidence;
  final bool isTombstone;
  final int? serverSeq;
  final DateTime? receivedAt;
  final LocalStatus status;
  final RejectReason? rejectReason;
  const LocalSetVersionRow({
    required this.opId,
    required this.entityId,
    required this.versionNo,
    this.baseOpId,
    required this.memberId,
    required this.exerciseId,
    required this.performedAt,
    required this.setIndex,
    required this.reps,
    this.loadG,
    this.unitEntered,
    required this.bodyweight,
    this.addedLoadG,
    this.rpeTenths,
    this.rir,
    required this.eachSide,
    required this.source,
    required this.parserVersion,
    this.confidence,
    required this.isTombstone,
    this.serverSeq,
    this.receivedAt,
    required this.status,
    this.rejectReason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['op_id'] = Variable<String>(opId);
    map['entity_id'] = Variable<String>(entityId);
    map['version_no'] = Variable<int>(versionNo);
    if (!nullToAbsent || baseOpId != null) {
      map['base_op_id'] = Variable<String>(baseOpId);
    }
    map['member_id'] = Variable<String>(memberId);
    map['exercise_id'] = Variable<String>(exerciseId);
    {
      map['performed_at'] = Variable<int>(
        $LocalSetVersionsTable.$converterperformedAt.toSql(performedAt),
      );
    }
    map['set_index'] = Variable<int>(setIndex);
    map['reps'] = Variable<int>(reps);
    if (!nullToAbsent || loadG != null) {
      map['load_g'] = Variable<int>(loadG);
    }
    if (!nullToAbsent || unitEntered != null) {
      map['unit_entered'] = Variable<String>(
        $LocalSetVersionsTable.$converterunitEnteredn.toSql(unitEntered),
      );
    }
    map['bodyweight'] = Variable<bool>(bodyweight);
    if (!nullToAbsent || addedLoadG != null) {
      map['added_load_g'] = Variable<int>(addedLoadG);
    }
    if (!nullToAbsent || rpeTenths != null) {
      map['rpe_tenths'] = Variable<int>(rpeTenths);
    }
    if (!nullToAbsent || rir != null) {
      map['rir'] = Variable<int>(rir);
    }
    map['each_side'] = Variable<bool>(eachSide);
    {
      map['source'] = Variable<String>(
        $LocalSetVersionsTable.$convertersource.toSql(source),
      );
    }
    map['parser_version'] = Variable<String>(parserVersion);
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<String>(confidence);
    }
    map['is_tombstone'] = Variable<bool>(isTombstone);
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || receivedAt != null) {
      map['received_at'] = Variable<int>(
        $LocalSetVersionsTable.$converterreceivedAtn.toSql(receivedAt),
      );
    }
    {
      map['status'] = Variable<String>(
        $LocalSetVersionsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || rejectReason != null) {
      map['reject_reason'] = Variable<String>(
        $LocalSetVersionsTable.$converterrejectReasonn.toSql(rejectReason),
      );
    }
    return map;
  }

  LocalSetVersionsCompanion toCompanion(bool nullToAbsent) {
    return LocalSetVersionsCompanion(
      opId: Value(opId),
      entityId: Value(entityId),
      versionNo: Value(versionNo),
      baseOpId: baseOpId == null && nullToAbsent
          ? const Value.absent()
          : Value(baseOpId),
      memberId: Value(memberId),
      exerciseId: Value(exerciseId),
      performedAt: Value(performedAt),
      setIndex: Value(setIndex),
      reps: Value(reps),
      loadG: loadG == null && nullToAbsent
          ? const Value.absent()
          : Value(loadG),
      unitEntered: unitEntered == null && nullToAbsent
          ? const Value.absent()
          : Value(unitEntered),
      bodyweight: Value(bodyweight),
      addedLoadG: addedLoadG == null && nullToAbsent
          ? const Value.absent()
          : Value(addedLoadG),
      rpeTenths: rpeTenths == null && nullToAbsent
          ? const Value.absent()
          : Value(rpeTenths),
      rir: rir == null && nullToAbsent ? const Value.absent() : Value(rir),
      eachSide: Value(eachSide),
      source: Value(source),
      parserVersion: Value(parserVersion),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      isTombstone: Value(isTombstone),
      serverSeq: serverSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSeq),
      receivedAt: receivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(receivedAt),
      status: Value(status),
      rejectReason: rejectReason == null && nullToAbsent
          ? const Value.absent()
          : Value(rejectReason),
    );
  }

  factory LocalSetVersionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSetVersionRow(
      opId: serializer.fromJson<String>(json['opId']),
      entityId: serializer.fromJson<String>(json['entityId']),
      versionNo: serializer.fromJson<int>(json['versionNo']),
      baseOpId: serializer.fromJson<String?>(json['baseOpId']),
      memberId: serializer.fromJson<String>(json['memberId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      performedAt: serializer.fromJson<DateTime>(json['performedAt']),
      setIndex: serializer.fromJson<int>(json['setIndex']),
      reps: serializer.fromJson<int>(json['reps']),
      loadG: serializer.fromJson<int?>(json['loadG']),
      unitEntered: serializer.fromJson<WeightUnit?>(json['unitEntered']),
      bodyweight: serializer.fromJson<bool>(json['bodyweight']),
      addedLoadG: serializer.fromJson<int?>(json['addedLoadG']),
      rpeTenths: serializer.fromJson<int?>(json['rpeTenths']),
      rir: serializer.fromJson<int?>(json['rir']),
      eachSide: serializer.fromJson<bool>(json['eachSide']),
      source: serializer.fromJson<SetSource>(json['source']),
      parserVersion: serializer.fromJson<String>(json['parserVersion']),
      confidence: serializer.fromJson<String?>(json['confidence']),
      isTombstone: serializer.fromJson<bool>(json['isTombstone']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      receivedAt: serializer.fromJson<DateTime?>(json['receivedAt']),
      status: serializer.fromJson<LocalStatus>(json['status']),
      rejectReason: serializer.fromJson<RejectReason?>(json['rejectReason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'opId': serializer.toJson<String>(opId),
      'entityId': serializer.toJson<String>(entityId),
      'versionNo': serializer.toJson<int>(versionNo),
      'baseOpId': serializer.toJson<String?>(baseOpId),
      'memberId': serializer.toJson<String>(memberId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'performedAt': serializer.toJson<DateTime>(performedAt),
      'setIndex': serializer.toJson<int>(setIndex),
      'reps': serializer.toJson<int>(reps),
      'loadG': serializer.toJson<int?>(loadG),
      'unitEntered': serializer.toJson<WeightUnit?>(unitEntered),
      'bodyweight': serializer.toJson<bool>(bodyweight),
      'addedLoadG': serializer.toJson<int?>(addedLoadG),
      'rpeTenths': serializer.toJson<int?>(rpeTenths),
      'rir': serializer.toJson<int?>(rir),
      'eachSide': serializer.toJson<bool>(eachSide),
      'source': serializer.toJson<SetSource>(source),
      'parserVersion': serializer.toJson<String>(parserVersion),
      'confidence': serializer.toJson<String?>(confidence),
      'isTombstone': serializer.toJson<bool>(isTombstone),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'receivedAt': serializer.toJson<DateTime?>(receivedAt),
      'status': serializer.toJson<LocalStatus>(status),
      'rejectReason': serializer.toJson<RejectReason?>(rejectReason),
    };
  }

  LocalSetVersionRow copyWith({
    String? opId,
    String? entityId,
    int? versionNo,
    Value<String?> baseOpId = const Value.absent(),
    String? memberId,
    String? exerciseId,
    DateTime? performedAt,
    int? setIndex,
    int? reps,
    Value<int?> loadG = const Value.absent(),
    Value<WeightUnit?> unitEntered = const Value.absent(),
    bool? bodyweight,
    Value<int?> addedLoadG = const Value.absent(),
    Value<int?> rpeTenths = const Value.absent(),
    Value<int?> rir = const Value.absent(),
    bool? eachSide,
    SetSource? source,
    String? parserVersion,
    Value<String?> confidence = const Value.absent(),
    bool? isTombstone,
    Value<int?> serverSeq = const Value.absent(),
    Value<DateTime?> receivedAt = const Value.absent(),
    LocalStatus? status,
    Value<RejectReason?> rejectReason = const Value.absent(),
  }) => LocalSetVersionRow(
    opId: opId ?? this.opId,
    entityId: entityId ?? this.entityId,
    versionNo: versionNo ?? this.versionNo,
    baseOpId: baseOpId.present ? baseOpId.value : this.baseOpId,
    memberId: memberId ?? this.memberId,
    exerciseId: exerciseId ?? this.exerciseId,
    performedAt: performedAt ?? this.performedAt,
    setIndex: setIndex ?? this.setIndex,
    reps: reps ?? this.reps,
    loadG: loadG.present ? loadG.value : this.loadG,
    unitEntered: unitEntered.present ? unitEntered.value : this.unitEntered,
    bodyweight: bodyweight ?? this.bodyweight,
    addedLoadG: addedLoadG.present ? addedLoadG.value : this.addedLoadG,
    rpeTenths: rpeTenths.present ? rpeTenths.value : this.rpeTenths,
    rir: rir.present ? rir.value : this.rir,
    eachSide: eachSide ?? this.eachSide,
    source: source ?? this.source,
    parserVersion: parserVersion ?? this.parserVersion,
    confidence: confidence.present ? confidence.value : this.confidence,
    isTombstone: isTombstone ?? this.isTombstone,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    receivedAt: receivedAt.present ? receivedAt.value : this.receivedAt,
    status: status ?? this.status,
    rejectReason: rejectReason.present ? rejectReason.value : this.rejectReason,
  );
  LocalSetVersionRow copyWithCompanion(LocalSetVersionsCompanion data) {
    return LocalSetVersionRow(
      opId: data.opId.present ? data.opId.value : this.opId,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      versionNo: data.versionNo.present ? data.versionNo.value : this.versionNo,
      baseOpId: data.baseOpId.present ? data.baseOpId.value : this.baseOpId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      performedAt: data.performedAt.present
          ? data.performedAt.value
          : this.performedAt,
      setIndex: data.setIndex.present ? data.setIndex.value : this.setIndex,
      reps: data.reps.present ? data.reps.value : this.reps,
      loadG: data.loadG.present ? data.loadG.value : this.loadG,
      unitEntered: data.unitEntered.present
          ? data.unitEntered.value
          : this.unitEntered,
      bodyweight: data.bodyweight.present
          ? data.bodyweight.value
          : this.bodyweight,
      addedLoadG: data.addedLoadG.present
          ? data.addedLoadG.value
          : this.addedLoadG,
      rpeTenths: data.rpeTenths.present ? data.rpeTenths.value : this.rpeTenths,
      rir: data.rir.present ? data.rir.value : this.rir,
      eachSide: data.eachSide.present ? data.eachSide.value : this.eachSide,
      source: data.source.present ? data.source.value : this.source,
      parserVersion: data.parserVersion.present
          ? data.parserVersion.value
          : this.parserVersion,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      isTombstone: data.isTombstone.present
          ? data.isTombstone.value
          : this.isTombstone,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      status: data.status.present ? data.status.value : this.status,
      rejectReason: data.rejectReason.present
          ? data.rejectReason.value
          : this.rejectReason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSetVersionRow(')
          ..write('opId: $opId, ')
          ..write('entityId: $entityId, ')
          ..write('versionNo: $versionNo, ')
          ..write('baseOpId: $baseOpId, ')
          ..write('memberId: $memberId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('performedAt: $performedAt, ')
          ..write('setIndex: $setIndex, ')
          ..write('reps: $reps, ')
          ..write('loadG: $loadG, ')
          ..write('unitEntered: $unitEntered, ')
          ..write('bodyweight: $bodyweight, ')
          ..write('addedLoadG: $addedLoadG, ')
          ..write('rpeTenths: $rpeTenths, ')
          ..write('rir: $rir, ')
          ..write('eachSide: $eachSide, ')
          ..write('source: $source, ')
          ..write('parserVersion: $parserVersion, ')
          ..write('confidence: $confidence, ')
          ..write('isTombstone: $isTombstone, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('status: $status, ')
          ..write('rejectReason: $rejectReason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    opId,
    entityId,
    versionNo,
    baseOpId,
    memberId,
    exerciseId,
    performedAt,
    setIndex,
    reps,
    loadG,
    unitEntered,
    bodyweight,
    addedLoadG,
    rpeTenths,
    rir,
    eachSide,
    source,
    parserVersion,
    confidence,
    isTombstone,
    serverSeq,
    receivedAt,
    status,
    rejectReason,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSetVersionRow &&
          other.opId == this.opId &&
          other.entityId == this.entityId &&
          other.versionNo == this.versionNo &&
          other.baseOpId == this.baseOpId &&
          other.memberId == this.memberId &&
          other.exerciseId == this.exerciseId &&
          other.performedAt == this.performedAt &&
          other.setIndex == this.setIndex &&
          other.reps == this.reps &&
          other.loadG == this.loadG &&
          other.unitEntered == this.unitEntered &&
          other.bodyweight == this.bodyweight &&
          other.addedLoadG == this.addedLoadG &&
          other.rpeTenths == this.rpeTenths &&
          other.rir == this.rir &&
          other.eachSide == this.eachSide &&
          other.source == this.source &&
          other.parserVersion == this.parserVersion &&
          other.confidence == this.confidence &&
          other.isTombstone == this.isTombstone &&
          other.serverSeq == this.serverSeq &&
          other.receivedAt == this.receivedAt &&
          other.status == this.status &&
          other.rejectReason == this.rejectReason);
}

class LocalSetVersionsCompanion extends UpdateCompanion<LocalSetVersionRow> {
  final Value<String> opId;
  final Value<String> entityId;
  final Value<int> versionNo;
  final Value<String?> baseOpId;
  final Value<String> memberId;
  final Value<String> exerciseId;
  final Value<DateTime> performedAt;
  final Value<int> setIndex;
  final Value<int> reps;
  final Value<int?> loadG;
  final Value<WeightUnit?> unitEntered;
  final Value<bool> bodyweight;
  final Value<int?> addedLoadG;
  final Value<int?> rpeTenths;
  final Value<int?> rir;
  final Value<bool> eachSide;
  final Value<SetSource> source;
  final Value<String> parserVersion;
  final Value<String?> confidence;
  final Value<bool> isTombstone;
  final Value<int?> serverSeq;
  final Value<DateTime?> receivedAt;
  final Value<LocalStatus> status;
  final Value<RejectReason?> rejectReason;
  final Value<int> rowid;
  const LocalSetVersionsCompanion({
    this.opId = const Value.absent(),
    this.entityId = const Value.absent(),
    this.versionNo = const Value.absent(),
    this.baseOpId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.performedAt = const Value.absent(),
    this.setIndex = const Value.absent(),
    this.reps = const Value.absent(),
    this.loadG = const Value.absent(),
    this.unitEntered = const Value.absent(),
    this.bodyweight = const Value.absent(),
    this.addedLoadG = const Value.absent(),
    this.rpeTenths = const Value.absent(),
    this.rir = const Value.absent(),
    this.eachSide = const Value.absent(),
    this.source = const Value.absent(),
    this.parserVersion = const Value.absent(),
    this.confidence = const Value.absent(),
    this.isTombstone = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.rejectReason = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSetVersionsCompanion.insert({
    required String opId,
    required String entityId,
    required int versionNo,
    this.baseOpId = const Value.absent(),
    required String memberId,
    required String exerciseId,
    required DateTime performedAt,
    required int setIndex,
    required int reps,
    this.loadG = const Value.absent(),
    this.unitEntered = const Value.absent(),
    required bool bodyweight,
    this.addedLoadG = const Value.absent(),
    this.rpeTenths = const Value.absent(),
    this.rir = const Value.absent(),
    required bool eachSide,
    required SetSource source,
    required String parserVersion,
    this.confidence = const Value.absent(),
    required bool isTombstone,
    this.serverSeq = const Value.absent(),
    this.receivedAt = const Value.absent(),
    required LocalStatus status,
    this.rejectReason = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : opId = Value(opId),
       entityId = Value(entityId),
       versionNo = Value(versionNo),
       memberId = Value(memberId),
       exerciseId = Value(exerciseId),
       performedAt = Value(performedAt),
       setIndex = Value(setIndex),
       reps = Value(reps),
       bodyweight = Value(bodyweight),
       eachSide = Value(eachSide),
       source = Value(source),
       parserVersion = Value(parserVersion),
       isTombstone = Value(isTombstone),
       status = Value(status);
  static Insertable<LocalSetVersionRow> custom({
    Expression<String>? opId,
    Expression<String>? entityId,
    Expression<int>? versionNo,
    Expression<String>? baseOpId,
    Expression<String>? memberId,
    Expression<String>? exerciseId,
    Expression<int>? performedAt,
    Expression<int>? setIndex,
    Expression<int>? reps,
    Expression<int>? loadG,
    Expression<String>? unitEntered,
    Expression<bool>? bodyweight,
    Expression<int>? addedLoadG,
    Expression<int>? rpeTenths,
    Expression<int>? rir,
    Expression<bool>? eachSide,
    Expression<String>? source,
    Expression<String>? parserVersion,
    Expression<String>? confidence,
    Expression<bool>? isTombstone,
    Expression<int>? serverSeq,
    Expression<int>? receivedAt,
    Expression<String>? status,
    Expression<String>? rejectReason,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (opId != null) 'op_id': opId,
      if (entityId != null) 'entity_id': entityId,
      if (versionNo != null) 'version_no': versionNo,
      if (baseOpId != null) 'base_op_id': baseOpId,
      if (memberId != null) 'member_id': memberId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (performedAt != null) 'performed_at': performedAt,
      if (setIndex != null) 'set_index': setIndex,
      if (reps != null) 'reps': reps,
      if (loadG != null) 'load_g': loadG,
      if (unitEntered != null) 'unit_entered': unitEntered,
      if (bodyweight != null) 'bodyweight': bodyweight,
      if (addedLoadG != null) 'added_load_g': addedLoadG,
      if (rpeTenths != null) 'rpe_tenths': rpeTenths,
      if (rir != null) 'rir': rir,
      if (eachSide != null) 'each_side': eachSide,
      if (source != null) 'source': source,
      if (parserVersion != null) 'parser_version': parserVersion,
      if (confidence != null) 'confidence': confidence,
      if (isTombstone != null) 'is_tombstone': isTombstone,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (receivedAt != null) 'received_at': receivedAt,
      if (status != null) 'status': status,
      if (rejectReason != null) 'reject_reason': rejectReason,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSetVersionsCompanion copyWith({
    Value<String>? opId,
    Value<String>? entityId,
    Value<int>? versionNo,
    Value<String?>? baseOpId,
    Value<String>? memberId,
    Value<String>? exerciseId,
    Value<DateTime>? performedAt,
    Value<int>? setIndex,
    Value<int>? reps,
    Value<int?>? loadG,
    Value<WeightUnit?>? unitEntered,
    Value<bool>? bodyweight,
    Value<int?>? addedLoadG,
    Value<int?>? rpeTenths,
    Value<int?>? rir,
    Value<bool>? eachSide,
    Value<SetSource>? source,
    Value<String>? parserVersion,
    Value<String?>? confidence,
    Value<bool>? isTombstone,
    Value<int?>? serverSeq,
    Value<DateTime?>? receivedAt,
    Value<LocalStatus>? status,
    Value<RejectReason?>? rejectReason,
    Value<int>? rowid,
  }) {
    return LocalSetVersionsCompanion(
      opId: opId ?? this.opId,
      entityId: entityId ?? this.entityId,
      versionNo: versionNo ?? this.versionNo,
      baseOpId: baseOpId ?? this.baseOpId,
      memberId: memberId ?? this.memberId,
      exerciseId: exerciseId ?? this.exerciseId,
      performedAt: performedAt ?? this.performedAt,
      setIndex: setIndex ?? this.setIndex,
      reps: reps ?? this.reps,
      loadG: loadG ?? this.loadG,
      unitEntered: unitEntered ?? this.unitEntered,
      bodyweight: bodyweight ?? this.bodyweight,
      addedLoadG: addedLoadG ?? this.addedLoadG,
      rpeTenths: rpeTenths ?? this.rpeTenths,
      rir: rir ?? this.rir,
      eachSide: eachSide ?? this.eachSide,
      source: source ?? this.source,
      parserVersion: parserVersion ?? this.parserVersion,
      confidence: confidence ?? this.confidence,
      isTombstone: isTombstone ?? this.isTombstone,
      serverSeq: serverSeq ?? this.serverSeq,
      receivedAt: receivedAt ?? this.receivedAt,
      status: status ?? this.status,
      rejectReason: rejectReason ?? this.rejectReason,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (versionNo.present) {
      map['version_no'] = Variable<int>(versionNo.value);
    }
    if (baseOpId.present) {
      map['base_op_id'] = Variable<String>(baseOpId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (performedAt.present) {
      map['performed_at'] = Variable<int>(
        $LocalSetVersionsTable.$converterperformedAt.toSql(performedAt.value),
      );
    }
    if (setIndex.present) {
      map['set_index'] = Variable<int>(setIndex.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (loadG.present) {
      map['load_g'] = Variable<int>(loadG.value);
    }
    if (unitEntered.present) {
      map['unit_entered'] = Variable<String>(
        $LocalSetVersionsTable.$converterunitEnteredn.toSql(unitEntered.value),
      );
    }
    if (bodyweight.present) {
      map['bodyweight'] = Variable<bool>(bodyweight.value);
    }
    if (addedLoadG.present) {
      map['added_load_g'] = Variable<int>(addedLoadG.value);
    }
    if (rpeTenths.present) {
      map['rpe_tenths'] = Variable<int>(rpeTenths.value);
    }
    if (rir.present) {
      map['rir'] = Variable<int>(rir.value);
    }
    if (eachSide.present) {
      map['each_side'] = Variable<bool>(eachSide.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $LocalSetVersionsTable.$convertersource.toSql(source.value),
      );
    }
    if (parserVersion.present) {
      map['parser_version'] = Variable<String>(parserVersion.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<String>(confidence.value);
    }
    if (isTombstone.present) {
      map['is_tombstone'] = Variable<bool>(isTombstone.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<int>(
        $LocalSetVersionsTable.$converterreceivedAtn.toSql(receivedAt.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $LocalSetVersionsTable.$converterstatus.toSql(status.value),
      );
    }
    if (rejectReason.present) {
      map['reject_reason'] = Variable<String>(
        $LocalSetVersionsTable.$converterrejectReasonn.toSql(
          rejectReason.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSetVersionsCompanion(')
          ..write('opId: $opId, ')
          ..write('entityId: $entityId, ')
          ..write('versionNo: $versionNo, ')
          ..write('baseOpId: $baseOpId, ')
          ..write('memberId: $memberId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('performedAt: $performedAt, ')
          ..write('setIndex: $setIndex, ')
          ..write('reps: $reps, ')
          ..write('loadG: $loadG, ')
          ..write('unitEntered: $unitEntered, ')
          ..write('bodyweight: $bodyweight, ')
          ..write('addedLoadG: $addedLoadG, ')
          ..write('rpeTenths: $rpeTenths, ')
          ..write('rir: $rir, ')
          ..write('eachSide: $eachSide, ')
          ..write('source: $source, ')
          ..write('parserVersion: $parserVersion, ')
          ..write('confidence: $confidence, ')
          ..write('isTombstone: $isTombstone, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('status: $status, ')
          ..write('rejectReason: $rejectReason, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES local_set_versions (op_id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<OutboxKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OutboxKind>($OutboxTable.$converterkind);
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionNoMeta = const VerificationMeta(
    'versionNo',
  );
  @override
  late final GeneratedColumn<int> versionNo = GeneratedColumn<int>(
    'version_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseOpIdMeta = const VerificationMeta(
    'baseOpId',
  );
  @override
  late final GeneratedColumn<String> baseOpId = GeneratedColumn<String>(
    'base_op_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isTombstoneMeta = const VerificationMeta(
    'isTombstone',
  );
  @override
  late final GeneratedColumn<bool> isTombstone = GeneratedColumn<bool>(
    'is_tombstone',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_tombstone" IN (0, 1))',
    ),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadSha256Meta = const VerificationMeta(
    'payloadSha256',
  );
  @override
  late final GeneratedColumn<String> payloadSha256 = GeneratedColumn<String>(
    'payload_sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAtClient =
      GeneratedColumn<int>(
        'created_at_client',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($OutboxTable.$convertercreatedAtClient);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> eligibleAt =
      GeneratedColumn<int>(
        'eligible_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($OutboxTable.$convertereligibleAt);
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> lastAttemptAt =
      GeneratedColumn<int>(
        'last_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($OutboxTable.$converterlastAttemptAtn);
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    opId,
    kind,
    entityId,
    versionNo,
    baseOpId,
    isTombstone,
    payload,
    payloadSha256,
    createdAtClient,
    eligibleAt,
    attempts,
    lastAttemptAt,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('version_no')) {
      context.handle(
        _versionNoMeta,
        versionNo.isAcceptableOrUnknown(data['version_no']!, _versionNoMeta),
      );
    } else if (isInserting) {
      context.missing(_versionNoMeta);
    }
    if (data.containsKey('base_op_id')) {
      context.handle(
        _baseOpIdMeta,
        baseOpId.isAcceptableOrUnknown(data['base_op_id']!, _baseOpIdMeta),
      );
    }
    if (data.containsKey('is_tombstone')) {
      context.handle(
        _isTombstoneMeta,
        isTombstone.isAcceptableOrUnknown(
          data['is_tombstone']!,
          _isTombstoneMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isTombstoneMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('payload_sha256')) {
      context.handle(
        _payloadSha256Meta,
        payloadSha256.isAcceptableOrUnknown(
          data['payload_sha256']!,
          _payloadSha256Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadSha256Meta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {opId};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      kind: $OutboxTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      versionNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_no'],
      )!,
      baseOpId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_op_id'],
      ),
      isTombstone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_tombstone'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      payloadSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_sha256'],
      )!,
      createdAtClient: $OutboxTable.$convertercreatedAtClient.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at_client'],
        )!,
      ),
      eligibleAt: $OutboxTable.$convertereligibleAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}eligible_at'],
        )!,
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastAttemptAt: $OutboxTable.$converterlastAttemptAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_attempt_at'],
        ),
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }

  static TypeConverter<OutboxKind, String> $converterkind =
      const OutboxKindConverter();
  static TypeConverter<DateTime, int> $convertercreatedAtClient =
      const EpochMsConverter();
  static TypeConverter<DateTime, int> $convertereligibleAt =
      const EpochMsConverter();
  static TypeConverter<DateTime, int> $converterlastAttemptAt =
      const EpochMsConverter();
  static TypeConverter<DateTime?, int?> $converterlastAttemptAtn =
      NullAwareTypeConverter.wrap($converterlastAttemptAt);
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final String opId;
  final OutboxKind kind;
  final String entityId;
  final int versionNo;
  final String? baseOpId;
  final bool isTombstone;

  /// Canonical JSON: sorted keys, no insignificant whitespace.
  final String payload;

  /// Lower-case hex SHA-256 of the UTF-8 bytes of [payload].
  final String payloadSha256;
  final DateTime createdAtClient;
  final DateTime eligibleAt;
  final int attempts;
  final DateTime? lastAttemptAt;
  final String? lastError;
  const OutboxRow({
    required this.opId,
    required this.kind,
    required this.entityId,
    required this.versionNo,
    this.baseOpId,
    required this.isTombstone,
    required this.payload,
    required this.payloadSha256,
    required this.createdAtClient,
    required this.eligibleAt,
    required this.attempts,
    this.lastAttemptAt,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['op_id'] = Variable<String>(opId);
    {
      map['kind'] = Variable<String>($OutboxTable.$converterkind.toSql(kind));
    }
    map['entity_id'] = Variable<String>(entityId);
    map['version_no'] = Variable<int>(versionNo);
    if (!nullToAbsent || baseOpId != null) {
      map['base_op_id'] = Variable<String>(baseOpId);
    }
    map['is_tombstone'] = Variable<bool>(isTombstone);
    map['payload'] = Variable<String>(payload);
    map['payload_sha256'] = Variable<String>(payloadSha256);
    {
      map['created_at_client'] = Variable<int>(
        $OutboxTable.$convertercreatedAtClient.toSql(createdAtClient),
      );
    }
    {
      map['eligible_at'] = Variable<int>(
        $OutboxTable.$convertereligibleAt.toSql(eligibleAt),
      );
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<int>(
        $OutboxTable.$converterlastAttemptAtn.toSql(lastAttemptAt),
      );
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      opId: Value(opId),
      kind: Value(kind),
      entityId: Value(entityId),
      versionNo: Value(versionNo),
      baseOpId: baseOpId == null && nullToAbsent
          ? const Value.absent()
          : Value(baseOpId),
      isTombstone: Value(isTombstone),
      payload: Value(payload),
      payloadSha256: Value(payloadSha256),
      createdAtClient: Value(createdAtClient),
      eligibleAt: Value(eligibleAt),
      attempts: Value(attempts),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      opId: serializer.fromJson<String>(json['opId']),
      kind: serializer.fromJson<OutboxKind>(json['kind']),
      entityId: serializer.fromJson<String>(json['entityId']),
      versionNo: serializer.fromJson<int>(json['versionNo']),
      baseOpId: serializer.fromJson<String?>(json['baseOpId']),
      isTombstone: serializer.fromJson<bool>(json['isTombstone']),
      payload: serializer.fromJson<String>(json['payload']),
      payloadSha256: serializer.fromJson<String>(json['payloadSha256']),
      createdAtClient: serializer.fromJson<DateTime>(json['createdAtClient']),
      eligibleAt: serializer.fromJson<DateTime>(json['eligibleAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'opId': serializer.toJson<String>(opId),
      'kind': serializer.toJson<OutboxKind>(kind),
      'entityId': serializer.toJson<String>(entityId),
      'versionNo': serializer.toJson<int>(versionNo),
      'baseOpId': serializer.toJson<String?>(baseOpId),
      'isTombstone': serializer.toJson<bool>(isTombstone),
      'payload': serializer.toJson<String>(payload),
      'payloadSha256': serializer.toJson<String>(payloadSha256),
      'createdAtClient': serializer.toJson<DateTime>(createdAtClient),
      'eligibleAt': serializer.toJson<DateTime>(eligibleAt),
      'attempts': serializer.toJson<int>(attempts),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  OutboxRow copyWith({
    String? opId,
    OutboxKind? kind,
    String? entityId,
    int? versionNo,
    Value<String?> baseOpId = const Value.absent(),
    bool? isTombstone,
    String? payload,
    String? payloadSha256,
    DateTime? createdAtClient,
    DateTime? eligibleAt,
    int? attempts,
    Value<DateTime?> lastAttemptAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => OutboxRow(
    opId: opId ?? this.opId,
    kind: kind ?? this.kind,
    entityId: entityId ?? this.entityId,
    versionNo: versionNo ?? this.versionNo,
    baseOpId: baseOpId.present ? baseOpId.value : this.baseOpId,
    isTombstone: isTombstone ?? this.isTombstone,
    payload: payload ?? this.payload,
    payloadSha256: payloadSha256 ?? this.payloadSha256,
    createdAtClient: createdAtClient ?? this.createdAtClient,
    eligibleAt: eligibleAt ?? this.eligibleAt,
    attempts: attempts ?? this.attempts,
    lastAttemptAt: lastAttemptAt.present
        ? lastAttemptAt.value
        : this.lastAttemptAt,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  OutboxRow copyWithCompanion(OutboxCompanion data) {
    return OutboxRow(
      opId: data.opId.present ? data.opId.value : this.opId,
      kind: data.kind.present ? data.kind.value : this.kind,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      versionNo: data.versionNo.present ? data.versionNo.value : this.versionNo,
      baseOpId: data.baseOpId.present ? data.baseOpId.value : this.baseOpId,
      isTombstone: data.isTombstone.present
          ? data.isTombstone.value
          : this.isTombstone,
      payload: data.payload.present ? data.payload.value : this.payload,
      payloadSha256: data.payloadSha256.present
          ? data.payloadSha256.value
          : this.payloadSha256,
      createdAtClient: data.createdAtClient.present
          ? data.createdAtClient.value
          : this.createdAtClient,
      eligibleAt: data.eligibleAt.present
          ? data.eligibleAt.value
          : this.eligibleAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('opId: $opId, ')
          ..write('kind: $kind, ')
          ..write('entityId: $entityId, ')
          ..write('versionNo: $versionNo, ')
          ..write('baseOpId: $baseOpId, ')
          ..write('isTombstone: $isTombstone, ')
          ..write('payload: $payload, ')
          ..write('payloadSha256: $payloadSha256, ')
          ..write('createdAtClient: $createdAtClient, ')
          ..write('eligibleAt: $eligibleAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    opId,
    kind,
    entityId,
    versionNo,
    baseOpId,
    isTombstone,
    payload,
    payloadSha256,
    createdAtClient,
    eligibleAt,
    attempts,
    lastAttemptAt,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.opId == this.opId &&
          other.kind == this.kind &&
          other.entityId == this.entityId &&
          other.versionNo == this.versionNo &&
          other.baseOpId == this.baseOpId &&
          other.isTombstone == this.isTombstone &&
          other.payload == this.payload &&
          other.payloadSha256 == this.payloadSha256 &&
          other.createdAtClient == this.createdAtClient &&
          other.eligibleAt == this.eligibleAt &&
          other.attempts == this.attempts &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.lastError == this.lastError);
}

class OutboxCompanion extends UpdateCompanion<OutboxRow> {
  final Value<String> opId;
  final Value<OutboxKind> kind;
  final Value<String> entityId;
  final Value<int> versionNo;
  final Value<String?> baseOpId;
  final Value<bool> isTombstone;
  final Value<String> payload;
  final Value<String> payloadSha256;
  final Value<DateTime> createdAtClient;
  final Value<DateTime> eligibleAt;
  final Value<int> attempts;
  final Value<DateTime?> lastAttemptAt;
  final Value<String?> lastError;
  final Value<int> rowid;
  const OutboxCompanion({
    this.opId = const Value.absent(),
    this.kind = const Value.absent(),
    this.entityId = const Value.absent(),
    this.versionNo = const Value.absent(),
    this.baseOpId = const Value.absent(),
    this.isTombstone = const Value.absent(),
    this.payload = const Value.absent(),
    this.payloadSha256 = const Value.absent(),
    this.createdAtClient = const Value.absent(),
    this.eligibleAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxCompanion.insert({
    required String opId,
    required OutboxKind kind,
    required String entityId,
    required int versionNo,
    this.baseOpId = const Value.absent(),
    required bool isTombstone,
    required String payload,
    required String payloadSha256,
    required DateTime createdAtClient,
    required DateTime eligibleAt,
    this.attempts = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : opId = Value(opId),
       kind = Value(kind),
       entityId = Value(entityId),
       versionNo = Value(versionNo),
       isTombstone = Value(isTombstone),
       payload = Value(payload),
       payloadSha256 = Value(payloadSha256),
       createdAtClient = Value(createdAtClient),
       eligibleAt = Value(eligibleAt);
  static Insertable<OutboxRow> custom({
    Expression<String>? opId,
    Expression<String>? kind,
    Expression<String>? entityId,
    Expression<int>? versionNo,
    Expression<String>? baseOpId,
    Expression<bool>? isTombstone,
    Expression<String>? payload,
    Expression<String>? payloadSha256,
    Expression<int>? createdAtClient,
    Expression<int>? eligibleAt,
    Expression<int>? attempts,
    Expression<int>? lastAttemptAt,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (opId != null) 'op_id': opId,
      if (kind != null) 'kind': kind,
      if (entityId != null) 'entity_id': entityId,
      if (versionNo != null) 'version_no': versionNo,
      if (baseOpId != null) 'base_op_id': baseOpId,
      if (isTombstone != null) 'is_tombstone': isTombstone,
      if (payload != null) 'payload': payload,
      if (payloadSha256 != null) 'payload_sha256': payloadSha256,
      if (createdAtClient != null) 'created_at_client': createdAtClient,
      if (eligibleAt != null) 'eligible_at': eligibleAt,
      if (attempts != null) 'attempts': attempts,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxCompanion copyWith({
    Value<String>? opId,
    Value<OutboxKind>? kind,
    Value<String>? entityId,
    Value<int>? versionNo,
    Value<String?>? baseOpId,
    Value<bool>? isTombstone,
    Value<String>? payload,
    Value<String>? payloadSha256,
    Value<DateTime>? createdAtClient,
    Value<DateTime>? eligibleAt,
    Value<int>? attempts,
    Value<DateTime?>? lastAttemptAt,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return OutboxCompanion(
      opId: opId ?? this.opId,
      kind: kind ?? this.kind,
      entityId: entityId ?? this.entityId,
      versionNo: versionNo ?? this.versionNo,
      baseOpId: baseOpId ?? this.baseOpId,
      isTombstone: isTombstone ?? this.isTombstone,
      payload: payload ?? this.payload,
      payloadSha256: payloadSha256 ?? this.payloadSha256,
      createdAtClient: createdAtClient ?? this.createdAtClient,
      eligibleAt: eligibleAt ?? this.eligibleAt,
      attempts: attempts ?? this.attempts,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $OutboxTable.$converterkind.toSql(kind.value),
      );
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (versionNo.present) {
      map['version_no'] = Variable<int>(versionNo.value);
    }
    if (baseOpId.present) {
      map['base_op_id'] = Variable<String>(baseOpId.value);
    }
    if (isTombstone.present) {
      map['is_tombstone'] = Variable<bool>(isTombstone.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (payloadSha256.present) {
      map['payload_sha256'] = Variable<String>(payloadSha256.value);
    }
    if (createdAtClient.present) {
      map['created_at_client'] = Variable<int>(
        $OutboxTable.$convertercreatedAtClient.toSql(createdAtClient.value),
      );
    }
    if (eligibleAt.present) {
      map['eligible_at'] = Variable<int>(
        $OutboxTable.$convertereligibleAt.toSql(eligibleAt.value),
      );
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<int>(
        $OutboxTable.$converterlastAttemptAtn.toSql(lastAttemptAt.value),
      );
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('opId: $opId, ')
          ..write('kind: $kind, ')
          ..write('entityId: $entityId, ')
          ..write('versionNo: $versionNo, ')
          ..write('baseOpId: $baseOpId, ')
          ..write('isTombstone: $isTombstone, ')
          ..write('payload: $payload, ')
          ..write('payloadSha256: $payloadSha256, ')
          ..write('createdAtClient: $createdAtClient, ')
          ..write('eligibleAt: $eligibleAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _pullCursorMeta = const VerificationMeta(
    'pullCursor',
  );
  @override
  late final GeneratedColumn<int> pullCursor = GeneratedColumn<int>(
    'pull_cursor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> lastPushAt =
      GeneratedColumn<int>(
        'last_push_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($SyncStateTable.$converterlastPushAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> lastPullAt =
      GeneratedColumn<int>(
        'last_pull_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($SyncStateTable.$converterlastPullAtn);
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _upgradeRequiredMessageMeta =
      const VerificationMeta('upgradeRequiredMessage');
  @override
  late final GeneratedColumn<String> upgradeRequiredMessage =
      GeneratedColumn<String>(
        'upgrade_required_message',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pullCursor,
    lastPushAt,
    lastPullAt,
    schemaVersion,
    upgradeRequiredMessage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pull_cursor')) {
      context.handle(
        _pullCursorMeta,
        pullCursor.isAcceptableOrUnknown(data['pull_cursor']!, _pullCursorMeta),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schemaVersionMeta);
    }
    if (data.containsKey('upgrade_required_message')) {
      context.handle(
        _upgradeRequiredMessageMeta,
        upgradeRequiredMessage.isAcceptableOrUnknown(
          data['upgrade_required_message']!,
          _upgradeRequiredMessageMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      pullCursor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pull_cursor'],
      )!,
      lastPushAt: $SyncStateTable.$converterlastPushAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_push_at'],
        ),
      ),
      lastPullAt: $SyncStateTable.$converterlastPullAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_pull_at'],
        ),
      ),
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      upgradeRequiredMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upgrade_required_message'],
      ),
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterlastPushAt =
      const EpochMsConverter();
  static TypeConverter<DateTime?, int?> $converterlastPushAtn =
      NullAwareTypeConverter.wrap($converterlastPushAt);
  static TypeConverter<DateTime, int> $converterlastPullAt =
      const EpochMsConverter();
  static TypeConverter<DateTime?, int?> $converterlastPullAtn =
      NullAwareTypeConverter.wrap($converterlastPullAt);
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final int id;

  /// Highest `server_seq` pulled; 0 before the first pull.
  final int pullCursor;
  final DateTime? lastPushAt;
  final DateTime? lastPullAt;

  /// The local database schema version, as sent in `client_info`.
  final int schemaVersion;

  /// The last `upgrade_required` message; null when sync is not paused.
  final String? upgradeRequiredMessage;
  const SyncStateRow({
    required this.id,
    required this.pullCursor,
    this.lastPushAt,
    this.lastPullAt,
    required this.schemaVersion,
    this.upgradeRequiredMessage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pull_cursor'] = Variable<int>(pullCursor);
    if (!nullToAbsent || lastPushAt != null) {
      map['last_push_at'] = Variable<int>(
        $SyncStateTable.$converterlastPushAtn.toSql(lastPushAt),
      );
    }
    if (!nullToAbsent || lastPullAt != null) {
      map['last_pull_at'] = Variable<int>(
        $SyncStateTable.$converterlastPullAtn.toSql(lastPullAt),
      );
    }
    map['schema_version'] = Variable<int>(schemaVersion);
    if (!nullToAbsent || upgradeRequiredMessage != null) {
      map['upgrade_required_message'] = Variable<String>(
        upgradeRequiredMessage,
      );
    }
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(
      id: Value(id),
      pullCursor: Value(pullCursor),
      lastPushAt: lastPushAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPushAt),
      lastPullAt: lastPullAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPullAt),
      schemaVersion: Value(schemaVersion),
      upgradeRequiredMessage: upgradeRequiredMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(upgradeRequiredMessage),
    );
  }

  factory SyncStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      id: serializer.fromJson<int>(json['id']),
      pullCursor: serializer.fromJson<int>(json['pullCursor']),
      lastPushAt: serializer.fromJson<DateTime?>(json['lastPushAt']),
      lastPullAt: serializer.fromJson<DateTime?>(json['lastPullAt']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      upgradeRequiredMessage: serializer.fromJson<String?>(
        json['upgradeRequiredMessage'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'pullCursor': serializer.toJson<int>(pullCursor),
      'lastPushAt': serializer.toJson<DateTime?>(lastPushAt),
      'lastPullAt': serializer.toJson<DateTime?>(lastPullAt),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'upgradeRequiredMessage': serializer.toJson<String?>(
        upgradeRequiredMessage,
      ),
    };
  }

  SyncStateRow copyWith({
    int? id,
    int? pullCursor,
    Value<DateTime?> lastPushAt = const Value.absent(),
    Value<DateTime?> lastPullAt = const Value.absent(),
    int? schemaVersion,
    Value<String?> upgradeRequiredMessage = const Value.absent(),
  }) => SyncStateRow(
    id: id ?? this.id,
    pullCursor: pullCursor ?? this.pullCursor,
    lastPushAt: lastPushAt.present ? lastPushAt.value : this.lastPushAt,
    lastPullAt: lastPullAt.present ? lastPullAt.value : this.lastPullAt,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    upgradeRequiredMessage: upgradeRequiredMessage.present
        ? upgradeRequiredMessage.value
        : this.upgradeRequiredMessage,
  );
  SyncStateRow copyWithCompanion(SyncStateCompanion data) {
    return SyncStateRow(
      id: data.id.present ? data.id.value : this.id,
      pullCursor: data.pullCursor.present
          ? data.pullCursor.value
          : this.pullCursor,
      lastPushAt: data.lastPushAt.present
          ? data.lastPushAt.value
          : this.lastPushAt,
      lastPullAt: data.lastPullAt.present
          ? data.lastPullAt.value
          : this.lastPullAt,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      upgradeRequiredMessage: data.upgradeRequiredMessage.present
          ? data.upgradeRequiredMessage.value
          : this.upgradeRequiredMessage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('id: $id, ')
          ..write('pullCursor: $pullCursor, ')
          ..write('lastPushAt: $lastPushAt, ')
          ..write('lastPullAt: $lastPullAt, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('upgradeRequiredMessage: $upgradeRequiredMessage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    pullCursor,
    lastPushAt,
    lastPullAt,
    schemaVersion,
    upgradeRequiredMessage,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRow &&
          other.id == this.id &&
          other.pullCursor == this.pullCursor &&
          other.lastPushAt == this.lastPushAt &&
          other.lastPullAt == this.lastPullAt &&
          other.schemaVersion == this.schemaVersion &&
          other.upgradeRequiredMessage == this.upgradeRequiredMessage);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<int> id;
  final Value<int> pullCursor;
  final Value<DateTime?> lastPushAt;
  final Value<DateTime?> lastPullAt;
  final Value<int> schemaVersion;
  final Value<String?> upgradeRequiredMessage;
  const SyncStateCompanion({
    this.id = const Value.absent(),
    this.pullCursor = const Value.absent(),
    this.lastPushAt = const Value.absent(),
    this.lastPullAt = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.upgradeRequiredMessage = const Value.absent(),
  });
  SyncStateCompanion.insert({
    this.id = const Value.absent(),
    this.pullCursor = const Value.absent(),
    this.lastPushAt = const Value.absent(),
    this.lastPullAt = const Value.absent(),
    required int schemaVersion,
    this.upgradeRequiredMessage = const Value.absent(),
  }) : schemaVersion = Value(schemaVersion);
  static Insertable<SyncStateRow> custom({
    Expression<int>? id,
    Expression<int>? pullCursor,
    Expression<int>? lastPushAt,
    Expression<int>? lastPullAt,
    Expression<int>? schemaVersion,
    Expression<String>? upgradeRequiredMessage,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pullCursor != null) 'pull_cursor': pullCursor,
      if (lastPushAt != null) 'last_push_at': lastPushAt,
      if (lastPullAt != null) 'last_pull_at': lastPullAt,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (upgradeRequiredMessage != null)
        'upgrade_required_message': upgradeRequiredMessage,
    });
  }

  SyncStateCompanion copyWith({
    Value<int>? id,
    Value<int>? pullCursor,
    Value<DateTime?>? lastPushAt,
    Value<DateTime?>? lastPullAt,
    Value<int>? schemaVersion,
    Value<String?>? upgradeRequiredMessage,
  }) {
    return SyncStateCompanion(
      id: id ?? this.id,
      pullCursor: pullCursor ?? this.pullCursor,
      lastPushAt: lastPushAt ?? this.lastPushAt,
      lastPullAt: lastPullAt ?? this.lastPullAt,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      upgradeRequiredMessage:
          upgradeRequiredMessage ?? this.upgradeRequiredMessage,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (pullCursor.present) {
      map['pull_cursor'] = Variable<int>(pullCursor.value);
    }
    if (lastPushAt.present) {
      map['last_push_at'] = Variable<int>(
        $SyncStateTable.$converterlastPushAtn.toSql(lastPushAt.value),
      );
    }
    if (lastPullAt.present) {
      map['last_pull_at'] = Variable<int>(
        $SyncStateTable.$converterlastPullAtn.toSql(lastPullAt.value),
      );
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (upgradeRequiredMessage.present) {
      map['upgrade_required_message'] = Variable<String>(
        upgradeRequiredMessage.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('id: $id, ')
          ..write('pullCursor: $pullCursor, ')
          ..write('lastPushAt: $lastPushAt, ')
          ..write('lastPullAt: $lastPullAt, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('upgradeRequiredMessage: $upgradeRequiredMessage')
          ..write(')'))
        .toString();
  }
}

class $ExerciseCacheTable extends ExerciseCache
    with TableInfo<$ExerciseCacheTable, ExerciseCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _canonicalNameMeta = const VerificationMeta(
    'canonicalName',
  );
  @override
  late final GeneratedColumn<String> canonicalName = GeneratedColumn<String>(
    'canonical_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> aliases =
      GeneratedColumn<String>(
        'aliases',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($ExerciseCacheTable.$converteraliases);
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    exerciseId,
    canonicalName,
    aliases,
    equipment,
    ownerId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('canonical_name')) {
      context.handle(
        _canonicalNameMeta,
        canonicalName.isAcceptableOrUnknown(
          data['canonical_name']!,
          _canonicalNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_canonicalNameMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {exerciseId};
  @override
  ExerciseCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseCacheRow(
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      canonicalName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_name'],
      )!,
      aliases: $ExerciseCacheTable.$converteraliases.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}aliases'],
        )!,
      ),
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      ),
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
    );
  }

  @override
  $ExerciseCacheTable createAlias(String alias) {
    return $ExerciseCacheTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converteraliases =
      const StringListConverter();
}

class ExerciseCacheRow extends DataClass
    implements Insertable<ExerciseCacheRow> {
  final String exerciseId;
  final String canonicalName;

  /// JSON array of strings.
  final List<String> aliases;
  final String? equipment;

  /// Null for the catalog; the member's id for a custom exercise.
  final String? ownerId;
  const ExerciseCacheRow({
    required this.exerciseId,
    required this.canonicalName,
    required this.aliases,
    this.equipment,
    this.ownerId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exercise_id'] = Variable<String>(exerciseId);
    map['canonical_name'] = Variable<String>(canonicalName);
    {
      map['aliases'] = Variable<String>(
        $ExerciseCacheTable.$converteraliases.toSql(aliases),
      );
    }
    if (!nullToAbsent || equipment != null) {
      map['equipment'] = Variable<String>(equipment);
    }
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    return map;
  }

  ExerciseCacheCompanion toCompanion(bool nullToAbsent) {
    return ExerciseCacheCompanion(
      exerciseId: Value(exerciseId),
      canonicalName: Value(canonicalName),
      aliases: Value(aliases),
      equipment: equipment == null && nullToAbsent
          ? const Value.absent()
          : Value(equipment),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
    );
  }

  factory ExerciseCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseCacheRow(
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      canonicalName: serializer.fromJson<String>(json['canonicalName']),
      aliases: serializer.fromJson<List<String>>(json['aliases']),
      equipment: serializer.fromJson<String?>(json['equipment']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'exerciseId': serializer.toJson<String>(exerciseId),
      'canonicalName': serializer.toJson<String>(canonicalName),
      'aliases': serializer.toJson<List<String>>(aliases),
      'equipment': serializer.toJson<String?>(equipment),
      'ownerId': serializer.toJson<String?>(ownerId),
    };
  }

  ExerciseCacheRow copyWith({
    String? exerciseId,
    String? canonicalName,
    List<String>? aliases,
    Value<String?> equipment = const Value.absent(),
    Value<String?> ownerId = const Value.absent(),
  }) => ExerciseCacheRow(
    exerciseId: exerciseId ?? this.exerciseId,
    canonicalName: canonicalName ?? this.canonicalName,
    aliases: aliases ?? this.aliases,
    equipment: equipment.present ? equipment.value : this.equipment,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
  );
  ExerciseCacheRow copyWithCompanion(ExerciseCacheCompanion data) {
    return ExerciseCacheRow(
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      canonicalName: data.canonicalName.present
          ? data.canonicalName.value
          : this.canonicalName,
      aliases: data.aliases.present ? data.aliases.value : this.aliases,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseCacheRow(')
          ..write('exerciseId: $exerciseId, ')
          ..write('canonicalName: $canonicalName, ')
          ..write('aliases: $aliases, ')
          ..write('equipment: $equipment, ')
          ..write('ownerId: $ownerId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(exerciseId, canonicalName, aliases, equipment, ownerId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseCacheRow &&
          other.exerciseId == this.exerciseId &&
          other.canonicalName == this.canonicalName &&
          other.aliases == this.aliases &&
          other.equipment == this.equipment &&
          other.ownerId == this.ownerId);
}

class ExerciseCacheCompanion extends UpdateCompanion<ExerciseCacheRow> {
  final Value<String> exerciseId;
  final Value<String> canonicalName;
  final Value<List<String>> aliases;
  final Value<String?> equipment;
  final Value<String?> ownerId;
  final Value<int> rowid;
  const ExerciseCacheCompanion({
    this.exerciseId = const Value.absent(),
    this.canonicalName = const Value.absent(),
    this.aliases = const Value.absent(),
    this.equipment = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseCacheCompanion.insert({
    required String exerciseId,
    required String canonicalName,
    required List<String> aliases,
    this.equipment = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : exerciseId = Value(exerciseId),
       canonicalName = Value(canonicalName),
       aliases = Value(aliases);
  static Insertable<ExerciseCacheRow> custom({
    Expression<String>? exerciseId,
    Expression<String>? canonicalName,
    Expression<String>? aliases,
    Expression<String>? equipment,
    Expression<String>? ownerId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (canonicalName != null) 'canonical_name': canonicalName,
      if (aliases != null) 'aliases': aliases,
      if (equipment != null) 'equipment': equipment,
      if (ownerId != null) 'owner_id': ownerId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseCacheCompanion copyWith({
    Value<String>? exerciseId,
    Value<String>? canonicalName,
    Value<List<String>>? aliases,
    Value<String?>? equipment,
    Value<String?>? ownerId,
    Value<int>? rowid,
  }) {
    return ExerciseCacheCompanion(
      exerciseId: exerciseId ?? this.exerciseId,
      canonicalName: canonicalName ?? this.canonicalName,
      aliases: aliases ?? this.aliases,
      equipment: equipment ?? this.equipment,
      ownerId: ownerId ?? this.ownerId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (canonicalName.present) {
      map['canonical_name'] = Variable<String>(canonicalName.value);
    }
    if (aliases.present) {
      map['aliases'] = Variable<String>(
        $ExerciseCacheTable.$converteraliases.toSql(aliases.value),
      );
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseCacheCompanion(')
          ..write('exerciseId: $exerciseId, ')
          ..write('canonicalName: $canonicalName, ')
          ..write('aliases: $aliases, ')
          ..write('equipment: $equipment, ')
          ..write('ownerId: $ownerId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InboxTable extends Inbox with TableInfo<$InboxTable, InboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _checkinIdMeta = const VerificationMeta(
    'checkinId',
  );
  @override
  late final GeneratedColumn<String> checkinId = GeneratedColumn<String>(
    'checkin_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coachIdMeta = const VerificationMeta(
    'coachId',
  );
  @override
  late final GeneratedColumn<String> coachId = GeneratedColumn<String>(
    'coach_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekStartMeta = const VerificationMeta(
    'weekStart',
  );
  @override
  late final GeneratedColumn<String> weekStart = GeneratedColumn<String>(
    'week_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> sentAt =
      GeneratedColumn<int>(
        'sent_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($InboxTable.$convertersentAt);
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    checkinId,
    coachId,
    weekStart,
    body,
    sentAt,
    serverSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<InboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('checkin_id')) {
      context.handle(
        _checkinIdMeta,
        checkinId.isAcceptableOrUnknown(data['checkin_id']!, _checkinIdMeta),
      );
    } else if (isInserting) {
      context.missing(_checkinIdMeta);
    }
    if (data.containsKey('coach_id')) {
      context.handle(
        _coachIdMeta,
        coachId.isAcceptableOrUnknown(data['coach_id']!, _coachIdMeta),
      );
    } else if (isInserting) {
      context.missing(_coachIdMeta);
    }
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    } else if (isInserting) {
      context.missing(_weekStartMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    } else if (isInserting) {
      context.missing(_serverSeqMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {checkinId};
  @override
  InboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InboxRow(
      checkinId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checkin_id'],
      )!,
      coachId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coach_id'],
      )!,
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_start'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      sentAt: $InboxTable.$convertersentAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}sent_at'],
        )!,
      ),
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      )!,
    );
  }

  @override
  $InboxTable createAlias(String alias) {
    return $InboxTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertersentAt =
      const EpochMsConverter();
}

class InboxRow extends DataClass implements Insertable<InboxRow> {
  final String checkinId;
  final String coachId;

  /// ISO date, `YYYY-MM-DD`.
  final String weekStart;
  final String body;
  final DateTime sentAt;
  final int serverSeq;
  const InboxRow({
    required this.checkinId,
    required this.coachId,
    required this.weekStart,
    required this.body,
    required this.sentAt,
    required this.serverSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['checkin_id'] = Variable<String>(checkinId);
    map['coach_id'] = Variable<String>(coachId);
    map['week_start'] = Variable<String>(weekStart);
    map['body'] = Variable<String>(body);
    {
      map['sent_at'] = Variable<int>(
        $InboxTable.$convertersentAt.toSql(sentAt),
      );
    }
    map['server_seq'] = Variable<int>(serverSeq);
    return map;
  }

  InboxCompanion toCompanion(bool nullToAbsent) {
    return InboxCompanion(
      checkinId: Value(checkinId),
      coachId: Value(coachId),
      weekStart: Value(weekStart),
      body: Value(body),
      sentAt: Value(sentAt),
      serverSeq: Value(serverSeq),
    );
  }

  factory InboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InboxRow(
      checkinId: serializer.fromJson<String>(json['checkinId']),
      coachId: serializer.fromJson<String>(json['coachId']),
      weekStart: serializer.fromJson<String>(json['weekStart']),
      body: serializer.fromJson<String>(json['body']),
      sentAt: serializer.fromJson<DateTime>(json['sentAt']),
      serverSeq: serializer.fromJson<int>(json['serverSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'checkinId': serializer.toJson<String>(checkinId),
      'coachId': serializer.toJson<String>(coachId),
      'weekStart': serializer.toJson<String>(weekStart),
      'body': serializer.toJson<String>(body),
      'sentAt': serializer.toJson<DateTime>(sentAt),
      'serverSeq': serializer.toJson<int>(serverSeq),
    };
  }

  InboxRow copyWith({
    String? checkinId,
    String? coachId,
    String? weekStart,
    String? body,
    DateTime? sentAt,
    int? serverSeq,
  }) => InboxRow(
    checkinId: checkinId ?? this.checkinId,
    coachId: coachId ?? this.coachId,
    weekStart: weekStart ?? this.weekStart,
    body: body ?? this.body,
    sentAt: sentAt ?? this.sentAt,
    serverSeq: serverSeq ?? this.serverSeq,
  );
  InboxRow copyWithCompanion(InboxCompanion data) {
    return InboxRow(
      checkinId: data.checkinId.present ? data.checkinId.value : this.checkinId,
      coachId: data.coachId.present ? data.coachId.value : this.coachId,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      body: data.body.present ? data.body.value : this.body,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InboxRow(')
          ..write('checkinId: $checkinId, ')
          ..write('coachId: $coachId, ')
          ..write('weekStart: $weekStart, ')
          ..write('body: $body, ')
          ..write('sentAt: $sentAt, ')
          ..write('serverSeq: $serverSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(checkinId, coachId, weekStart, body, sentAt, serverSeq);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InboxRow &&
          other.checkinId == this.checkinId &&
          other.coachId == this.coachId &&
          other.weekStart == this.weekStart &&
          other.body == this.body &&
          other.sentAt == this.sentAt &&
          other.serverSeq == this.serverSeq);
}

class InboxCompanion extends UpdateCompanion<InboxRow> {
  final Value<String> checkinId;
  final Value<String> coachId;
  final Value<String> weekStart;
  final Value<String> body;
  final Value<DateTime> sentAt;
  final Value<int> serverSeq;
  final Value<int> rowid;
  const InboxCompanion({
    this.checkinId = const Value.absent(),
    this.coachId = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.body = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InboxCompanion.insert({
    required String checkinId,
    required String coachId,
    required String weekStart,
    required String body,
    required DateTime sentAt,
    required int serverSeq,
    this.rowid = const Value.absent(),
  }) : checkinId = Value(checkinId),
       coachId = Value(coachId),
       weekStart = Value(weekStart),
       body = Value(body),
       sentAt = Value(sentAt),
       serverSeq = Value(serverSeq);
  static Insertable<InboxRow> custom({
    Expression<String>? checkinId,
    Expression<String>? coachId,
    Expression<String>? weekStart,
    Expression<String>? body,
    Expression<int>? sentAt,
    Expression<int>? serverSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (checkinId != null) 'checkin_id': checkinId,
      if (coachId != null) 'coach_id': coachId,
      if (weekStart != null) 'week_start': weekStart,
      if (body != null) 'body': body,
      if (sentAt != null) 'sent_at': sentAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InboxCompanion copyWith({
    Value<String>? checkinId,
    Value<String>? coachId,
    Value<String>? weekStart,
    Value<String>? body,
    Value<DateTime>? sentAt,
    Value<int>? serverSeq,
    Value<int>? rowid,
  }) {
    return InboxCompanion(
      checkinId: checkinId ?? this.checkinId,
      coachId: coachId ?? this.coachId,
      weekStart: weekStart ?? this.weekStart,
      body: body ?? this.body,
      sentAt: sentAt ?? this.sentAt,
      serverSeq: serverSeq ?? this.serverSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (checkinId.present) {
      map['checkin_id'] = Variable<String>(checkinId.value);
    }
    if (coachId.present) {
      map['coach_id'] = Variable<String>(coachId.value);
    }
    if (weekStart.present) {
      map['week_start'] = Variable<String>(weekStart.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<int>(
        $InboxTable.$convertersentAt.toSql(sentAt.value),
      );
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InboxCompanion(')
          ..write('checkinId: $checkinId, ')
          ..write('coachId: $coachId, ')
          ..write('weekStart: $weekStart, ')
          ..write('body: $body, ')
          ..write('sentAt: $sentAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FlagCacheTable extends FlagCache
    with TableInfo<$FlagCacheTable, FlagCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FlagCacheTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<FlagKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FlagKind>($FlagCacheTable.$converterkind);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _minSupportedBuildMeta = const VerificationMeta(
    'minSupportedBuild',
  );
  @override
  late final GeneratedColumn<int> minSupportedBuild = GeneratedColumn<int>(
    'min_supported_build',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latestBuildMeta = const VerificationMeta(
    'latestBuild',
  );
  @override
  late final GeneratedColumn<int> latestBuild = GeneratedColumn<int>(
    'latest_build',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($FlagCacheTable.$converterupdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> fetchedAt =
      GeneratedColumn<int>(
        'fetched_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($FlagCacheTable.$converterfetchedAt);
  @override
  List<GeneratedColumn> get $columns => [
    kind,
    key,
    enabled,
    minSupportedBuild,
    latestBuild,
    message,
    updatedAt,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'flag_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<FlagCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('min_supported_build')) {
      context.handle(
        _minSupportedBuildMeta,
        minSupportedBuild.isAcceptableOrUnknown(
          data['min_supported_build']!,
          _minSupportedBuildMeta,
        ),
      );
    }
    if (data.containsKey('latest_build')) {
      context.handle(
        _latestBuildMeta,
        latestBuild.isAcceptableOrUnknown(
          data['latest_build']!,
          _latestBuildMeta,
        ),
      );
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, key};
  @override
  FlagCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FlagCacheRow(
      kind: $FlagCacheTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      ),
      minSupportedBuild: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_supported_build'],
      ),
      latestBuild: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}latest_build'],
      ),
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      ),
      updatedAt: $FlagCacheTable.$converterupdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        ),
      ),
      fetchedAt: $FlagCacheTable.$converterfetchedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}fetched_at'],
        )!,
      ),
    );
  }

  @override
  $FlagCacheTable createAlias(String alias) {
    return $FlagCacheTable(attachedDatabase, alias);
  }

  static TypeConverter<FlagKind, String> $converterkind =
      const FlagKindConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const EpochMsConverter();
  static TypeConverter<DateTime?, int?> $converterupdatedAtn =
      NullAwareTypeConverter.wrap($converterupdatedAt);
  static TypeConverter<DateTime, int> $converterfetchedAt =
      const EpochMsConverter();
}

class FlagCacheRow extends DataClass implements Insertable<FlagCacheRow> {
  final FlagKind kind;

  /// Flag key, or platform for a policy row.
  final String key;
  final bool? enabled;
  final int? minSupportedBuild;
  final int? latestBuild;
  final String? message;

  /// The server's own `updated_at`, when it sends one.
  final DateTime? updatedAt;

  /// When this device fetched the row.
  final DateTime fetchedAt;
  const FlagCacheRow({
    required this.kind,
    required this.key,
    this.enabled,
    this.minSupportedBuild,
    this.latestBuild,
    this.message,
    this.updatedAt,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['kind'] = Variable<String>(
        $FlagCacheTable.$converterkind.toSql(kind),
      );
    }
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || enabled != null) {
      map['enabled'] = Variable<bool>(enabled);
    }
    if (!nullToAbsent || minSupportedBuild != null) {
      map['min_supported_build'] = Variable<int>(minSupportedBuild);
    }
    if (!nullToAbsent || latestBuild != null) {
      map['latest_build'] = Variable<int>(latestBuild);
    }
    if (!nullToAbsent || message != null) {
      map['message'] = Variable<String>(message);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<int>(
        $FlagCacheTable.$converterupdatedAtn.toSql(updatedAt),
      );
    }
    {
      map['fetched_at'] = Variable<int>(
        $FlagCacheTable.$converterfetchedAt.toSql(fetchedAt),
      );
    }
    return map;
  }

  FlagCacheCompanion toCompanion(bool nullToAbsent) {
    return FlagCacheCompanion(
      kind: Value(kind),
      key: Value(key),
      enabled: enabled == null && nullToAbsent
          ? const Value.absent()
          : Value(enabled),
      minSupportedBuild: minSupportedBuild == null && nullToAbsent
          ? const Value.absent()
          : Value(minSupportedBuild),
      latestBuild: latestBuild == null && nullToAbsent
          ? const Value.absent()
          : Value(latestBuild),
      message: message == null && nullToAbsent
          ? const Value.absent()
          : Value(message),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory FlagCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FlagCacheRow(
      kind: serializer.fromJson<FlagKind>(json['kind']),
      key: serializer.fromJson<String>(json['key']),
      enabled: serializer.fromJson<bool?>(json['enabled']),
      minSupportedBuild: serializer.fromJson<int?>(json['minSupportedBuild']),
      latestBuild: serializer.fromJson<int?>(json['latestBuild']),
      message: serializer.fromJson<String?>(json['message']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<FlagKind>(kind),
      'key': serializer.toJson<String>(key),
      'enabled': serializer.toJson<bool?>(enabled),
      'minSupportedBuild': serializer.toJson<int?>(minSupportedBuild),
      'latestBuild': serializer.toJson<int?>(latestBuild),
      'message': serializer.toJson<String?>(message),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  FlagCacheRow copyWith({
    FlagKind? kind,
    String? key,
    Value<bool?> enabled = const Value.absent(),
    Value<int?> minSupportedBuild = const Value.absent(),
    Value<int?> latestBuild = const Value.absent(),
    Value<String?> message = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    DateTime? fetchedAt,
  }) => FlagCacheRow(
    kind: kind ?? this.kind,
    key: key ?? this.key,
    enabled: enabled.present ? enabled.value : this.enabled,
    minSupportedBuild: minSupportedBuild.present
        ? minSupportedBuild.value
        : this.minSupportedBuild,
    latestBuild: latestBuild.present ? latestBuild.value : this.latestBuild,
    message: message.present ? message.value : this.message,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  FlagCacheRow copyWithCompanion(FlagCacheCompanion data) {
    return FlagCacheRow(
      kind: data.kind.present ? data.kind.value : this.kind,
      key: data.key.present ? data.key.value : this.key,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      minSupportedBuild: data.minSupportedBuild.present
          ? data.minSupportedBuild.value
          : this.minSupportedBuild,
      latestBuild: data.latestBuild.present
          ? data.latestBuild.value
          : this.latestBuild,
      message: data.message.present ? data.message.value : this.message,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FlagCacheRow(')
          ..write('kind: $kind, ')
          ..write('key: $key, ')
          ..write('enabled: $enabled, ')
          ..write('minSupportedBuild: $minSupportedBuild, ')
          ..write('latestBuild: $latestBuild, ')
          ..write('message: $message, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    kind,
    key,
    enabled,
    minSupportedBuild,
    latestBuild,
    message,
    updatedAt,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FlagCacheRow &&
          other.kind == this.kind &&
          other.key == this.key &&
          other.enabled == this.enabled &&
          other.minSupportedBuild == this.minSupportedBuild &&
          other.latestBuild == this.latestBuild &&
          other.message == this.message &&
          other.updatedAt == this.updatedAt &&
          other.fetchedAt == this.fetchedAt);
}

class FlagCacheCompanion extends UpdateCompanion<FlagCacheRow> {
  final Value<FlagKind> kind;
  final Value<String> key;
  final Value<bool?> enabled;
  final Value<int?> minSupportedBuild;
  final Value<int?> latestBuild;
  final Value<String?> message;
  final Value<DateTime?> updatedAt;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const FlagCacheCompanion({
    this.kind = const Value.absent(),
    this.key = const Value.absent(),
    this.enabled = const Value.absent(),
    this.minSupportedBuild = const Value.absent(),
    this.latestBuild = const Value.absent(),
    this.message = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FlagCacheCompanion.insert({
    required FlagKind kind,
    required String key,
    this.enabled = const Value.absent(),
    this.minSupportedBuild = const Value.absent(),
    this.latestBuild = const Value.absent(),
    this.message = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       key = Value(key),
       fetchedAt = Value(fetchedAt);
  static Insertable<FlagCacheRow> custom({
    Expression<String>? kind,
    Expression<String>? key,
    Expression<bool>? enabled,
    Expression<int>? minSupportedBuild,
    Expression<int>? latestBuild,
    Expression<String>? message,
    Expression<int>? updatedAt,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (key != null) 'key': key,
      if (enabled != null) 'enabled': enabled,
      if (minSupportedBuild != null) 'min_supported_build': minSupportedBuild,
      if (latestBuild != null) 'latest_build': latestBuild,
      if (message != null) 'message': message,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FlagCacheCompanion copyWith({
    Value<FlagKind>? kind,
    Value<String>? key,
    Value<bool?>? enabled,
    Value<int?>? minSupportedBuild,
    Value<int?>? latestBuild,
    Value<String?>? message,
    Value<DateTime?>? updatedAt,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return FlagCacheCompanion(
      kind: kind ?? this.kind,
      key: key ?? this.key,
      enabled: enabled ?? this.enabled,
      minSupportedBuild: minSupportedBuild ?? this.minSupportedBuild,
      latestBuild: latestBuild ?? this.latestBuild,
      message: message ?? this.message,
      updatedAt: updatedAt ?? this.updatedAt,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(
        $FlagCacheTable.$converterkind.toSql(kind.value),
      );
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (minSupportedBuild.present) {
      map['min_supported_build'] = Variable<int>(minSupportedBuild.value);
    }
    if (latestBuild.present) {
      map['latest_build'] = Variable<int>(latestBuild.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $FlagCacheTable.$converterupdatedAtn.toSql(updatedAt.value),
      );
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(
        $FlagCacheTable.$converterfetchedAt.toSql(fetchedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FlagCacheCompanion(')
          ..write('kind: $kind, ')
          ..write('key: $key, ')
          ..write('enabled: $enabled, ')
          ..write('minSupportedBuild: $minSupportedBuild, ')
          ..write('latestBuild: $latestBuild, ')
          ..write('message: $message, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalSetVersionsTable localSetVersions = $LocalSetVersionsTable(
    this,
  );
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final $ExerciseCacheTable exerciseCache = $ExerciseCacheTable(this);
  late final $InboxTable inbox = $InboxTable(this);
  late final $FlagCacheTable flagCache = $FlagCacheTable(this);
  late final Index localSetVersionsEntity = Index(
    'local_set_versions_entity',
    'CREATE INDEX local_set_versions_entity ON local_set_versions (entity_id, version_no)',
  );
  late final Index outboxEligible = Index(
    'outbox_eligible',
    'CREATE INDEX outbox_eligible ON outbox (eligible_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localSetVersions,
    outbox,
    syncState,
    exerciseCache,
    inbox,
    flagCache,
    localSetVersionsEntity,
    outboxEligible,
  ];
}

typedef $$LocalSetVersionsTableCreateCompanionBuilder =
    LocalSetVersionsCompanion Function({
      required String opId,
      required String entityId,
      required int versionNo,
      Value<String?> baseOpId,
      required String memberId,
      required String exerciseId,
      required DateTime performedAt,
      required int setIndex,
      required int reps,
      Value<int?> loadG,
      Value<WeightUnit?> unitEntered,
      required bool bodyweight,
      Value<int?> addedLoadG,
      Value<int?> rpeTenths,
      Value<int?> rir,
      required bool eachSide,
      required SetSource source,
      required String parserVersion,
      Value<String?> confidence,
      required bool isTombstone,
      Value<int?> serverSeq,
      Value<DateTime?> receivedAt,
      required LocalStatus status,
      Value<RejectReason?> rejectReason,
      Value<int> rowid,
    });
typedef $$LocalSetVersionsTableUpdateCompanionBuilder =
    LocalSetVersionsCompanion Function({
      Value<String> opId,
      Value<String> entityId,
      Value<int> versionNo,
      Value<String?> baseOpId,
      Value<String> memberId,
      Value<String> exerciseId,
      Value<DateTime> performedAt,
      Value<int> setIndex,
      Value<int> reps,
      Value<int?> loadG,
      Value<WeightUnit?> unitEntered,
      Value<bool> bodyweight,
      Value<int?> addedLoadG,
      Value<int?> rpeTenths,
      Value<int?> rir,
      Value<bool> eachSide,
      Value<SetSource> source,
      Value<String> parserVersion,
      Value<String?> confidence,
      Value<bool> isTombstone,
      Value<int?> serverSeq,
      Value<DateTime?> receivedAt,
      Value<LocalStatus> status,
      Value<RejectReason?> rejectReason,
      Value<int> rowid,
    });

final class $$LocalSetVersionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LocalSetVersionsTable,
          LocalSetVersionRow
        > {
  $$LocalSetVersionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$OutboxTable, List<OutboxRow>> _outboxRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.outbox,
    aliasName: 'local_set_versions__op_id__outbox__op_id',
  );

  $$OutboxTableProcessedTableManager get outboxRefs {
    final manager = $$OutboxTableTableManager(
      $_db,
      $_db.outbox,
    ).filter((f) => f.opId.opId.sqlEquals($_itemColumn<String>('op_id')!));

    final cache = $_typedResult.readTableOrNull(_outboxRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LocalSetVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSetVersionsTable> {
  $$LocalSetVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versionNo => $composableBuilder(
    column: $table.versionNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseOpId => $composableBuilder(
    column: $table.baseOpId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get performedAt =>
      $composableBuilder(
        column: $table.performedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get setIndex => $composableBuilder(
    column: $table.setIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loadG => $composableBuilder(
    column: $table.loadG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<WeightUnit?, WeightUnit, String>
  get unitEntered => $composableBuilder(
    column: $table.unitEntered,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get bodyweight => $composableBuilder(
    column: $table.bodyweight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get addedLoadG => $composableBuilder(
    column: $table.addedLoadG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rpeTenths => $composableBuilder(
    column: $table.rpeTenths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rir => $composableBuilder(
    column: $table.rir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get eachSide => $composableBuilder(
    column: $table.eachSide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SetSource, SetSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTombstone => $composableBuilder(
    column: $table.isTombstone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get receivedAt =>
      $composableBuilder(
        column: $table.receivedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalStatus, LocalStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RejectReason?, RejectReason, String>
  get rejectReason => $composableBuilder(
    column: $table.rejectReason,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> outboxRefs(
    Expression<bool> Function($$OutboxTableFilterComposer f) f,
  ) {
    final $$OutboxTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opId,
      referencedTable: $db.outbox,
      getReferencedColumn: (t) => t.opId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutboxTableFilterComposer(
            $db: $db,
            $table: $db.outbox,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalSetVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSetVersionsTable> {
  $$LocalSetVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versionNo => $composableBuilder(
    column: $table.versionNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseOpId => $composableBuilder(
    column: $table.baseOpId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get performedAt => $composableBuilder(
    column: $table.performedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setIndex => $composableBuilder(
    column: $table.setIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loadG => $composableBuilder(
    column: $table.loadG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitEntered => $composableBuilder(
    column: $table.unitEntered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bodyweight => $composableBuilder(
    column: $table.bodyweight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedLoadG => $composableBuilder(
    column: $table.addedLoadG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rpeTenths => $composableBuilder(
    column: $table.rpeTenths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rir => $composableBuilder(
    column: $table.rir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get eachSide => $composableBuilder(
    column: $table.eachSide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTombstone => $composableBuilder(
    column: $table.isTombstone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rejectReason => $composableBuilder(
    column: $table.rejectReason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSetVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSetVersionsTable> {
  $$LocalSetVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get opId =>
      $composableBuilder(column: $table.opId, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<int> get versionNo =>
      $composableBuilder(column: $table.versionNo, builder: (column) => column);

  GeneratedColumn<String> get baseOpId =>
      $composableBuilder(column: $table.baseOpId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get performedAt =>
      $composableBuilder(
        column: $table.performedAt,
        builder: (column) => column,
      );

  GeneratedColumn<int> get setIndex =>
      $composableBuilder(column: $table.setIndex, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get loadG =>
      $composableBuilder(column: $table.loadG, builder: (column) => column);

  GeneratedColumnWithTypeConverter<WeightUnit?, String> get unitEntered =>
      $composableBuilder(
        column: $table.unitEntered,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get bodyweight => $composableBuilder(
    column: $table.bodyweight,
    builder: (column) => column,
  );

  GeneratedColumn<int> get addedLoadG => $composableBuilder(
    column: $table.addedLoadG,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rpeTenths =>
      $composableBuilder(column: $table.rpeTenths, builder: (column) => column);

  GeneratedColumn<int> get rir =>
      $composableBuilder(column: $table.rir, builder: (column) => column);

  GeneratedColumn<bool> get eachSide =>
      $composableBuilder(column: $table.eachSide, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SetSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTombstone => $composableBuilder(
    column: $table.isTombstone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get receivedAt =>
      $composableBuilder(
        column: $table.receivedAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<LocalStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RejectReason?, String> get rejectReason =>
      $composableBuilder(
        column: $table.rejectReason,
        builder: (column) => column,
      );

  Expression<T> outboxRefs<T extends Object>(
    Expression<T> Function($$OutboxTableAnnotationComposer a) f,
  ) {
    final $$OutboxTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opId,
      referencedTable: $db.outbox,
      getReferencedColumn: (t) => t.opId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutboxTableAnnotationComposer(
            $db: $db,
            $table: $db.outbox,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalSetVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSetVersionsTable,
          LocalSetVersionRow,
          $$LocalSetVersionsTableFilterComposer,
          $$LocalSetVersionsTableOrderingComposer,
          $$LocalSetVersionsTableAnnotationComposer,
          $$LocalSetVersionsTableCreateCompanionBuilder,
          $$LocalSetVersionsTableUpdateCompanionBuilder,
          (LocalSetVersionRow, $$LocalSetVersionsTableReferences),
          LocalSetVersionRow,
          PrefetchHooks Function({bool outboxRefs})
        > {
  $$LocalSetVersionsTableTableManager(
    _$AppDatabase db,
    $LocalSetVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSetVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSetVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSetVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> opId = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<int> versionNo = const Value.absent(),
                Value<String?> baseOpId = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<DateTime> performedAt = const Value.absent(),
                Value<int> setIndex = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int?> loadG = const Value.absent(),
                Value<WeightUnit?> unitEntered = const Value.absent(),
                Value<bool> bodyweight = const Value.absent(),
                Value<int?> addedLoadG = const Value.absent(),
                Value<int?> rpeTenths = const Value.absent(),
                Value<int?> rir = const Value.absent(),
                Value<bool> eachSide = const Value.absent(),
                Value<SetSource> source = const Value.absent(),
                Value<String> parserVersion = const Value.absent(),
                Value<String?> confidence = const Value.absent(),
                Value<bool> isTombstone = const Value.absent(),
                Value<int?> serverSeq = const Value.absent(),
                Value<DateTime?> receivedAt = const Value.absent(),
                Value<LocalStatus> status = const Value.absent(),
                Value<RejectReason?> rejectReason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSetVersionsCompanion(
                opId: opId,
                entityId: entityId,
                versionNo: versionNo,
                baseOpId: baseOpId,
                memberId: memberId,
                exerciseId: exerciseId,
                performedAt: performedAt,
                setIndex: setIndex,
                reps: reps,
                loadG: loadG,
                unitEntered: unitEntered,
                bodyweight: bodyweight,
                addedLoadG: addedLoadG,
                rpeTenths: rpeTenths,
                rir: rir,
                eachSide: eachSide,
                source: source,
                parserVersion: parserVersion,
                confidence: confidence,
                isTombstone: isTombstone,
                serverSeq: serverSeq,
                receivedAt: receivedAt,
                status: status,
                rejectReason: rejectReason,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String opId,
                required String entityId,
                required int versionNo,
                Value<String?> baseOpId = const Value.absent(),
                required String memberId,
                required String exerciseId,
                required DateTime performedAt,
                required int setIndex,
                required int reps,
                Value<int?> loadG = const Value.absent(),
                Value<WeightUnit?> unitEntered = const Value.absent(),
                required bool bodyweight,
                Value<int?> addedLoadG = const Value.absent(),
                Value<int?> rpeTenths = const Value.absent(),
                Value<int?> rir = const Value.absent(),
                required bool eachSide,
                required SetSource source,
                required String parserVersion,
                Value<String?> confidence = const Value.absent(),
                required bool isTombstone,
                Value<int?> serverSeq = const Value.absent(),
                Value<DateTime?> receivedAt = const Value.absent(),
                required LocalStatus status,
                Value<RejectReason?> rejectReason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSetVersionsCompanion.insert(
                opId: opId,
                entityId: entityId,
                versionNo: versionNo,
                baseOpId: baseOpId,
                memberId: memberId,
                exerciseId: exerciseId,
                performedAt: performedAt,
                setIndex: setIndex,
                reps: reps,
                loadG: loadG,
                unitEntered: unitEntered,
                bodyweight: bodyweight,
                addedLoadG: addedLoadG,
                rpeTenths: rpeTenths,
                rir: rir,
                eachSide: eachSide,
                source: source,
                parserVersion: parserVersion,
                confidence: confidence,
                isTombstone: isTombstone,
                serverSeq: serverSeq,
                receivedAt: receivedAt,
                status: status,
                rejectReason: rejectReason,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSetVersionsTable, LocalSetVersionRow>(
                    table,
                  ),
                  $$LocalSetVersionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({outboxRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (outboxRefs) db.outbox],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (outboxRefs)
                    await $_getPrefetchedDataByColumns<
                      LocalSetVersionRow,
                      $LocalSetVersionsTable,
                      OutboxRow,
                      $OutboxTable
                    >(
                      currentTable: table,
                      referencedTable: $$LocalSetVersionsTableReferences
                          ._outboxRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LocalSetVersionsTableReferences(
                            db,
                            table,
                            p0,
                          ).outboxRefs,
                      currentColumn: 'op_id',
                      referencedColumn: 'op_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LocalSetVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSetVersionsTable,
      LocalSetVersionRow,
      $$LocalSetVersionsTableFilterComposer,
      $$LocalSetVersionsTableOrderingComposer,
      $$LocalSetVersionsTableAnnotationComposer,
      $$LocalSetVersionsTableCreateCompanionBuilder,
      $$LocalSetVersionsTableUpdateCompanionBuilder,
      (LocalSetVersionRow, $$LocalSetVersionsTableReferences),
      LocalSetVersionRow,
      PrefetchHooks Function({bool outboxRefs})
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  required String opId,
  required OutboxKind kind,
  required String entityId,
  required int versionNo,
  Value<String?> baseOpId,
  required bool isTombstone,
  required String payload,
  required String payloadSha256,
  required DateTime createdAtClient,
  required DateTime eligibleAt,
  Value<int> attempts,
  Value<DateTime?> lastAttemptAt,
  Value<String?> lastError,
  Value<int> rowid,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<String> opId,
  Value<OutboxKind> kind,
  Value<String> entityId,
  Value<int> versionNo,
  Value<String?> baseOpId,
  Value<bool> isTombstone,
  Value<String> payload,
  Value<String> payloadSha256,
  Value<DateTime> createdAtClient,
  Value<DateTime> eligibleAt,
  Value<int> attempts,
  Value<DateTime?> lastAttemptAt,
  Value<String?> lastError,
  Value<int> rowid,
});

final class $$OutboxTableReferences
    extends BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow> {
  $$OutboxTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LocalSetVersionsTable _opIdTable(_$AppDatabase db) => db
      .localSetVersions
      .createAlias('outbox__op_id__local_set_versions__op_id');

  $$LocalSetVersionsTableProcessedTableManager get opId {
    final $_column = $_itemColumn<String>('op_id')!;

    final manager = $$LocalSetVersionsTableTableManager(
      $_db,
      $_db.localSetVersions,
    ).filter((f) => f.opId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_opIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OutboxTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<OutboxKind, OutboxKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versionNo => $composableBuilder(
    column: $table.versionNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseOpId => $composableBuilder(
    column: $table.baseOpId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTombstone => $composableBuilder(
    column: $table.isTombstone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAtClient =>
      $composableBuilder(
        column: $table.createdAtClient,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get eligibleAt =>
      $composableBuilder(
        column: $table.eligibleAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get lastAttemptAt =>
      $composableBuilder(
        column: $table.lastAttemptAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  $$LocalSetVersionsTableFilterComposer get opId {
    final $$LocalSetVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opId,
      referencedTable: $db.localSetVersions,
      getReferencedColumn: (t) => t.opId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSetVersionsTableFilterComposer(
            $db: $db,
            $table: $db.localSetVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versionNo => $composableBuilder(
    column: $table.versionNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseOpId => $composableBuilder(
    column: $table.baseOpId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTombstone => $composableBuilder(
    column: $table.isTombstone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtClient => $composableBuilder(
    column: $table.createdAtClient,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eligibleAt => $composableBuilder(
    column: $table.eligibleAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocalSetVersionsTableOrderingComposer get opId {
    final $$LocalSetVersionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opId,
      referencedTable: $db.localSetVersions,
      getReferencedColumn: (t) => t.opId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSetVersionsTableOrderingComposer(
            $db: $db,
            $table: $db.localSetVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<OutboxKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<int> get versionNo =>
      $composableBuilder(column: $table.versionNo, builder: (column) => column);

  GeneratedColumn<String> get baseOpId =>
      $composableBuilder(column: $table.baseOpId, builder: (column) => column);

  GeneratedColumn<bool> get isTombstone => $composableBuilder(
    column: $table.isTombstone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAtClient =>
      $composableBuilder(
        column: $table.createdAtClient,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime, int> get eligibleAt =>
      $composableBuilder(
        column: $table.eligibleAt,
        builder: (column) => column,
      );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get lastAttemptAt =>
      $composableBuilder(
        column: $table.lastAttemptAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  $$LocalSetVersionsTableAnnotationComposer get opId {
    final $$LocalSetVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opId,
      referencedTable: $db.localSetVersions,
      getReferencedColumn: (t) => t.opId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSetVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.localSetVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxTable,
          OutboxRow,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxRow, $$OutboxTableReferences),
          OutboxRow,
          PrefetchHooks Function({bool opId})
        > {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> opId = const Value.absent(),
                Value<OutboxKind> kind = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<int> versionNo = const Value.absent(),
                Value<String?> baseOpId = const Value.absent(),
                Value<bool> isTombstone = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> payloadSha256 = const Value.absent(),
                Value<DateTime> createdAtClient = const Value.absent(),
                Value<DateTime> eligibleAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxCompanion(
                opId: opId,
                kind: kind,
                entityId: entityId,
                versionNo: versionNo,
                baseOpId: baseOpId,
                isTombstone: isTombstone,
                payload: payload,
                payloadSha256: payloadSha256,
                createdAtClient: createdAtClient,
                eligibleAt: eligibleAt,
                attempts: attempts,
                lastAttemptAt: lastAttemptAt,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String opId,
                required OutboxKind kind,
                required String entityId,
                required int versionNo,
                Value<String?> baseOpId = const Value.absent(),
                required bool isTombstone,
                required String payload,
                required String payloadSha256,
                required DateTime createdAtClient,
                required DateTime eligibleAt,
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxCompanion.insert(
                opId: opId,
                kind: kind,
                entityId: entityId,
                versionNo: versionNo,
                baseOpId: baseOpId,
                isTombstone: isTombstone,
                payload: payload,
                payloadSha256: payloadSha256,
                createdAtClient: createdAtClient,
                eligibleAt: eligibleAt,
                attempts: attempts,
                lastAttemptAt: lastAttemptAt,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxRow>(table),
                  $$OutboxTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({opId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (opId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.opId,
                        referencedTable: $$OutboxTableReferences._opIdTable(db),
                        referencedColumn: $$OutboxTableReferences
                            ._opIdTable(db)
                            .opId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxTable,
      OutboxRow,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxRow, $$OutboxTableReferences),
      OutboxRow,
      PrefetchHooks Function({bool opId})
    >;
typedef $$SyncStateTableCreateCompanionBuilder = SyncStateCompanion Function({
  Value<int> id,
  Value<int> pullCursor,
  Value<DateTime?> lastPushAt,
  Value<DateTime?> lastPullAt,
  required int schemaVersion,
  Value<String?> upgradeRequiredMessage,
});
typedef $$SyncStateTableUpdateCompanionBuilder = SyncStateCompanion Function({
  Value<int> id,
  Value<int> pullCursor,
  Value<DateTime?> lastPushAt,
  Value<DateTime?> lastPullAt,
  Value<int> schemaVersion,
  Value<String?> upgradeRequiredMessage,
});

class $$SyncStateTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pullCursor => $composableBuilder(
    column: $table.pullCursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get lastPushAt =>
      $composableBuilder(
        column: $table.lastPushAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get lastPullAt =>
      $composableBuilder(
        column: $table.lastPullAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get upgradeRequiredMessage => $composableBuilder(
    column: $table.upgradeRequiredMessage,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStateTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pullCursor => $composableBuilder(
    column: $table.pullCursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPushAt => $composableBuilder(
    column: $table.lastPushAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get upgradeRequiredMessage => $composableBuilder(
    column: $table.upgradeRequiredMessage,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get pullCursor => $composableBuilder(
    column: $table.pullCursor,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get lastPushAt =>
      $composableBuilder(
        column: $table.lastPushAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, int> get lastPullAt =>
      $composableBuilder(
        column: $table.lastPullAt,
        builder: (column) => column,
      );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get upgradeRequiredMessage => $composableBuilder(
    column: $table.upgradeRequiredMessage,
    builder: (column) => column,
  );
}

class $$SyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStateTable,
          SyncStateRow,
          $$SyncStateTableFilterComposer,
          $$SyncStateTableOrderingComposer,
          $$SyncStateTableAnnotationComposer,
          $$SyncStateTableCreateCompanionBuilder,
          $$SyncStateTableUpdateCompanionBuilder,
          (
            SyncStateRow,
            BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>,
          ),
          SyncStateRow,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableManager(_$AppDatabase db, $SyncStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> pullCursor = const Value.absent(),
                Value<DateTime?> lastPushAt = const Value.absent(),
                Value<DateTime?> lastPullAt = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String?> upgradeRequiredMessage = const Value.absent(),
              }) => SyncStateCompanion(
                id: id,
                pullCursor: pullCursor,
                lastPushAt: lastPushAt,
                lastPullAt: lastPullAt,
                schemaVersion: schemaVersion,
                upgradeRequiredMessage: upgradeRequiredMessage,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> pullCursor = const Value.absent(),
                Value<DateTime?> lastPushAt = const Value.absent(),
                Value<DateTime?> lastPullAt = const Value.absent(),
                required int schemaVersion,
                Value<String?> upgradeRequiredMessage = const Value.absent(),
              }) => SyncStateCompanion.insert(
                id: id,
                pullCursor: pullCursor,
                lastPushAt: lastPushAt,
                lastPullAt: lastPullAt,
                schemaVersion: schemaVersion,
                upgradeRequiredMessage: upgradeRequiredMessage,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStateTable, SyncStateRow>(table),
                  BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStateTable,
      SyncStateRow,
      $$SyncStateTableFilterComposer,
      $$SyncStateTableOrderingComposer,
      $$SyncStateTableAnnotationComposer,
      $$SyncStateTableCreateCompanionBuilder,
      $$SyncStateTableUpdateCompanionBuilder,
      (
        SyncStateRow,
        BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>,
      ),
      SyncStateRow,
      PrefetchHooks Function()
    >;
typedef $$ExerciseCacheTableCreateCompanionBuilder =
    ExerciseCacheCompanion Function({
      required String exerciseId,
      required String canonicalName,
      required List<String> aliases,
      Value<String?> equipment,
      Value<String?> ownerId,
      Value<int> rowid,
    });
typedef $$ExerciseCacheTableUpdateCompanionBuilder =
    ExerciseCacheCompanion Function({
      Value<String> exerciseId,
      Value<String> canonicalName,
      Value<List<String>> aliases,
      Value<String?> equipment,
      Value<String?> ownerId,
      Value<int> rowid,
    });

class $$ExerciseCacheTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseCacheTable> {
  $$ExerciseCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get canonicalName => $composableBuilder(
    column: $table.canonicalName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get aliases => $composableBuilder(
    column: $table.aliases,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExerciseCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseCacheTable> {
  $$ExerciseCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get canonicalName => $composableBuilder(
    column: $table.canonicalName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aliases => $composableBuilder(
    column: $table.aliases,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExerciseCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseCacheTable> {
  $$ExerciseCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get canonicalName => $composableBuilder(
    column: $table.canonicalName,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<String>, String> get aliases =>
      $composableBuilder(column: $table.aliases, builder: (column) => column);

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);
}

class $$ExerciseCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseCacheTable,
          ExerciseCacheRow,
          $$ExerciseCacheTableFilterComposer,
          $$ExerciseCacheTableOrderingComposer,
          $$ExerciseCacheTableAnnotationComposer,
          $$ExerciseCacheTableCreateCompanionBuilder,
          $$ExerciseCacheTableUpdateCompanionBuilder,
          (
            ExerciseCacheRow,
            BaseReferences<
              _$AppDatabase,
              $ExerciseCacheTable,
              ExerciseCacheRow
            >,
          ),
          ExerciseCacheRow,
          PrefetchHooks Function()
        > {
  $$ExerciseCacheTableTableManager(_$AppDatabase db, $ExerciseCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> exerciseId = const Value.absent(),
                Value<String> canonicalName = const Value.absent(),
                Value<List<String>> aliases = const Value.absent(),
                Value<String?> equipment = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseCacheCompanion(
                exerciseId: exerciseId,
                canonicalName: canonicalName,
                aliases: aliases,
                equipment: equipment,
                ownerId: ownerId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String exerciseId,
                required String canonicalName,
                required List<String> aliases,
                Value<String?> equipment = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseCacheCompanion.insert(
                exerciseId: exerciseId,
                canonicalName: canonicalName,
                aliases: aliases,
                equipment: equipment,
                ownerId: ownerId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseCacheTable, ExerciseCacheRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExerciseCacheTable,
                    ExerciseCacheRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExerciseCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseCacheTable,
      ExerciseCacheRow,
      $$ExerciseCacheTableFilterComposer,
      $$ExerciseCacheTableOrderingComposer,
      $$ExerciseCacheTableAnnotationComposer,
      $$ExerciseCacheTableCreateCompanionBuilder,
      $$ExerciseCacheTableUpdateCompanionBuilder,
      (
        ExerciseCacheRow,
        BaseReferences<_$AppDatabase, $ExerciseCacheTable, ExerciseCacheRow>,
      ),
      ExerciseCacheRow,
      PrefetchHooks Function()
    >;
typedef $$InboxTableCreateCompanionBuilder = InboxCompanion Function({
  required String checkinId,
  required String coachId,
  required String weekStart,
  required String body,
  required DateTime sentAt,
  required int serverSeq,
  Value<int> rowid,
});
typedef $$InboxTableUpdateCompanionBuilder = InboxCompanion Function({
  Value<String> checkinId,
  Value<String> coachId,
  Value<String> weekStart,
  Value<String> body,
  Value<DateTime> sentAt,
  Value<int> serverSeq,
  Value<int> rowid,
});

class $$InboxTableFilterComposer extends Composer<_$AppDatabase, $InboxTable> {
  $$InboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get checkinId => $composableBuilder(
    column: $table.checkinId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coachId => $composableBuilder(
    column: $table.coachId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get sentAt =>
      $composableBuilder(
        column: $table.sentAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InboxTableOrderingComposer
    extends Composer<_$AppDatabase, $InboxTable> {
  $$InboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get checkinId => $composableBuilder(
    column: $table.checkinId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coachId => $composableBuilder(
    column: $table.coachId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $InboxTable> {
  $$InboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get checkinId =>
      $composableBuilder(column: $table.checkinId, builder: (column) => column);

  GeneratedColumn<String> get coachId =>
      $composableBuilder(column: $table.coachId, builder: (column) => column);

  GeneratedColumn<String> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);
}

class $$InboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InboxTable,
          InboxRow,
          $$InboxTableFilterComposer,
          $$InboxTableOrderingComposer,
          $$InboxTableAnnotationComposer,
          $$InboxTableCreateCompanionBuilder,
          $$InboxTableUpdateCompanionBuilder,
          (InboxRow, BaseReferences<_$AppDatabase, $InboxTable, InboxRow>),
          InboxRow,
          PrefetchHooks Function()
        > {
  $$InboxTableTableManager(_$AppDatabase db, $InboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> checkinId = const Value.absent(),
                Value<String> coachId = const Value.absent(),
                Value<String> weekStart = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> sentAt = const Value.absent(),
                Value<int> serverSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InboxCompanion(
                checkinId: checkinId,
                coachId: coachId,
                weekStart: weekStart,
                body: body,
                sentAt: sentAt,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String checkinId,
                required String coachId,
                required String weekStart,
                required String body,
                required DateTime sentAt,
                required int serverSeq,
                Value<int> rowid = const Value.absent(),
              }) => InboxCompanion.insert(
                checkinId: checkinId,
                coachId: coachId,
                weekStart: weekStart,
                body: body,
                sentAt: sentAt,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InboxTable, InboxRow>(table),
                  BaseReferences<_$AppDatabase, $InboxTable, InboxRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InboxTable,
      InboxRow,
      $$InboxTableFilterComposer,
      $$InboxTableOrderingComposer,
      $$InboxTableAnnotationComposer,
      $$InboxTableCreateCompanionBuilder,
      $$InboxTableUpdateCompanionBuilder,
      (InboxRow, BaseReferences<_$AppDatabase, $InboxTable, InboxRow>),
      InboxRow,
      PrefetchHooks Function()
    >;
typedef $$FlagCacheTableCreateCompanionBuilder = FlagCacheCompanion Function({
  required FlagKind kind,
  required String key,
  Value<bool?> enabled,
  Value<int?> minSupportedBuild,
  Value<int?> latestBuild,
  Value<String?> message,
  Value<DateTime?> updatedAt,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$FlagCacheTableUpdateCompanionBuilder = FlagCacheCompanion Function({
  Value<FlagKind> kind,
  Value<String> key,
  Value<bool?> enabled,
  Value<int?> minSupportedBuild,
  Value<int?> latestBuild,
  Value<String?> message,
  Value<DateTime?> updatedAt,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$FlagCacheTableFilterComposer
    extends Composer<_$AppDatabase, $FlagCacheTable> {
  $$FlagCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<FlagKind, FlagKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minSupportedBuild => $composableBuilder(
    column: $table.minSupportedBuild,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get latestBuild => $composableBuilder(
    column: $table.latestBuild,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get fetchedAt =>
      $composableBuilder(
        column: $table.fetchedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$FlagCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $FlagCacheTable> {
  $$FlagCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minSupportedBuild => $composableBuilder(
    column: $table.minSupportedBuild,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get latestBuild => $composableBuilder(
    column: $table.latestBuild,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FlagCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $FlagCacheTable> {
  $$FlagCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<FlagKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get minSupportedBuild => $composableBuilder(
    column: $table.minSupportedBuild,
    builder: (column) => column,
  );

  GeneratedColumn<int> get latestBuild => $composableBuilder(
    column: $table.latestBuild,
    builder: (column) => column,
  );

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$FlagCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FlagCacheTable,
          FlagCacheRow,
          $$FlagCacheTableFilterComposer,
          $$FlagCacheTableOrderingComposer,
          $$FlagCacheTableAnnotationComposer,
          $$FlagCacheTableCreateCompanionBuilder,
          $$FlagCacheTableUpdateCompanionBuilder,
          (
            FlagCacheRow,
            BaseReferences<_$AppDatabase, $FlagCacheTable, FlagCacheRow>,
          ),
          FlagCacheRow,
          PrefetchHooks Function()
        > {
  $$FlagCacheTableTableManager(_$AppDatabase db, $FlagCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FlagCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FlagCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FlagCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<FlagKind> kind = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<bool?> enabled = const Value.absent(),
                Value<int?> minSupportedBuild = const Value.absent(),
                Value<int?> latestBuild = const Value.absent(),
                Value<String?> message = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FlagCacheCompanion(
                kind: kind,
                key: key,
                enabled: enabled,
                minSupportedBuild: minSupportedBuild,
                latestBuild: latestBuild,
                message: message,
                updatedAt: updatedAt,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required FlagKind kind,
                required String key,
                Value<bool?> enabled = const Value.absent(),
                Value<int?> minSupportedBuild = const Value.absent(),
                Value<int?> latestBuild = const Value.absent(),
                Value<String?> message = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => FlagCacheCompanion.insert(
                kind: kind,
                key: key,
                enabled: enabled,
                minSupportedBuild: minSupportedBuild,
                latestBuild: latestBuild,
                message: message,
                updatedAt: updatedAt,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FlagCacheTable, FlagCacheRow>(table),
                  BaseReferences<_$AppDatabase, $FlagCacheTable, FlagCacheRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FlagCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FlagCacheTable,
      FlagCacheRow,
      $$FlagCacheTableFilterComposer,
      $$FlagCacheTableOrderingComposer,
      $$FlagCacheTableAnnotationComposer,
      $$FlagCacheTableCreateCompanionBuilder,
      $$FlagCacheTableUpdateCompanionBuilder,
      (
        FlagCacheRow,
        BaseReferences<_$AppDatabase, $FlagCacheTable, FlagCacheRow>,
      ),
      FlagCacheRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalSetVersionsTableTableManager get localSetVersions =>
      $$LocalSetVersionsTableTableManager(_db, _db.localSetVersions);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$SyncStateTableTableManager get syncState =>
      $$SyncStateTableTableManager(_db, _db.syncState);
  $$ExerciseCacheTableTableManager get exerciseCache =>
      $$ExerciseCacheTableTableManager(_db, _db.exerciseCache);
  $$InboxTableTableManager get inbox =>
      $$InboxTableTableManager(_db, _db.inbox);
  $$FlagCacheTableTableManager get flagCache =>
      $$FlagCacheTableTableManager(_db, _db.flagCache);
}
