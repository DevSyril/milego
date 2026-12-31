// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $MovementsTable extends Movements
    with TableInfo<$MovementsTable, MovementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromKindMeta = const VerificationMeta(
    'fromKind',
  );
  @override
  late final GeneratedColumn<String> fromKind = GeneratedColumn<String>(
    'from_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fromIdMeta = const VerificationMeta('fromId');
  @override
  late final GeneratedColumn<String> fromId = GeneratedColumn<String>(
    'from_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toKindMeta = const VerificationMeta('toKind');
  @override
  late final GeneratedColumn<String> toKind = GeneratedColumn<String>(
    'to_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toIdMeta = const VerificationMeta('toId');
  @override
  late final GeneratedColumn<String> toId = GeneratedColumn<String>(
    'to_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fundsFromMeta = const VerificationMeta(
    'fundsFrom',
  );
  @override
  late final GeneratedColumn<String> fundsFrom = GeneratedColumn<String>(
    'funds_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isRepaymentMeta = const VerificationMeta(
    'isRepayment',
  );
  @override
  late final GeneratedColumn<bool> isRepayment = GeneratedColumn<bool>(
    'is_repayment',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_repayment" IN (0, 1))',
    ),
  );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    id,
    kind,
    date,
    amount,
    fromKind,
    fromId,
    toKind,
    toId,
    note,
    fundsFrom,
    isRepayment,
    operationId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<MovementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('from_kind')) {
      context.handle(
        _fromKindMeta,
        fromKind.isAcceptableOrUnknown(data['from_kind']!, _fromKindMeta),
      );
    }
    if (data.containsKey('from_id')) {
      context.handle(
        _fromIdMeta,
        fromId.isAcceptableOrUnknown(data['from_id']!, _fromIdMeta),
      );
    }
    if (data.containsKey('to_kind')) {
      context.handle(
        _toKindMeta,
        toKind.isAcceptableOrUnknown(data['to_kind']!, _toKindMeta),
      );
    }
    if (data.containsKey('to_id')) {
      context.handle(
        _toIdMeta,
        toId.isAcceptableOrUnknown(data['to_id']!, _toIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('funds_from')) {
      context.handle(
        _fundsFromMeta,
        fundsFrom.isAcceptableOrUnknown(data['funds_from']!, _fundsFromMeta),
      );
    }
    if (data.containsKey('is_repayment')) {
      context.handle(
        _isRepaymentMeta,
        isRepayment.isAcceptableOrUnknown(
          data['is_repayment']!,
          _isRepaymentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isRepaymentMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  MovementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MovementRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      fromKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_kind'],
      ),
      fromId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_id'],
      ),
      toKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_kind'],
      ),
      toId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      fundsFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}funds_from'],
      ),
      isRepayment: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_repayment'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
    );
  }

  @override
  $MovementsTable createAlias(String alias) {
    return $MovementsTable(attachedDatabase, alias);
  }
}

class MovementRow extends DataClass implements Insertable<MovementRow> {
  final int seq;
  final String id;
  final String kind;
  final String date;
  final int amount;
  final String? fromKind;
  final String? fromId;
  final String? toKind;
  final String? toId;
  final String? note;
  final String? fundsFrom;
  final bool isRepayment;
  final String operationId;
  const MovementRow({
    required this.seq,
    required this.id,
    required this.kind,
    required this.date,
    required this.amount,
    this.fromKind,
    this.fromId,
    this.toKind,
    this.toId,
    this.note,
    this.fundsFrom,
    required this.isRepayment,
    required this.operationId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['date'] = Variable<String>(date);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || fromKind != null) {
      map['from_kind'] = Variable<String>(fromKind);
    }
    if (!nullToAbsent || fromId != null) {
      map['from_id'] = Variable<String>(fromId);
    }
    if (!nullToAbsent || toKind != null) {
      map['to_kind'] = Variable<String>(toKind);
    }
    if (!nullToAbsent || toId != null) {
      map['to_id'] = Variable<String>(toId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || fundsFrom != null) {
      map['funds_from'] = Variable<String>(fundsFrom);
    }
    map['is_repayment'] = Variable<bool>(isRepayment);
    map['operation_id'] = Variable<String>(operationId);
    return map;
  }

  MovementsCompanion toCompanion(bool nullToAbsent) {
    return MovementsCompanion(
      seq: Value(seq),
      id: Value(id),
      kind: Value(kind),
      date: Value(date),
      amount: Value(amount),
      fromKind: fromKind == null && nullToAbsent
          ? const Value.absent()
          : Value(fromKind),
      fromId: fromId == null && nullToAbsent
          ? const Value.absent()
          : Value(fromId),
      toKind: toKind == null && nullToAbsent
          ? const Value.absent()
          : Value(toKind),
      toId: toId == null && nullToAbsent ? const Value.absent() : Value(toId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      fundsFrom: fundsFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(fundsFrom),
      isRepayment: Value(isRepayment),
      operationId: Value(operationId),
    );
  }

  factory MovementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MovementRow(
      seq: serializer.fromJson<int>(json['seq']),
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      date: serializer.fromJson<String>(json['date']),
      amount: serializer.fromJson<int>(json['amount']),
      fromKind: serializer.fromJson<String?>(json['fromKind']),
      fromId: serializer.fromJson<String?>(json['fromId']),
      toKind: serializer.fromJson<String?>(json['toKind']),
      toId: serializer.fromJson<String?>(json['toId']),
      note: serializer.fromJson<String?>(json['note']),
      fundsFrom: serializer.fromJson<String?>(json['fundsFrom']),
      isRepayment: serializer.fromJson<bool>(json['isRepayment']),
      operationId: serializer.fromJson<String>(json['operationId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'date': serializer.toJson<String>(date),
      'amount': serializer.toJson<int>(amount),
      'fromKind': serializer.toJson<String?>(fromKind),
      'fromId': serializer.toJson<String?>(fromId),
      'toKind': serializer.toJson<String?>(toKind),
      'toId': serializer.toJson<String?>(toId),
      'note': serializer.toJson<String?>(note),
      'fundsFrom': serializer.toJson<String?>(fundsFrom),
      'isRepayment': serializer.toJson<bool>(isRepayment),
      'operationId': serializer.toJson<String>(operationId),
    };
  }

  MovementRow copyWith({
    int? seq,
    String? id,
    String? kind,
    String? date,
    int? amount,
    Value<String?> fromKind = const Value.absent(),
    Value<String?> fromId = const Value.absent(),
    Value<String?> toKind = const Value.absent(),
    Value<String?> toId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> fundsFrom = const Value.absent(),
    bool? isRepayment,
    String? operationId,
  }) => MovementRow(
    seq: seq ?? this.seq,
    id: id ?? this.id,
    kind: kind ?? this.kind,
    date: date ?? this.date,
    amount: amount ?? this.amount,
    fromKind: fromKind.present ? fromKind.value : this.fromKind,
    fromId: fromId.present ? fromId.value : this.fromId,
    toKind: toKind.present ? toKind.value : this.toKind,
    toId: toId.present ? toId.value : this.toId,
    note: note.present ? note.value : this.note,
    fundsFrom: fundsFrom.present ? fundsFrom.value : this.fundsFrom,
    isRepayment: isRepayment ?? this.isRepayment,
    operationId: operationId ?? this.operationId,
  );
  MovementRow copyWithCompanion(MovementsCompanion data) {
    return MovementRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      date: data.date.present ? data.date.value : this.date,
      amount: data.amount.present ? data.amount.value : this.amount,
      fromKind: data.fromKind.present ? data.fromKind.value : this.fromKind,
      fromId: data.fromId.present ? data.fromId.value : this.fromId,
      toKind: data.toKind.present ? data.toKind.value : this.toKind,
      toId: data.toId.present ? data.toId.value : this.toId,
      note: data.note.present ? data.note.value : this.note,
      fundsFrom: data.fundsFrom.present ? data.fundsFrom.value : this.fundsFrom,
      isRepayment: data.isRepayment.present
          ? data.isRepayment.value
          : this.isRepayment,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MovementRow(')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('fromKind: $fromKind, ')
          ..write('fromId: $fromId, ')
          ..write('toKind: $toKind, ')
          ..write('toId: $toId, ')
          ..write('note: $note, ')
          ..write('fundsFrom: $fundsFrom, ')
          ..write('isRepayment: $isRepayment, ')
          ..write('operationId: $operationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    id,
    kind,
    date,
    amount,
    fromKind,
    fromId,
    toKind,
    toId,
    note,
    fundsFrom,
    isRepayment,
    operationId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MovementRow &&
          other.seq == this.seq &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.date == this.date &&
          other.amount == this.amount &&
          other.fromKind == this.fromKind &&
          other.fromId == this.fromId &&
          other.toKind == this.toKind &&
          other.toId == this.toId &&
          other.note == this.note &&
          other.fundsFrom == this.fundsFrom &&
          other.isRepayment == this.isRepayment &&
          other.operationId == this.operationId);
}

class MovementsCompanion extends UpdateCompanion<MovementRow> {
  final Value<int> seq;
  final Value<String> id;
  final Value<String> kind;
  final Value<String> date;
  final Value<int> amount;
  final Value<String?> fromKind;
  final Value<String?> fromId;
  final Value<String?> toKind;
  final Value<String?> toId;
  final Value<String?> note;
  final Value<String?> fundsFrom;
  final Value<bool> isRepayment;
  final Value<String> operationId;
  const MovementsCompanion({
    this.seq = const Value.absent(),
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.fromKind = const Value.absent(),
    this.fromId = const Value.absent(),
    this.toKind = const Value.absent(),
    this.toId = const Value.absent(),
    this.note = const Value.absent(),
    this.fundsFrom = const Value.absent(),
    this.isRepayment = const Value.absent(),
    this.operationId = const Value.absent(),
  });
  MovementsCompanion.insert({
    this.seq = const Value.absent(),
    required String id,
    required String kind,
    required String date,
    required int amount,
    this.fromKind = const Value.absent(),
    this.fromId = const Value.absent(),
    this.toKind = const Value.absent(),
    this.toId = const Value.absent(),
    this.note = const Value.absent(),
    this.fundsFrom = const Value.absent(),
    required bool isRepayment,
    required String operationId,
  }) : id = Value(id),
       kind = Value(kind),
       date = Value(date),
       amount = Value(amount),
       isRepayment = Value(isRepayment),
       operationId = Value(operationId);
  static Insertable<MovementRow> custom({
    Expression<int>? seq,
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? date,
    Expression<int>? amount,
    Expression<String>? fromKind,
    Expression<String>? fromId,
    Expression<String>? toKind,
    Expression<String>? toId,
    Expression<String>? note,
    Expression<String>? fundsFrom,
    Expression<bool>? isRepayment,
    Expression<String>? operationId,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (date != null) 'date': date,
      if (amount != null) 'amount': amount,
      if (fromKind != null) 'from_kind': fromKind,
      if (fromId != null) 'from_id': fromId,
      if (toKind != null) 'to_kind': toKind,
      if (toId != null) 'to_id': toId,
      if (note != null) 'note': note,
      if (fundsFrom != null) 'funds_from': fundsFrom,
      if (isRepayment != null) 'is_repayment': isRepayment,
      if (operationId != null) 'operation_id': operationId,
    });
  }

  MovementsCompanion copyWith({
    Value<int>? seq,
    Value<String>? id,
    Value<String>? kind,
    Value<String>? date,
    Value<int>? amount,
    Value<String?>? fromKind,
    Value<String?>? fromId,
    Value<String?>? toKind,
    Value<String?>? toId,
    Value<String?>? note,
    Value<String?>? fundsFrom,
    Value<bool>? isRepayment,
    Value<String>? operationId,
  }) {
    return MovementsCompanion(
      seq: seq ?? this.seq,
      id: id ?? this.id,
      kind: kind ?? this.kind,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      fromKind: fromKind ?? this.fromKind,
      fromId: fromId ?? this.fromId,
      toKind: toKind ?? this.toKind,
      toId: toId ?? this.toId,
      note: note ?? this.note,
      fundsFrom: fundsFrom ?? this.fundsFrom,
      isRepayment: isRepayment ?? this.isRepayment,
      operationId: operationId ?? this.operationId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (fromKind.present) {
      map['from_kind'] = Variable<String>(fromKind.value);
    }
    if (fromId.present) {
      map['from_id'] = Variable<String>(fromId.value);
    }
    if (toKind.present) {
      map['to_kind'] = Variable<String>(toKind.value);
    }
    if (toId.present) {
      map['to_id'] = Variable<String>(toId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (fundsFrom.present) {
      map['funds_from'] = Variable<String>(fundsFrom.value);
    }
    if (isRepayment.present) {
      map['is_repayment'] = Variable<bool>(isRepayment.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovementsCompanion(')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('fromKind: $fromKind, ')
          ..write('fromId: $fromId, ')
          ..write('toKind: $toKind, ')
          ..write('toId: $toId, ')
          ..write('note: $note, ')
          ..write('fundsFrom: $fundsFrom, ')
          ..write('isRepayment: $isRepayment, ')
          ..write('operationId: $operationId')
          ..write(')'))
        .toString();
  }
}

class $EnvelopesTable extends Envelopes
    with TableInfo<$EnvelopesTable, EnvelopeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EnvelopesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdOnMeta = const VerificationMeta(
    'createdOn',
  );
  @override
  late final GeneratedColumn<String> createdOn = GeneratedColumn<String>(
    'created_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _essentialMeta = const VerificationMeta(
    'essential',
  );
  @override
  late final GeneratedColumn<bool> essential = GeneratedColumn<bool>(
    'essential',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("essential" IN (0, 1))',
    ),
  );
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<String> period = GeneratedColumn<String>(
    'period',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _leftoverMeta = const VerificationMeta(
    'leftover',
  );
  @override
  late final GeneratedColumn<String> leftover = GeneratedColumn<String>(
    'leftover',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fundingKindMeta = const VerificationMeta(
    'fundingKind',
  );
  @override
  late final GeneratedColumn<String> fundingKind = GeneratedColumn<String>(
    'funding_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fundingValueMeta = const VerificationMeta(
    'fundingValue',
  );
  @override
  late final GeneratedColumn<int> fundingValue = GeneratedColumn<int>(
    'funding_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    position,
    createdOn,
    essential,
    period,
    type,
    leftover,
    fundingKind,
    fundingValue,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'envelopes';
  @override
  VerificationContext validateIntegrity(
    Insertable<EnvelopeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('created_on')) {
      context.handle(
        _createdOnMeta,
        createdOn.isAcceptableOrUnknown(data['created_on']!, _createdOnMeta),
      );
    } else if (isInserting) {
      context.missing(_createdOnMeta);
    }
    if (data.containsKey('essential')) {
      context.handle(
        _essentialMeta,
        essential.isAcceptableOrUnknown(data['essential']!, _essentialMeta),
      );
    } else if (isInserting) {
      context.missing(_essentialMeta);
    }
    if (data.containsKey('period')) {
      context.handle(
        _periodMeta,
        period.isAcceptableOrUnknown(data['period']!, _periodMeta),
      );
    } else if (isInserting) {
      context.missing(_periodMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('leftover')) {
      context.handle(
        _leftoverMeta,
        leftover.isAcceptableOrUnknown(data['leftover']!, _leftoverMeta),
      );
    } else if (isInserting) {
      context.missing(_leftoverMeta);
    }
    if (data.containsKey('funding_kind')) {
      context.handle(
        _fundingKindMeta,
        fundingKind.isAcceptableOrUnknown(
          data['funding_kind']!,
          _fundingKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fundingKindMeta);
    }
    if (data.containsKey('funding_value')) {
      context.handle(
        _fundingValueMeta,
        fundingValue.isAcceptableOrUnknown(
          data['funding_value']!,
          _fundingValueMeta,
        ),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    } else if (isInserting) {
      context.missing(_archivedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EnvelopeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EnvelopeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      createdOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_on'],
      )!,
      essential: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}essential'],
      )!,
      period: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      leftover: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}leftover'],
      )!,
      fundingKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}funding_kind'],
      )!,
      fundingValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}funding_value'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $EnvelopesTable createAlias(String alias) {
    return $EnvelopesTable(attachedDatabase, alias);
  }
}

class EnvelopeRow extends DataClass implements Insertable<EnvelopeRow> {
  final String id;
  final String name;
  final int position;
  final String createdOn;
  final bool essential;
  final String period;
  final String type;
  final String leftover;
  final String fundingKind;
  final int? fundingValue;
  final bool archived;
  const EnvelopeRow({
    required this.id,
    required this.name,
    required this.position,
    required this.createdOn,
    required this.essential,
    required this.period,
    required this.type,
    required this.leftover,
    required this.fundingKind,
    this.fundingValue,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    map['created_on'] = Variable<String>(createdOn);
    map['essential'] = Variable<bool>(essential);
    map['period'] = Variable<String>(period);
    map['type'] = Variable<String>(type);
    map['leftover'] = Variable<String>(leftover);
    map['funding_kind'] = Variable<String>(fundingKind);
    if (!nullToAbsent || fundingValue != null) {
      map['funding_value'] = Variable<int>(fundingValue);
    }
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  EnvelopesCompanion toCompanion(bool nullToAbsent) {
    return EnvelopesCompanion(
      id: Value(id),
      name: Value(name),
      position: Value(position),
      createdOn: Value(createdOn),
      essential: Value(essential),
      period: Value(period),
      type: Value(type),
      leftover: Value(leftover),
      fundingKind: Value(fundingKind),
      fundingValue: fundingValue == null && nullToAbsent
          ? const Value.absent()
          : Value(fundingValue),
      archived: Value(archived),
    );
  }

  factory EnvelopeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EnvelopeRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
      createdOn: serializer.fromJson<String>(json['createdOn']),
      essential: serializer.fromJson<bool>(json['essential']),
      period: serializer.fromJson<String>(json['period']),
      type: serializer.fromJson<String>(json['type']),
      leftover: serializer.fromJson<String>(json['leftover']),
      fundingKind: serializer.fromJson<String>(json['fundingKind']),
      fundingValue: serializer.fromJson<int?>(json['fundingValue']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
      'createdOn': serializer.toJson<String>(createdOn),
      'essential': serializer.toJson<bool>(essential),
      'period': serializer.toJson<String>(period),
      'type': serializer.toJson<String>(type),
      'leftover': serializer.toJson<String>(leftover),
      'fundingKind': serializer.toJson<String>(fundingKind),
      'fundingValue': serializer.toJson<int?>(fundingValue),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  EnvelopeRow copyWith({
    String? id,
    String? name,
    int? position,
    String? createdOn,
    bool? essential,
    String? period,
    String? type,
    String? leftover,
    String? fundingKind,
    Value<int?> fundingValue = const Value.absent(),
    bool? archived,
  }) => EnvelopeRow(
    id: id ?? this.id,
    name: name ?? this.name,
    position: position ?? this.position,
    createdOn: createdOn ?? this.createdOn,
    essential: essential ?? this.essential,
    period: period ?? this.period,
    type: type ?? this.type,
    leftover: leftover ?? this.leftover,
    fundingKind: fundingKind ?? this.fundingKind,
    fundingValue: fundingValue.present ? fundingValue.value : this.fundingValue,
    archived: archived ?? this.archived,
  );
  EnvelopeRow copyWithCompanion(EnvelopesCompanion data) {
    return EnvelopeRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
      createdOn: data.createdOn.present ? data.createdOn.value : this.createdOn,
      essential: data.essential.present ? data.essential.value : this.essential,
      period: data.period.present ? data.period.value : this.period,
      type: data.type.present ? data.type.value : this.type,
      leftover: data.leftover.present ? data.leftover.value : this.leftover,
      fundingKind: data.fundingKind.present
          ? data.fundingKind.value
          : this.fundingKind,
      fundingValue: data.fundingValue.present
          ? data.fundingValue.value
          : this.fundingValue,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopeRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('createdOn: $createdOn, ')
          ..write('essential: $essential, ')
          ..write('period: $period, ')
          ..write('type: $type, ')
          ..write('leftover: $leftover, ')
          ..write('fundingKind: $fundingKind, ')
          ..write('fundingValue: $fundingValue, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    position,
    createdOn,
    essential,
    period,
    type,
    leftover,
    fundingKind,
    fundingValue,
    archived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EnvelopeRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.position == this.position &&
          other.createdOn == this.createdOn &&
          other.essential == this.essential &&
          other.period == this.period &&
          other.type == this.type &&
          other.leftover == this.leftover &&
          other.fundingKind == this.fundingKind &&
          other.fundingValue == this.fundingValue &&
          other.archived == this.archived);
}

class EnvelopesCompanion extends UpdateCompanion<EnvelopeRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> position;
  final Value<String> createdOn;
  final Value<bool> essential;
  final Value<String> period;
  final Value<String> type;
  final Value<String> leftover;
  final Value<String> fundingKind;
  final Value<int?> fundingValue;
  final Value<bool> archived;
  final Value<int> rowid;
  const EnvelopesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.createdOn = const Value.absent(),
    this.essential = const Value.absent(),
    this.period = const Value.absent(),
    this.type = const Value.absent(),
    this.leftover = const Value.absent(),
    this.fundingKind = const Value.absent(),
    this.fundingValue = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EnvelopesCompanion.insert({
    required String id,
    required String name,
    required int position,
    required String createdOn,
    required bool essential,
    required String period,
    required String type,
    required String leftover,
    required String fundingKind,
    this.fundingValue = const Value.absent(),
    required bool archived,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       position = Value(position),
       createdOn = Value(createdOn),
       essential = Value(essential),
       period = Value(period),
       type = Value(type),
       leftover = Value(leftover),
       fundingKind = Value(fundingKind),
       archived = Value(archived);
  static Insertable<EnvelopeRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? position,
    Expression<String>? createdOn,
    Expression<bool>? essential,
    Expression<String>? period,
    Expression<String>? type,
    Expression<String>? leftover,
    Expression<String>? fundingKind,
    Expression<int>? fundingValue,
    Expression<bool>? archived,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (createdOn != null) 'created_on': createdOn,
      if (essential != null) 'essential': essential,
      if (period != null) 'period': period,
      if (type != null) 'type': type,
      if (leftover != null) 'leftover': leftover,
      if (fundingKind != null) 'funding_kind': fundingKind,
      if (fundingValue != null) 'funding_value': fundingValue,
      if (archived != null) 'archived': archived,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EnvelopesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? position,
    Value<String>? createdOn,
    Value<bool>? essential,
    Value<String>? period,
    Value<String>? type,
    Value<String>? leftover,
    Value<String>? fundingKind,
    Value<int?>? fundingValue,
    Value<bool>? archived,
    Value<int>? rowid,
  }) {
    return EnvelopesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      createdOn: createdOn ?? this.createdOn,
      essential: essential ?? this.essential,
      period: period ?? this.period,
      type: type ?? this.type,
      leftover: leftover ?? this.leftover,
      fundingKind: fundingKind ?? this.fundingKind,
      fundingValue: fundingValue ?? this.fundingValue,
      archived: archived ?? this.archived,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (createdOn.present) {
      map['created_on'] = Variable<String>(createdOn.value);
    }
    if (essential.present) {
      map['essential'] = Variable<bool>(essential.value);
    }
    if (period.present) {
      map['period'] = Variable<String>(period.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (leftover.present) {
      map['leftover'] = Variable<String>(leftover.value);
    }
    if (fundingKind.present) {
      map['funding_kind'] = Variable<String>(fundingKind.value);
    }
    if (fundingValue.present) {
      map['funding_value'] = Variable<int>(fundingValue.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('createdOn: $createdOn, ')
          ..write('essential: $essential, ')
          ..write('period: $period, ')
          ..write('type: $type, ')
          ..write('leftover: $leftover, ')
          ..write('fundingKind: $fundingKind, ')
          ..write('fundingValue: $fundingValue, ')
          ..write('archived: $archived, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReservesTable extends Reserves
    with TableInfo<$ReservesTable, ReserveRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReservesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<String> due = GeneratedColumn<String>(
    'due',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repeatMeta = const VerificationMeta('repeat');
  @override
  late final GeneratedColumn<String> repeat = GeneratedColumn<String>(
    'repeat',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    target,
    due,
    dueDay,
    repeat,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reserves';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReserveRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('due')) {
      context.handle(
        _dueMeta,
        due.isAcceptableOrUnknown(data['due']!, _dueMeta),
      );
    } else if (isInserting) {
      context.missing(_dueMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDayMeta);
    }
    if (data.containsKey('repeat')) {
      context.handle(
        _repeatMeta,
        repeat.isAcceptableOrUnknown(data['repeat']!, _repeatMeta),
      );
    } else if (isInserting) {
      context.missing(_repeatMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    } else if (isInserting) {
      context.missing(_archivedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReserveRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReserveRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      due: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      )!,
      repeat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $ReservesTable createAlias(String alias) {
    return $ReservesTable(attachedDatabase, alias);
  }
}

class ReserveRow extends DataClass implements Insertable<ReserveRow> {
  final String id;
  final String name;
  final int target;
  final String due;
  final int dueDay;
  final String repeat;
  final bool archived;
  const ReserveRow({
    required this.id,
    required this.name,
    required this.target,
    required this.due,
    required this.dueDay,
    required this.repeat,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['target'] = Variable<int>(target);
    map['due'] = Variable<String>(due);
    map['due_day'] = Variable<int>(dueDay);
    map['repeat'] = Variable<String>(repeat);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  ReservesCompanion toCompanion(bool nullToAbsent) {
    return ReservesCompanion(
      id: Value(id),
      name: Value(name),
      target: Value(target),
      due: Value(due),
      dueDay: Value(dueDay),
      repeat: Value(repeat),
      archived: Value(archived),
    );
  }

  factory ReserveRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReserveRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      target: serializer.fromJson<int>(json['target']),
      due: serializer.fromJson<String>(json['due']),
      dueDay: serializer.fromJson<int>(json['dueDay']),
      repeat: serializer.fromJson<String>(json['repeat']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'target': serializer.toJson<int>(target),
      'due': serializer.toJson<String>(due),
      'dueDay': serializer.toJson<int>(dueDay),
      'repeat': serializer.toJson<String>(repeat),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  ReserveRow copyWith({
    String? id,
    String? name,
    int? target,
    String? due,
    int? dueDay,
    String? repeat,
    bool? archived,
  }) => ReserveRow(
    id: id ?? this.id,
    name: name ?? this.name,
    target: target ?? this.target,
    due: due ?? this.due,
    dueDay: dueDay ?? this.dueDay,
    repeat: repeat ?? this.repeat,
    archived: archived ?? this.archived,
  );
  ReserveRow copyWithCompanion(ReservesCompanion data) {
    return ReserveRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      target: data.target.present ? data.target.value : this.target,
      due: data.due.present ? data.due.value : this.due,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      repeat: data.repeat.present ? data.repeat.value : this.repeat,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReserveRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('target: $target, ')
          ..write('due: $due, ')
          ..write('dueDay: $dueDay, ')
          ..write('repeat: $repeat, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, target, due, dueDay, repeat, archived);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReserveRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.target == this.target &&
          other.due == this.due &&
          other.dueDay == this.dueDay &&
          other.repeat == this.repeat &&
          other.archived == this.archived);
}

class ReservesCompanion extends UpdateCompanion<ReserveRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> target;
  final Value<String> due;
  final Value<int> dueDay;
  final Value<String> repeat;
  final Value<bool> archived;
  final Value<int> rowid;
  const ReservesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.target = const Value.absent(),
    this.due = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.repeat = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReservesCompanion.insert({
    required String id,
    required String name,
    required int target,
    required String due,
    required int dueDay,
    required String repeat,
    required bool archived,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       target = Value(target),
       due = Value(due),
       dueDay = Value(dueDay),
       repeat = Value(repeat),
       archived = Value(archived);
  static Insertable<ReserveRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? target,
    Expression<String>? due,
    Expression<int>? dueDay,
    Expression<String>? repeat,
    Expression<bool>? archived,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (target != null) 'target': target,
      if (due != null) 'due': due,
      if (dueDay != null) 'due_day': dueDay,
      if (repeat != null) 'repeat': repeat,
      if (archived != null) 'archived': archived,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReservesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? target,
    Value<String>? due,
    Value<int>? dueDay,
    Value<String>? repeat,
    Value<bool>? archived,
    Value<int>? rowid,
  }) {
    return ReservesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      target: target ?? this.target,
      due: due ?? this.due,
      dueDay: dueDay ?? this.dueDay,
      repeat: repeat ?? this.repeat,
      archived: archived ?? this.archived,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (due.present) {
      map['due'] = Variable<String>(due.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (repeat.present) {
      map['repeat'] = Variable<String>(repeat.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReservesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('target: $target, ')
          ..write('due: $due, ')
          ..write('dueDay: $dueDay, ')
          ..write('repeat: $repeat, ')
          ..write('archived: $archived, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectsTable extends Projects
    with TableInfo<$ProjectsTable, ProjectRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedMonthlyMeta = const VerificationMeta(
    'plannedMonthly',
  );
  @override
  late final GeneratedColumn<int> plannedMonthly = GeneratedColumn<int>(
    'planned_monthly',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdOnMeta = const VerificationMeta(
    'createdOn',
  );
  @override
  late final GeneratedColumn<String> createdOn = GeneratedColumn<String>(
    'created_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resumedOnMeta = const VerificationMeta(
    'resumedOn',
  );
  @override
  late final GeneratedColumn<String> resumedOn = GeneratedColumn<String>(
    'resumed_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fundingKindMeta = const VerificationMeta(
    'fundingKind',
  );
  @override
  late final GeneratedColumn<String> fundingKind = GeneratedColumn<String>(
    'funding_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fundingValueMeta = const VerificationMeta(
    'fundingValue',
  );
  @override
  late final GeneratedColumn<int> fundingValue = GeneratedColumn<int>(
    'funding_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _deadlineMeta = const VerificationMeta(
    'deadline',
  );
  @override
  late final GeneratedColumn<String> deadline = GeneratedColumn<String>(
    'deadline',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    target,
    plannedMonthly,
    createdOn,
    resumedOn,
    status,
    fundingKind,
    fundingValue,
    description,
    deadline,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('planned_monthly')) {
      context.handle(
        _plannedMonthlyMeta,
        plannedMonthly.isAcceptableOrUnknown(
          data['planned_monthly']!,
          _plannedMonthlyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plannedMonthlyMeta);
    }
    if (data.containsKey('created_on')) {
      context.handle(
        _createdOnMeta,
        createdOn.isAcceptableOrUnknown(data['created_on']!, _createdOnMeta),
      );
    } else if (isInserting) {
      context.missing(_createdOnMeta);
    }
    if (data.containsKey('resumed_on')) {
      context.handle(
        _resumedOnMeta,
        resumedOn.isAcceptableOrUnknown(data['resumed_on']!, _resumedOnMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('funding_kind')) {
      context.handle(
        _fundingKindMeta,
        fundingKind.isAcceptableOrUnknown(
          data['funding_kind']!,
          _fundingKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fundingKindMeta);
    }
    if (data.containsKey('funding_value')) {
      context.handle(
        _fundingValueMeta,
        fundingValue.isAcceptableOrUnknown(
          data['funding_value']!,
          _fundingValueMeta,
        ),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('deadline')) {
      context.handle(
        _deadlineMeta,
        deadline.isAcceptableOrUnknown(data['deadline']!, _deadlineMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProjectRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      plannedMonthly: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_monthly'],
      )!,
      createdOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_on'],
      )!,
      resumedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resumed_on'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      fundingKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}funding_kind'],
      )!,
      fundingValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}funding_value'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      deadline: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deadline'],
      ),
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }
}

class ProjectRow extends DataClass implements Insertable<ProjectRow> {
  final String id;
  final String name;
  final int target;
  final int plannedMonthly;
  final String createdOn;
  final String? resumedOn;
  final String status;
  final String fundingKind;
  final int? fundingValue;
  final String description;
  final String? deadline;
  const ProjectRow({
    required this.id,
    required this.name,
    required this.target,
    required this.plannedMonthly,
    required this.createdOn,
    this.resumedOn,
    required this.status,
    required this.fundingKind,
    this.fundingValue,
    required this.description,
    this.deadline,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['target'] = Variable<int>(target);
    map['planned_monthly'] = Variable<int>(plannedMonthly);
    map['created_on'] = Variable<String>(createdOn);
    if (!nullToAbsent || resumedOn != null) {
      map['resumed_on'] = Variable<String>(resumedOn);
    }
    map['status'] = Variable<String>(status);
    map['funding_kind'] = Variable<String>(fundingKind);
    if (!nullToAbsent || fundingValue != null) {
      map['funding_value'] = Variable<int>(fundingValue);
    }
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || deadline != null) {
      map['deadline'] = Variable<String>(deadline);
    }
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      id: Value(id),
      name: Value(name),
      target: Value(target),
      plannedMonthly: Value(plannedMonthly),
      createdOn: Value(createdOn),
      resumedOn: resumedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(resumedOn),
      status: Value(status),
      fundingKind: Value(fundingKind),
      fundingValue: fundingValue == null && nullToAbsent
          ? const Value.absent()
          : Value(fundingValue),
      description: Value(description),
      deadline: deadline == null && nullToAbsent
          ? const Value.absent()
          : Value(deadline),
    );
  }

  factory ProjectRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      target: serializer.fromJson<int>(json['target']),
      plannedMonthly: serializer.fromJson<int>(json['plannedMonthly']),
      createdOn: serializer.fromJson<String>(json['createdOn']),
      resumedOn: serializer.fromJson<String?>(json['resumedOn']),
      status: serializer.fromJson<String>(json['status']),
      fundingKind: serializer.fromJson<String>(json['fundingKind']),
      fundingValue: serializer.fromJson<int?>(json['fundingValue']),
      description: serializer.fromJson<String>(json['description']),
      deadline: serializer.fromJson<String?>(json['deadline']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'target': serializer.toJson<int>(target),
      'plannedMonthly': serializer.toJson<int>(plannedMonthly),
      'createdOn': serializer.toJson<String>(createdOn),
      'resumedOn': serializer.toJson<String?>(resumedOn),
      'status': serializer.toJson<String>(status),
      'fundingKind': serializer.toJson<String>(fundingKind),
      'fundingValue': serializer.toJson<int?>(fundingValue),
      'description': serializer.toJson<String>(description),
      'deadline': serializer.toJson<String?>(deadline),
    };
  }

  ProjectRow copyWith({
    String? id,
    String? name,
    int? target,
    int? plannedMonthly,
    String? createdOn,
    Value<String?> resumedOn = const Value.absent(),
    String? status,
    String? fundingKind,
    Value<int?> fundingValue = const Value.absent(),
    String? description,
    Value<String?> deadline = const Value.absent(),
  }) => ProjectRow(
    id: id ?? this.id,
    name: name ?? this.name,
    target: target ?? this.target,
    plannedMonthly: plannedMonthly ?? this.plannedMonthly,
    createdOn: createdOn ?? this.createdOn,
    resumedOn: resumedOn.present ? resumedOn.value : this.resumedOn,
    status: status ?? this.status,
    fundingKind: fundingKind ?? this.fundingKind,
    fundingValue: fundingValue.present ? fundingValue.value : this.fundingValue,
    description: description ?? this.description,
    deadline: deadline.present ? deadline.value : this.deadline,
  );
  ProjectRow copyWithCompanion(ProjectsCompanion data) {
    return ProjectRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      target: data.target.present ? data.target.value : this.target,
      plannedMonthly: data.plannedMonthly.present
          ? data.plannedMonthly.value
          : this.plannedMonthly,
      createdOn: data.createdOn.present ? data.createdOn.value : this.createdOn,
      resumedOn: data.resumedOn.present ? data.resumedOn.value : this.resumedOn,
      status: data.status.present ? data.status.value : this.status,
      fundingKind: data.fundingKind.present
          ? data.fundingKind.value
          : this.fundingKind,
      fundingValue: data.fundingValue.present
          ? data.fundingValue.value
          : this.fundingValue,
      description: data.description.present
          ? data.description.value
          : this.description,
      deadline: data.deadline.present ? data.deadline.value : this.deadline,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('target: $target, ')
          ..write('plannedMonthly: $plannedMonthly, ')
          ..write('createdOn: $createdOn, ')
          ..write('resumedOn: $resumedOn, ')
          ..write('status: $status, ')
          ..write('fundingKind: $fundingKind, ')
          ..write('fundingValue: $fundingValue, ')
          ..write('description: $description, ')
          ..write('deadline: $deadline')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    target,
    plannedMonthly,
    createdOn,
    resumedOn,
    status,
    fundingKind,
    fundingValue,
    description,
    deadline,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.target == this.target &&
          other.plannedMonthly == this.plannedMonthly &&
          other.createdOn == this.createdOn &&
          other.resumedOn == this.resumedOn &&
          other.status == this.status &&
          other.fundingKind == this.fundingKind &&
          other.fundingValue == this.fundingValue &&
          other.description == this.description &&
          other.deadline == this.deadline);
}

class ProjectsCompanion extends UpdateCompanion<ProjectRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> target;
  final Value<int> plannedMonthly;
  final Value<String> createdOn;
  final Value<String?> resumedOn;
  final Value<String> status;
  final Value<String> fundingKind;
  final Value<int?> fundingValue;
  final Value<String> description;
  final Value<String?> deadline;
  final Value<int> rowid;
  const ProjectsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.target = const Value.absent(),
    this.plannedMonthly = const Value.absent(),
    this.createdOn = const Value.absent(),
    this.resumedOn = const Value.absent(),
    this.status = const Value.absent(),
    this.fundingKind = const Value.absent(),
    this.fundingValue = const Value.absent(),
    this.description = const Value.absent(),
    this.deadline = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectsCompanion.insert({
    required String id,
    required String name,
    required int target,
    required int plannedMonthly,
    required String createdOn,
    this.resumedOn = const Value.absent(),
    required String status,
    required String fundingKind,
    this.fundingValue = const Value.absent(),
    this.description = const Value.absent(),
    this.deadline = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       target = Value(target),
       plannedMonthly = Value(plannedMonthly),
       createdOn = Value(createdOn),
       status = Value(status),
       fundingKind = Value(fundingKind);
  static Insertable<ProjectRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? target,
    Expression<int>? plannedMonthly,
    Expression<String>? createdOn,
    Expression<String>? resumedOn,
    Expression<String>? status,
    Expression<String>? fundingKind,
    Expression<int>? fundingValue,
    Expression<String>? description,
    Expression<String>? deadline,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (target != null) 'target': target,
      if (plannedMonthly != null) 'planned_monthly': plannedMonthly,
      if (createdOn != null) 'created_on': createdOn,
      if (resumedOn != null) 'resumed_on': resumedOn,
      if (status != null) 'status': status,
      if (fundingKind != null) 'funding_kind': fundingKind,
      if (fundingValue != null) 'funding_value': fundingValue,
      if (description != null) 'description': description,
      if (deadline != null) 'deadline': deadline,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? target,
    Value<int>? plannedMonthly,
    Value<String>? createdOn,
    Value<String?>? resumedOn,
    Value<String>? status,
    Value<String>? fundingKind,
    Value<int?>? fundingValue,
    Value<String>? description,
    Value<String?>? deadline,
    Value<int>? rowid,
  }) {
    return ProjectsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      target: target ?? this.target,
      plannedMonthly: plannedMonthly ?? this.plannedMonthly,
      createdOn: createdOn ?? this.createdOn,
      resumedOn: resumedOn ?? this.resumedOn,
      status: status ?? this.status,
      fundingKind: fundingKind ?? this.fundingKind,
      fundingValue: fundingValue ?? this.fundingValue,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (plannedMonthly.present) {
      map['planned_monthly'] = Variable<int>(plannedMonthly.value);
    }
    if (createdOn.present) {
      map['created_on'] = Variable<String>(createdOn.value);
    }
    if (resumedOn.present) {
      map['resumed_on'] = Variable<String>(resumedOn.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (fundingKind.present) {
      map['funding_kind'] = Variable<String>(fundingKind.value);
    }
    if (fundingValue.present) {
      map['funding_value'] = Variable<int>(fundingValue.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (deadline.present) {
      map['deadline'] = Variable<String>(deadline.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('target: $target, ')
          ..write('plannedMonthly: $plannedMonthly, ')
          ..write('createdOn: $createdOn, ')
          ..write('resumedOn: $resumedOn, ')
          ..write('status: $status, ')
          ..write('fundingKind: $fundingKind, ')
          ..write('fundingValue: $fundingValue, ')
          ..write('description: $description, ')
          ..write('deadline: $deadline, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MilestonesTable extends Milestones
    with TableInfo<$MilestonesTable, MilestoneRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MilestonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [projectId, position, name, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'milestones';
  @override
  VerificationContext validateIntegrity(
    Insertable<MilestoneRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {projectId, position};
  @override
  MilestoneRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MilestoneRow(
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $MilestonesTable createAlias(String alias) {
    return $MilestonesTable(attachedDatabase, alias);
  }
}

class MilestoneRow extends DataClass implements Insertable<MilestoneRow> {
  final String projectId;
  final int position;
  final String name;
  final int amount;
  const MilestoneRow({
    required this.projectId,
    required this.position,
    required this.name,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project_id'] = Variable<String>(projectId);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  MilestonesCompanion toCompanion(bool nullToAbsent) {
    return MilestonesCompanion(
      projectId: Value(projectId),
      position: Value(position),
      name: Value(name),
      amount: Value(amount),
    );
  }

  factory MilestoneRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MilestoneRow(
      projectId: serializer.fromJson<String>(json['projectId']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'projectId': serializer.toJson<String>(projectId),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<int>(amount),
    };
  }

  MilestoneRow copyWith({
    String? projectId,
    int? position,
    String? name,
    int? amount,
  }) => MilestoneRow(
    projectId: projectId ?? this.projectId,
    position: position ?? this.position,
    name: name ?? this.name,
    amount: amount ?? this.amount,
  );
  MilestoneRow copyWithCompanion(MilestonesCompanion data) {
    return MilestoneRow(
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MilestoneRow(')
          ..write('projectId: $projectId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(projectId, position, name, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MilestoneRow &&
          other.projectId == this.projectId &&
          other.position == this.position &&
          other.name == this.name &&
          other.amount == this.amount);
}

class MilestonesCompanion extends UpdateCompanion<MilestoneRow> {
  final Value<String> projectId;
  final Value<int> position;
  final Value<String> name;
  final Value<int> amount;
  final Value<int> rowid;
  const MilestonesCompanion({
    this.projectId = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MilestonesCompanion.insert({
    required String projectId,
    required int position,
    required String name,
    required int amount,
    this.rowid = const Value.absent(),
  }) : projectId = Value(projectId),
       position = Value(position),
       name = Value(name),
       amount = Value(amount);
  static Insertable<MilestoneRow> custom({
    Expression<String>? projectId,
    Expression<int>? position,
    Expression<String>? name,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (projectId != null) 'project_id': projectId,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MilestonesCompanion copyWith({
    Value<String>? projectId,
    Value<int>? position,
    Value<String>? name,
    Value<int>? amount,
    Value<int>? rowid,
  }) {
    return MilestonesCompanion(
      projectId: projectId ?? this.projectId,
      position: position ?? this.position,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MilestonesCompanion(')
          ..write('projectId: $projectId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChallengesTable extends Challenges
    with TableInfo<$ChallengesTable, ChallengeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChallengesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _envelopeIdMeta = const VerificationMeta(
    'envelopeId',
  );
  @override
  late final GeneratedColumn<String> envelopeId = GeneratedColumn<String>(
    'envelope_id',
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
  static const VerificationMeta _weekEndMeta = const VerificationMeta(
    'weekEnd',
  );
  @override
  late final GeneratedColumn<String> weekEnd = GeneratedColumn<String>(
    'week_end',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<int> reference = GeneratedColumn<int>(
    'reference',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    envelopeId,
    weekStart,
    weekEnd,
    reference,
    target,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'challenges';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChallengeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('envelope_id')) {
      context.handle(
        _envelopeIdMeta,
        envelopeId.isAcceptableOrUnknown(data['envelope_id']!, _envelopeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_envelopeIdMeta);
    }
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    } else if (isInserting) {
      context.missing(_weekStartMeta);
    }
    if (data.containsKey('week_end')) {
      context.handle(
        _weekEndMeta,
        weekEnd.isAcceptableOrUnknown(data['week_end']!, _weekEndMeta),
      );
    } else if (isInserting) {
      context.missing(_weekEndMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    } else if (isInserting) {
      context.missing(_referenceMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {envelopeId, weekStart};
  @override
  ChallengeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChallengeRow(
      envelopeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}envelope_id'],
      )!,
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_start'],
      )!,
      weekEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_end'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reference'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
    );
  }

  @override
  $ChallengesTable createAlias(String alias) {
    return $ChallengesTable(attachedDatabase, alias);
  }
}

class ChallengeRow extends DataClass implements Insertable<ChallengeRow> {
  final String envelopeId;
  final String weekStart;
  final String weekEnd;
  final int reference;
  final int target;
  final String state;
  const ChallengeRow({
    required this.envelopeId,
    required this.weekStart,
    required this.weekEnd,
    required this.reference,
    required this.target,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['envelope_id'] = Variable<String>(envelopeId);
    map['week_start'] = Variable<String>(weekStart);
    map['week_end'] = Variable<String>(weekEnd);
    map['reference'] = Variable<int>(reference);
    map['target'] = Variable<int>(target);
    map['state'] = Variable<String>(state);
    return map;
  }

  ChallengesCompanion toCompanion(bool nullToAbsent) {
    return ChallengesCompanion(
      envelopeId: Value(envelopeId),
      weekStart: Value(weekStart),
      weekEnd: Value(weekEnd),
      reference: Value(reference),
      target: Value(target),
      state: Value(state),
    );
  }

  factory ChallengeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChallengeRow(
      envelopeId: serializer.fromJson<String>(json['envelopeId']),
      weekStart: serializer.fromJson<String>(json['weekStart']),
      weekEnd: serializer.fromJson<String>(json['weekEnd']),
      reference: serializer.fromJson<int>(json['reference']),
      target: serializer.fromJson<int>(json['target']),
      state: serializer.fromJson<String>(json['state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'envelopeId': serializer.toJson<String>(envelopeId),
      'weekStart': serializer.toJson<String>(weekStart),
      'weekEnd': serializer.toJson<String>(weekEnd),
      'reference': serializer.toJson<int>(reference),
      'target': serializer.toJson<int>(target),
      'state': serializer.toJson<String>(state),
    };
  }

  ChallengeRow copyWith({
    String? envelopeId,
    String? weekStart,
    String? weekEnd,
    int? reference,
    int? target,
    String? state,
  }) => ChallengeRow(
    envelopeId: envelopeId ?? this.envelopeId,
    weekStart: weekStart ?? this.weekStart,
    weekEnd: weekEnd ?? this.weekEnd,
    reference: reference ?? this.reference,
    target: target ?? this.target,
    state: state ?? this.state,
  );
  ChallengeRow copyWithCompanion(ChallengesCompanion data) {
    return ChallengeRow(
      envelopeId: data.envelopeId.present
          ? data.envelopeId.value
          : this.envelopeId,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      weekEnd: data.weekEnd.present ? data.weekEnd.value : this.weekEnd,
      reference: data.reference.present ? data.reference.value : this.reference,
      target: data.target.present ? data.target.value : this.target,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChallengeRow(')
          ..write('envelopeId: $envelopeId, ')
          ..write('weekStart: $weekStart, ')
          ..write('weekEnd: $weekEnd, ')
          ..write('reference: $reference, ')
          ..write('target: $target, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(envelopeId, weekStart, weekEnd, reference, target, state);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChallengeRow &&
          other.envelopeId == this.envelopeId &&
          other.weekStart == this.weekStart &&
          other.weekEnd == this.weekEnd &&
          other.reference == this.reference &&
          other.target == this.target &&
          other.state == this.state);
}

class ChallengesCompanion extends UpdateCompanion<ChallengeRow> {
  final Value<String> envelopeId;
  final Value<String> weekStart;
  final Value<String> weekEnd;
  final Value<int> reference;
  final Value<int> target;
  final Value<String> state;
  final Value<int> rowid;
  const ChallengesCompanion({
    this.envelopeId = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.weekEnd = const Value.absent(),
    this.reference = const Value.absent(),
    this.target = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChallengesCompanion.insert({
    required String envelopeId,
    required String weekStart,
    required String weekEnd,
    required int reference,
    required int target,
    required String state,
    this.rowid = const Value.absent(),
  }) : envelopeId = Value(envelopeId),
       weekStart = Value(weekStart),
       weekEnd = Value(weekEnd),
       reference = Value(reference),
       target = Value(target),
       state = Value(state);
  static Insertable<ChallengeRow> custom({
    Expression<String>? envelopeId,
    Expression<String>? weekStart,
    Expression<String>? weekEnd,
    Expression<int>? reference,
    Expression<int>? target,
    Expression<String>? state,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (envelopeId != null) 'envelope_id': envelopeId,
      if (weekStart != null) 'week_start': weekStart,
      if (weekEnd != null) 'week_end': weekEnd,
      if (reference != null) 'reference': reference,
      if (target != null) 'target': target,
      if (state != null) 'state': state,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChallengesCompanion copyWith({
    Value<String>? envelopeId,
    Value<String>? weekStart,
    Value<String>? weekEnd,
    Value<int>? reference,
    Value<int>? target,
    Value<String>? state,
    Value<int>? rowid,
  }) {
    return ChallengesCompanion(
      envelopeId: envelopeId ?? this.envelopeId,
      weekStart: weekStart ?? this.weekStart,
      weekEnd: weekEnd ?? this.weekEnd,
      reference: reference ?? this.reference,
      target: target ?? this.target,
      state: state ?? this.state,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (envelopeId.present) {
      map['envelope_id'] = Variable<String>(envelopeId.value);
    }
    if (weekStart.present) {
      map['week_start'] = Variable<String>(weekStart.value);
    }
    if (weekEnd.present) {
      map['week_end'] = Variable<String>(weekEnd.value);
    }
    if (reference.present) {
      map['reference'] = Variable<int>(reference.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChallengesCompanion(')
          ..write('envelopeId: $envelopeId, ')
          ..write('weekStart: $weekStart, ')
          ..write('weekEnd: $weekEnd, ')
          ..write('reference: $reference, ')
          ..write('target: $target, ')
          ..write('state: $state, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AdviceRefusalsTable extends AdviceRefusals
    with TableInfo<$AdviceRefusalsTable, AdviceRefusalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdviceRefusalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refusedOnMeta = const VerificationMeta(
    'refusedOn',
  );
  @override
  late final GeneratedColumn<String> refusedOn = GeneratedColumn<String>(
    'refused_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, refusedOn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'advice_refusals';
  @override
  VerificationContext validateIntegrity(
    Insertable<AdviceRefusalRow> instance, {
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
    if (data.containsKey('refused_on')) {
      context.handle(
        _refusedOnMeta,
        refusedOn.isAcceptableOrUnknown(data['refused_on']!, _refusedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_refusedOnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AdviceRefusalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdviceRefusalRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      refusedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}refused_on'],
      )!,
    );
  }

  @override
  $AdviceRefusalsTable createAlias(String alias) {
    return $AdviceRefusalsTable(attachedDatabase, alias);
  }
}

class AdviceRefusalRow extends DataClass
    implements Insertable<AdviceRefusalRow> {
  final String key;
  final String refusedOn;
  const AdviceRefusalRow({required this.key, required this.refusedOn});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['refused_on'] = Variable<String>(refusedOn);
    return map;
  }

  AdviceRefusalsCompanion toCompanion(bool nullToAbsent) {
    return AdviceRefusalsCompanion(
      key: Value(key),
      refusedOn: Value(refusedOn),
    );
  }

  factory AdviceRefusalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdviceRefusalRow(
      key: serializer.fromJson<String>(json['key']),
      refusedOn: serializer.fromJson<String>(json['refusedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'refusedOn': serializer.toJson<String>(refusedOn),
    };
  }

  AdviceRefusalRow copyWith({String? key, String? refusedOn}) =>
      AdviceRefusalRow(
        key: key ?? this.key,
        refusedOn: refusedOn ?? this.refusedOn,
      );
  AdviceRefusalRow copyWithCompanion(AdviceRefusalsCompanion data) {
    return AdviceRefusalRow(
      key: data.key.present ? data.key.value : this.key,
      refusedOn: data.refusedOn.present ? data.refusedOn.value : this.refusedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdviceRefusalRow(')
          ..write('key: $key, ')
          ..write('refusedOn: $refusedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, refusedOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdviceRefusalRow &&
          other.key == this.key &&
          other.refusedOn == this.refusedOn);
}

class AdviceRefusalsCompanion extends UpdateCompanion<AdviceRefusalRow> {
  final Value<String> key;
  final Value<String> refusedOn;
  final Value<int> rowid;
  const AdviceRefusalsCompanion({
    this.key = const Value.absent(),
    this.refusedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdviceRefusalsCompanion.insert({
    required String key,
    required String refusedOn,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       refusedOn = Value(refusedOn);
  static Insertable<AdviceRefusalRow> custom({
    Expression<String>? key,
    Expression<String>? refusedOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (refusedOn != null) 'refused_on': refusedOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdviceRefusalsCompanion copyWith({
    Value<String>? key,
    Value<String>? refusedOn,
    Value<int>? rowid,
  }) {
    return AdviceRefusalsCompanion(
      key: key ?? this.key,
      refusedOn: refusedOn ?? this.refusedOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (refusedOn.present) {
      map['refused_on'] = Variable<String>(refusedOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdviceRefusalsCompanion(')
          ..write('key: $key, ')
          ..write('refusedOn: $refusedOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDayMeta = const VerificationMeta(
    'startDay',
  );
  @override
  late final GeneratedColumn<int> startDay = GeneratedColumn<int>(
    'start_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _closedThroughMeta = const VerificationMeta(
    'closedThrough',
  );
  @override
  late final GeneratedColumn<String> closedThrough = GeneratedColumn<String>(
    'closed_through',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shownOnMeta = const VerificationMeta(
    'shownOn',
  );
  @override
  late final GeneratedColumn<String> shownOn = GeneratedColumn<String>(
    'shown_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shownRuleMeta = const VerificationMeta(
    'shownRule',
  );
  @override
  late final GeneratedColumn<String> shownRule = GeneratedColumn<String>(
    'shown_rule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shownTargetMeta = const VerificationMeta(
    'shownTarget',
  );
  @override
  late final GeneratedColumn<String> shownTarget = GeneratedColumn<String>(
    'shown_target',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shownAmountMeta = const VerificationMeta(
    'shownAmount',
  );
  @override
  late final GeneratedColumn<int> shownAmount = GeneratedColumn<int>(
    'shown_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reconciledOnMeta = const VerificationMeta(
    'reconciledOn',
  );
  @override
  late final GeneratedColumn<String> reconciledOn = GeneratedColumn<String>(
    'reconciled_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isLockedMeta = const VerificationMeta(
    'isLocked',
  );
  @override
  late final GeneratedColumn<bool> isLocked = GeneratedColumn<bool>(
    'is_locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hidesAmountsMeta = const VerificationMeta(
    'hidesAmounts',
  );
  @override
  late final GeneratedColumn<bool> hidesAmounts = GeneratedColumn<bool>(
    'hides_amounts',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hides_amounts" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _exportedOnMeta = const VerificationMeta(
    'exportedOn',
  );
  @override
  late final GeneratedColumn<String> exportedOn = GeneratedColumn<String>(
    'exported_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backupLaterOnMeta = const VerificationMeta(
    'backupLaterOn',
  );
  @override
  late final GeneratedColumn<String> backupLaterOn = GeneratedColumn<String>(
    'backup_later_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mainProjectIdMeta = const VerificationMeta(
    'mainProjectId',
  );
  @override
  late final GeneratedColumn<String> mainProjectId = GeneratedColumn<String>(
    'main_project_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startDay,
    closedThrough,
    shownOn,
    shownRule,
    shownTarget,
    shownAmount,
    reconciledOn,
    isLocked,
    hidesAmounts,
    exportedOn,
    backupLaterOn,
    mainProjectId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('start_day')) {
      context.handle(
        _startDayMeta,
        startDay.isAcceptableOrUnknown(data['start_day']!, _startDayMeta),
      );
    } else if (isInserting) {
      context.missing(_startDayMeta);
    }
    if (data.containsKey('closed_through')) {
      context.handle(
        _closedThroughMeta,
        closedThrough.isAcceptableOrUnknown(
          data['closed_through']!,
          _closedThroughMeta,
        ),
      );
    }
    if (data.containsKey('shown_on')) {
      context.handle(
        _shownOnMeta,
        shownOn.isAcceptableOrUnknown(data['shown_on']!, _shownOnMeta),
      );
    }
    if (data.containsKey('shown_rule')) {
      context.handle(
        _shownRuleMeta,
        shownRule.isAcceptableOrUnknown(data['shown_rule']!, _shownRuleMeta),
      );
    }
    if (data.containsKey('shown_target')) {
      context.handle(
        _shownTargetMeta,
        shownTarget.isAcceptableOrUnknown(
          data['shown_target']!,
          _shownTargetMeta,
        ),
      );
    }
    if (data.containsKey('shown_amount')) {
      context.handle(
        _shownAmountMeta,
        shownAmount.isAcceptableOrUnknown(
          data['shown_amount']!,
          _shownAmountMeta,
        ),
      );
    }
    if (data.containsKey('reconciled_on')) {
      context.handle(
        _reconciledOnMeta,
        reconciledOn.isAcceptableOrUnknown(
          data['reconciled_on']!,
          _reconciledOnMeta,
        ),
      );
    }
    if (data.containsKey('is_locked')) {
      context.handle(
        _isLockedMeta,
        isLocked.isAcceptableOrUnknown(data['is_locked']!, _isLockedMeta),
      );
    }
    if (data.containsKey('hides_amounts')) {
      context.handle(
        _hidesAmountsMeta,
        hidesAmounts.isAcceptableOrUnknown(
          data['hides_amounts']!,
          _hidesAmountsMeta,
        ),
      );
    }
    if (data.containsKey('exported_on')) {
      context.handle(
        _exportedOnMeta,
        exportedOn.isAcceptableOrUnknown(data['exported_on']!, _exportedOnMeta),
      );
    }
    if (data.containsKey('backup_later_on')) {
      context.handle(
        _backupLaterOnMeta,
        backupLaterOn.isAcceptableOrUnknown(
          data['backup_later_on']!,
          _backupLaterOnMeta,
        ),
      );
    }
    if (data.containsKey('main_project_id')) {
      context.handle(
        _mainProjectIdMeta,
        mainProjectId.isAcceptableOrUnknown(
          data['main_project_id']!,
          _mainProjectIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_day'],
      )!,
      closedThrough: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closed_through'],
      ),
      shownOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shown_on'],
      ),
      shownRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shown_rule'],
      ),
      shownTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shown_target'],
      ),
      shownAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shown_amount'],
      ),
      reconciledOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reconciled_on'],
      ),
      isLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_locked'],
      )!,
      hidesAmounts: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hides_amounts'],
      )!,
      exportedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exported_on'],
      ),
      backupLaterOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}backup_later_on'],
      ),
      mainProjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}main_project_id'],
      ),
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final int id;
  final int startDay;
  final String? closedThrough;
  final String? shownOn;
  final String? shownRule;
  final String? shownTarget;
  final int? shownAmount;
  final String? reconciledOn;
  final bool isLocked;
  final bool hidesAmounts;
  final String? exportedOn;
  final String? backupLaterOn;
  final String? mainProjectId;
  const SettingsRow({
    required this.id,
    required this.startDay,
    this.closedThrough,
    this.shownOn,
    this.shownRule,
    this.shownTarget,
    this.shownAmount,
    this.reconciledOn,
    required this.isLocked,
    required this.hidesAmounts,
    this.exportedOn,
    this.backupLaterOn,
    this.mainProjectId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['start_day'] = Variable<int>(startDay);
    if (!nullToAbsent || closedThrough != null) {
      map['closed_through'] = Variable<String>(closedThrough);
    }
    if (!nullToAbsent || shownOn != null) {
      map['shown_on'] = Variable<String>(shownOn);
    }
    if (!nullToAbsent || shownRule != null) {
      map['shown_rule'] = Variable<String>(shownRule);
    }
    if (!nullToAbsent || shownTarget != null) {
      map['shown_target'] = Variable<String>(shownTarget);
    }
    if (!nullToAbsent || shownAmount != null) {
      map['shown_amount'] = Variable<int>(shownAmount);
    }
    if (!nullToAbsent || reconciledOn != null) {
      map['reconciled_on'] = Variable<String>(reconciledOn);
    }
    map['is_locked'] = Variable<bool>(isLocked);
    map['hides_amounts'] = Variable<bool>(hidesAmounts);
    if (!nullToAbsent || exportedOn != null) {
      map['exported_on'] = Variable<String>(exportedOn);
    }
    if (!nullToAbsent || backupLaterOn != null) {
      map['backup_later_on'] = Variable<String>(backupLaterOn);
    }
    if (!nullToAbsent || mainProjectId != null) {
      map['main_project_id'] = Variable<String>(mainProjectId);
    }
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      id: Value(id),
      startDay: Value(startDay),
      closedThrough: closedThrough == null && nullToAbsent
          ? const Value.absent()
          : Value(closedThrough),
      shownOn: shownOn == null && nullToAbsent
          ? const Value.absent()
          : Value(shownOn),
      shownRule: shownRule == null && nullToAbsent
          ? const Value.absent()
          : Value(shownRule),
      shownTarget: shownTarget == null && nullToAbsent
          ? const Value.absent()
          : Value(shownTarget),
      shownAmount: shownAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(shownAmount),
      reconciledOn: reconciledOn == null && nullToAbsent
          ? const Value.absent()
          : Value(reconciledOn),
      isLocked: Value(isLocked),
      hidesAmounts: Value(hidesAmounts),
      exportedOn: exportedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(exportedOn),
      backupLaterOn: backupLaterOn == null && nullToAbsent
          ? const Value.absent()
          : Value(backupLaterOn),
      mainProjectId: mainProjectId == null && nullToAbsent
          ? const Value.absent()
          : Value(mainProjectId),
    );
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      id: serializer.fromJson<int>(json['id']),
      startDay: serializer.fromJson<int>(json['startDay']),
      closedThrough: serializer.fromJson<String?>(json['closedThrough']),
      shownOn: serializer.fromJson<String?>(json['shownOn']),
      shownRule: serializer.fromJson<String?>(json['shownRule']),
      shownTarget: serializer.fromJson<String?>(json['shownTarget']),
      shownAmount: serializer.fromJson<int?>(json['shownAmount']),
      reconciledOn: serializer.fromJson<String?>(json['reconciledOn']),
      isLocked: serializer.fromJson<bool>(json['isLocked']),
      hidesAmounts: serializer.fromJson<bool>(json['hidesAmounts']),
      exportedOn: serializer.fromJson<String?>(json['exportedOn']),
      backupLaterOn: serializer.fromJson<String?>(json['backupLaterOn']),
      mainProjectId: serializer.fromJson<String?>(json['mainProjectId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startDay': serializer.toJson<int>(startDay),
      'closedThrough': serializer.toJson<String?>(closedThrough),
      'shownOn': serializer.toJson<String?>(shownOn),
      'shownRule': serializer.toJson<String?>(shownRule),
      'shownTarget': serializer.toJson<String?>(shownTarget),
      'shownAmount': serializer.toJson<int?>(shownAmount),
      'reconciledOn': serializer.toJson<String?>(reconciledOn),
      'isLocked': serializer.toJson<bool>(isLocked),
      'hidesAmounts': serializer.toJson<bool>(hidesAmounts),
      'exportedOn': serializer.toJson<String?>(exportedOn),
      'backupLaterOn': serializer.toJson<String?>(backupLaterOn),
      'mainProjectId': serializer.toJson<String?>(mainProjectId),
    };
  }

  SettingsRow copyWith({
    int? id,
    int? startDay,
    Value<String?> closedThrough = const Value.absent(),
    Value<String?> shownOn = const Value.absent(),
    Value<String?> shownRule = const Value.absent(),
    Value<String?> shownTarget = const Value.absent(),
    Value<int?> shownAmount = const Value.absent(),
    Value<String?> reconciledOn = const Value.absent(),
    bool? isLocked,
    bool? hidesAmounts,
    Value<String?> exportedOn = const Value.absent(),
    Value<String?> backupLaterOn = const Value.absent(),
    Value<String?> mainProjectId = const Value.absent(),
  }) => SettingsRow(
    id: id ?? this.id,
    startDay: startDay ?? this.startDay,
    closedThrough: closedThrough.present
        ? closedThrough.value
        : this.closedThrough,
    shownOn: shownOn.present ? shownOn.value : this.shownOn,
    shownRule: shownRule.present ? shownRule.value : this.shownRule,
    shownTarget: shownTarget.present ? shownTarget.value : this.shownTarget,
    shownAmount: shownAmount.present ? shownAmount.value : this.shownAmount,
    reconciledOn: reconciledOn.present ? reconciledOn.value : this.reconciledOn,
    isLocked: isLocked ?? this.isLocked,
    hidesAmounts: hidesAmounts ?? this.hidesAmounts,
    exportedOn: exportedOn.present ? exportedOn.value : this.exportedOn,
    backupLaterOn: backupLaterOn.present
        ? backupLaterOn.value
        : this.backupLaterOn,
    mainProjectId: mainProjectId.present
        ? mainProjectId.value
        : this.mainProjectId,
  );
  SettingsRow copyWithCompanion(SettingsCompanion data) {
    return SettingsRow(
      id: data.id.present ? data.id.value : this.id,
      startDay: data.startDay.present ? data.startDay.value : this.startDay,
      closedThrough: data.closedThrough.present
          ? data.closedThrough.value
          : this.closedThrough,
      shownOn: data.shownOn.present ? data.shownOn.value : this.shownOn,
      shownRule: data.shownRule.present ? data.shownRule.value : this.shownRule,
      shownTarget: data.shownTarget.present
          ? data.shownTarget.value
          : this.shownTarget,
      shownAmount: data.shownAmount.present
          ? data.shownAmount.value
          : this.shownAmount,
      reconciledOn: data.reconciledOn.present
          ? data.reconciledOn.value
          : this.reconciledOn,
      isLocked: data.isLocked.present ? data.isLocked.value : this.isLocked,
      hidesAmounts: data.hidesAmounts.present
          ? data.hidesAmounts.value
          : this.hidesAmounts,
      exportedOn: data.exportedOn.present
          ? data.exportedOn.value
          : this.exportedOn,
      backupLaterOn: data.backupLaterOn.present
          ? data.backupLaterOn.value
          : this.backupLaterOn,
      mainProjectId: data.mainProjectId.present
          ? data.mainProjectId.value
          : this.mainProjectId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('id: $id, ')
          ..write('startDay: $startDay, ')
          ..write('closedThrough: $closedThrough, ')
          ..write('shownOn: $shownOn, ')
          ..write('shownRule: $shownRule, ')
          ..write('shownTarget: $shownTarget, ')
          ..write('shownAmount: $shownAmount, ')
          ..write('reconciledOn: $reconciledOn, ')
          ..write('isLocked: $isLocked, ')
          ..write('hidesAmounts: $hidesAmounts, ')
          ..write('exportedOn: $exportedOn, ')
          ..write('backupLaterOn: $backupLaterOn, ')
          ..write('mainProjectId: $mainProjectId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startDay,
    closedThrough,
    shownOn,
    shownRule,
    shownTarget,
    shownAmount,
    reconciledOn,
    isLocked,
    hidesAmounts,
    exportedOn,
    backupLaterOn,
    mainProjectId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow &&
          other.id == this.id &&
          other.startDay == this.startDay &&
          other.closedThrough == this.closedThrough &&
          other.shownOn == this.shownOn &&
          other.shownRule == this.shownRule &&
          other.shownTarget == this.shownTarget &&
          other.shownAmount == this.shownAmount &&
          other.reconciledOn == this.reconciledOn &&
          other.isLocked == this.isLocked &&
          other.hidesAmounts == this.hidesAmounts &&
          other.exportedOn == this.exportedOn &&
          other.backupLaterOn == this.backupLaterOn &&
          other.mainProjectId == this.mainProjectId);
}

class SettingsCompanion extends UpdateCompanion<SettingsRow> {
  final Value<int> id;
  final Value<int> startDay;
  final Value<String?> closedThrough;
  final Value<String?> shownOn;
  final Value<String?> shownRule;
  final Value<String?> shownTarget;
  final Value<int?> shownAmount;
  final Value<String?> reconciledOn;
  final Value<bool> isLocked;
  final Value<bool> hidesAmounts;
  final Value<String?> exportedOn;
  final Value<String?> backupLaterOn;
  final Value<String?> mainProjectId;
  const SettingsCompanion({
    this.id = const Value.absent(),
    this.startDay = const Value.absent(),
    this.closedThrough = const Value.absent(),
    this.shownOn = const Value.absent(),
    this.shownRule = const Value.absent(),
    this.shownTarget = const Value.absent(),
    this.shownAmount = const Value.absent(),
    this.reconciledOn = const Value.absent(),
    this.isLocked = const Value.absent(),
    this.hidesAmounts = const Value.absent(),
    this.exportedOn = const Value.absent(),
    this.backupLaterOn = const Value.absent(),
    this.mainProjectId = const Value.absent(),
  });
  SettingsCompanion.insert({
    this.id = const Value.absent(),
    required int startDay,
    this.closedThrough = const Value.absent(),
    this.shownOn = const Value.absent(),
    this.shownRule = const Value.absent(),
    this.shownTarget = const Value.absent(),
    this.shownAmount = const Value.absent(),
    this.reconciledOn = const Value.absent(),
    this.isLocked = const Value.absent(),
    this.hidesAmounts = const Value.absent(),
    this.exportedOn = const Value.absent(),
    this.backupLaterOn = const Value.absent(),
    this.mainProjectId = const Value.absent(),
  }) : startDay = Value(startDay);
  static Insertable<SettingsRow> custom({
    Expression<int>? id,
    Expression<int>? startDay,
    Expression<String>? closedThrough,
    Expression<String>? shownOn,
    Expression<String>? shownRule,
    Expression<String>? shownTarget,
    Expression<int>? shownAmount,
    Expression<String>? reconciledOn,
    Expression<bool>? isLocked,
    Expression<bool>? hidesAmounts,
    Expression<String>? exportedOn,
    Expression<String>? backupLaterOn,
    Expression<String>? mainProjectId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startDay != null) 'start_day': startDay,
      if (closedThrough != null) 'closed_through': closedThrough,
      if (shownOn != null) 'shown_on': shownOn,
      if (shownRule != null) 'shown_rule': shownRule,
      if (shownTarget != null) 'shown_target': shownTarget,
      if (shownAmount != null) 'shown_amount': shownAmount,
      if (reconciledOn != null) 'reconciled_on': reconciledOn,
      if (isLocked != null) 'is_locked': isLocked,
      if (hidesAmounts != null) 'hides_amounts': hidesAmounts,
      if (exportedOn != null) 'exported_on': exportedOn,
      if (backupLaterOn != null) 'backup_later_on': backupLaterOn,
      if (mainProjectId != null) 'main_project_id': mainProjectId,
    });
  }

  SettingsCompanion copyWith({
    Value<int>? id,
    Value<int>? startDay,
    Value<String?>? closedThrough,
    Value<String?>? shownOn,
    Value<String?>? shownRule,
    Value<String?>? shownTarget,
    Value<int?>? shownAmount,
    Value<String?>? reconciledOn,
    Value<bool>? isLocked,
    Value<bool>? hidesAmounts,
    Value<String?>? exportedOn,
    Value<String?>? backupLaterOn,
    Value<String?>? mainProjectId,
  }) {
    return SettingsCompanion(
      id: id ?? this.id,
      startDay: startDay ?? this.startDay,
      closedThrough: closedThrough ?? this.closedThrough,
      shownOn: shownOn ?? this.shownOn,
      shownRule: shownRule ?? this.shownRule,
      shownTarget: shownTarget ?? this.shownTarget,
      shownAmount: shownAmount ?? this.shownAmount,
      reconciledOn: reconciledOn ?? this.reconciledOn,
      isLocked: isLocked ?? this.isLocked,
      hidesAmounts: hidesAmounts ?? this.hidesAmounts,
      exportedOn: exportedOn ?? this.exportedOn,
      backupLaterOn: backupLaterOn ?? this.backupLaterOn,
      mainProjectId: mainProjectId ?? this.mainProjectId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startDay.present) {
      map['start_day'] = Variable<int>(startDay.value);
    }
    if (closedThrough.present) {
      map['closed_through'] = Variable<String>(closedThrough.value);
    }
    if (shownOn.present) {
      map['shown_on'] = Variable<String>(shownOn.value);
    }
    if (shownRule.present) {
      map['shown_rule'] = Variable<String>(shownRule.value);
    }
    if (shownTarget.present) {
      map['shown_target'] = Variable<String>(shownTarget.value);
    }
    if (shownAmount.present) {
      map['shown_amount'] = Variable<int>(shownAmount.value);
    }
    if (reconciledOn.present) {
      map['reconciled_on'] = Variable<String>(reconciledOn.value);
    }
    if (isLocked.present) {
      map['is_locked'] = Variable<bool>(isLocked.value);
    }
    if (hidesAmounts.present) {
      map['hides_amounts'] = Variable<bool>(hidesAmounts.value);
    }
    if (exportedOn.present) {
      map['exported_on'] = Variable<String>(exportedOn.value);
    }
    if (backupLaterOn.present) {
      map['backup_later_on'] = Variable<String>(backupLaterOn.value);
    }
    if (mainProjectId.present) {
      map['main_project_id'] = Variable<String>(mainProjectId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('id: $id, ')
          ..write('startDay: $startDay, ')
          ..write('closedThrough: $closedThrough, ')
          ..write('shownOn: $shownOn, ')
          ..write('shownRule: $shownRule, ')
          ..write('shownTarget: $shownTarget, ')
          ..write('shownAmount: $shownAmount, ')
          ..write('reconciledOn: $reconciledOn, ')
          ..write('isLocked: $isLocked, ')
          ..write('hidesAmounts: $hidesAmounts, ')
          ..write('exportedOn: $exportedOn, ')
          ..write('backupLaterOn: $backupLaterOn, ')
          ..write('mainProjectId: $mainProjectId')
          ..write(')'))
        .toString();
  }
}

class $PostponedPurchasesTable extends PostponedPurchases
    with TableInfo<$PostponedPurchasesTable, PostponedRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PostponedPurchasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _envelopeIdMeta = const VerificationMeta(
    'envelopeId',
  );
  @override
  late final GeneratedColumn<String> envelopeId = GeneratedColumn<String>(
    'envelope_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remindOnMeta = const VerificationMeta(
    'remindOn',
  );
  @override
  late final GeneratedColumn<String> remindOn = GeneratedColumn<String>(
    'remind_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, price, envelopeId, remindOn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'postponed_purchases';
  @override
  VerificationContext validateIntegrity(
    Insertable<PostponedRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('envelope_id')) {
      context.handle(
        _envelopeIdMeta,
        envelopeId.isAcceptableOrUnknown(data['envelope_id']!, _envelopeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_envelopeIdMeta);
    }
    if (data.containsKey('remind_on')) {
      context.handle(
        _remindOnMeta,
        remindOn.isAcceptableOrUnknown(data['remind_on']!, _remindOnMeta),
      );
    } else if (isInserting) {
      context.missing(_remindOnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PostponedRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PostponedRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      envelopeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}envelope_id'],
      )!,
      remindOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remind_on'],
      )!,
    );
  }

  @override
  $PostponedPurchasesTable createAlias(String alias) {
    return $PostponedPurchasesTable(attachedDatabase, alias);
  }
}

class PostponedRow extends DataClass implements Insertable<PostponedRow> {
  final String id;
  final String? name;
  final int price;
  final String envelopeId;
  final String remindOn;
  const PostponedRow({
    required this.id,
    this.name,
    required this.price,
    required this.envelopeId,
    required this.remindOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    map['price'] = Variable<int>(price);
    map['envelope_id'] = Variable<String>(envelopeId);
    map['remind_on'] = Variable<String>(remindOn);
    return map;
  }

  PostponedPurchasesCompanion toCompanion(bool nullToAbsent) {
    return PostponedPurchasesCompanion(
      id: Value(id),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      price: Value(price),
      envelopeId: Value(envelopeId),
      remindOn: Value(remindOn),
    );
  }

  factory PostponedRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PostponedRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String?>(json['name']),
      price: serializer.fromJson<int>(json['price']),
      envelopeId: serializer.fromJson<String>(json['envelopeId']),
      remindOn: serializer.fromJson<String>(json['remindOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String?>(name),
      'price': serializer.toJson<int>(price),
      'envelopeId': serializer.toJson<String>(envelopeId),
      'remindOn': serializer.toJson<String>(remindOn),
    };
  }

  PostponedRow copyWith({
    String? id,
    Value<String?> name = const Value.absent(),
    int? price,
    String? envelopeId,
    String? remindOn,
  }) => PostponedRow(
    id: id ?? this.id,
    name: name.present ? name.value : this.name,
    price: price ?? this.price,
    envelopeId: envelopeId ?? this.envelopeId,
    remindOn: remindOn ?? this.remindOn,
  );
  PostponedRow copyWithCompanion(PostponedPurchasesCompanion data) {
    return PostponedRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      price: data.price.present ? data.price.value : this.price,
      envelopeId: data.envelopeId.present
          ? data.envelopeId.value
          : this.envelopeId,
      remindOn: data.remindOn.present ? data.remindOn.value : this.remindOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PostponedRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('price: $price, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('remindOn: $remindOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, price, envelopeId, remindOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PostponedRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.price == this.price &&
          other.envelopeId == this.envelopeId &&
          other.remindOn == this.remindOn);
}

class PostponedPurchasesCompanion extends UpdateCompanion<PostponedRow> {
  final Value<String> id;
  final Value<String?> name;
  final Value<int> price;
  final Value<String> envelopeId;
  final Value<String> remindOn;
  final Value<int> rowid;
  const PostponedPurchasesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.price = const Value.absent(),
    this.envelopeId = const Value.absent(),
    this.remindOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PostponedPurchasesCompanion.insert({
    required String id,
    this.name = const Value.absent(),
    required int price,
    required String envelopeId,
    required String remindOn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       price = Value(price),
       envelopeId = Value(envelopeId),
       remindOn = Value(remindOn);
  static Insertable<PostponedRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? price,
    Expression<String>? envelopeId,
    Expression<String>? remindOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (price != null) 'price': price,
      if (envelopeId != null) 'envelope_id': envelopeId,
      if (remindOn != null) 'remind_on': remindOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PostponedPurchasesCompanion copyWith({
    Value<String>? id,
    Value<String?>? name,
    Value<int>? price,
    Value<String>? envelopeId,
    Value<String>? remindOn,
    Value<int>? rowid,
  }) {
    return PostponedPurchasesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      envelopeId: envelopeId ?? this.envelopeId,
      remindOn: remindOn ?? this.remindOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (envelopeId.present) {
      map['envelope_id'] = Variable<String>(envelopeId.value);
    }
    if (remindOn.present) {
      map['remind_on'] = Variable<String>(remindOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PostponedPurchasesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('price: $price, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('remindOn: $remindOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsageEventsTable extends UsageEvents
    with TableInfo<$UsageEventsTable, UsageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsageEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _millisMeta = const VerificationMeta('millis');
  @override
  late final GeneratedColumn<int> millis = GeneratedColumn<int>(
    'millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [seq, kind, day, millis];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usage_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('millis')) {
      context.handle(
        _millisMeta,
        millis.isAcceptableOrUnknown(data['millis']!, _millisMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  UsageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsageRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      millis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}millis'],
      ),
    );
  }

  @override
  $UsageEventsTable createAlias(String alias) {
    return $UsageEventsTable(attachedDatabase, alias);
  }
}

class UsageRow extends DataClass implements Insertable<UsageRow> {
  final int seq;
  final String kind;
  final String day;
  final int? millis;
  const UsageRow({
    required this.seq,
    required this.kind,
    required this.day,
    this.millis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['kind'] = Variable<String>(kind);
    map['day'] = Variable<String>(day);
    if (!nullToAbsent || millis != null) {
      map['millis'] = Variable<int>(millis);
    }
    return map;
  }

  UsageEventsCompanion toCompanion(bool nullToAbsent) {
    return UsageEventsCompanion(
      seq: Value(seq),
      kind: Value(kind),
      day: Value(day),
      millis: millis == null && nullToAbsent
          ? const Value.absent()
          : Value(millis),
    );
  }

  factory UsageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsageRow(
      seq: serializer.fromJson<int>(json['seq']),
      kind: serializer.fromJson<String>(json['kind']),
      day: serializer.fromJson<String>(json['day']),
      millis: serializer.fromJson<int?>(json['millis']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'kind': serializer.toJson<String>(kind),
      'day': serializer.toJson<String>(day),
      'millis': serializer.toJson<int?>(millis),
    };
  }

  UsageRow copyWith({
    int? seq,
    String? kind,
    String? day,
    Value<int?> millis = const Value.absent(),
  }) => UsageRow(
    seq: seq ?? this.seq,
    kind: kind ?? this.kind,
    day: day ?? this.day,
    millis: millis.present ? millis.value : this.millis,
  );
  UsageRow copyWithCompanion(UsageEventsCompanion data) {
    return UsageRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      kind: data.kind.present ? data.kind.value : this.kind,
      day: data.day.present ? data.day.value : this.day,
      millis: data.millis.present ? data.millis.value : this.millis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsageRow(')
          ..write('seq: $seq, ')
          ..write('kind: $kind, ')
          ..write('day: $day, ')
          ..write('millis: $millis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, kind, day, millis);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsageRow &&
          other.seq == this.seq &&
          other.kind == this.kind &&
          other.day == this.day &&
          other.millis == this.millis);
}

class UsageEventsCompanion extends UpdateCompanion<UsageRow> {
  final Value<int> seq;
  final Value<String> kind;
  final Value<String> day;
  final Value<int?> millis;
  const UsageEventsCompanion({
    this.seq = const Value.absent(),
    this.kind = const Value.absent(),
    this.day = const Value.absent(),
    this.millis = const Value.absent(),
  });
  UsageEventsCompanion.insert({
    this.seq = const Value.absent(),
    required String kind,
    required String day,
    this.millis = const Value.absent(),
  }) : kind = Value(kind),
       day = Value(day);
  static Insertable<UsageRow> custom({
    Expression<int>? seq,
    Expression<String>? kind,
    Expression<String>? day,
    Expression<int>? millis,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (kind != null) 'kind': kind,
      if (day != null) 'day': day,
      if (millis != null) 'millis': millis,
    });
  }

  UsageEventsCompanion copyWith({
    Value<int>? seq,
    Value<String>? kind,
    Value<String>? day,
    Value<int?>? millis,
  }) {
    return UsageEventsCompanion(
      seq: seq ?? this.seq,
      kind: kind ?? this.kind,
      day: day ?? this.day,
      millis: millis ?? this.millis,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (millis.present) {
      map['millis'] = Variable<int>(millis.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsageEventsCompanion(')
          ..write('seq: $seq, ')
          ..write('kind: $kind, ')
          ..write('day: $day, ')
          ..write('millis: $millis')
          ..write(')'))
        .toString();
  }
}

class $SuspensionsTable extends Suspensions
    with TableInfo<$SuspensionsTable, SuspensionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SuspensionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<String> start = GeneratedColumn<String>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _untilMeta = const VerificationMeta('until');
  @override
  late final GeneratedColumn<String> until = GeneratedColumn<String>(
    'until',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [projectId, start, until];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suspensions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SuspensionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('until')) {
      context.handle(
        _untilMeta,
        until.isAcceptableOrUnknown(data['until']!, _untilMeta),
      );
    } else if (isInserting) {
      context.missing(_untilMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {projectId, start};
  @override
  SuspensionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SuspensionRow(
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start'],
      )!,
      until: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}until'],
      )!,
    );
  }

  @override
  $SuspensionsTable createAlias(String alias) {
    return $SuspensionsTable(attachedDatabase, alias);
  }
}

class SuspensionRow extends DataClass implements Insertable<SuspensionRow> {
  final String projectId;
  final String start;
  final String until;
  const SuspensionRow({
    required this.projectId,
    required this.start,
    required this.until,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project_id'] = Variable<String>(projectId);
    map['start'] = Variable<String>(start);
    map['until'] = Variable<String>(until);
    return map;
  }

  SuspensionsCompanion toCompanion(bool nullToAbsent) {
    return SuspensionsCompanion(
      projectId: Value(projectId),
      start: Value(start),
      until: Value(until),
    );
  }

  factory SuspensionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SuspensionRow(
      projectId: serializer.fromJson<String>(json['projectId']),
      start: serializer.fromJson<String>(json['start']),
      until: serializer.fromJson<String>(json['until']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'projectId': serializer.toJson<String>(projectId),
      'start': serializer.toJson<String>(start),
      'until': serializer.toJson<String>(until),
    };
  }

  SuspensionRow copyWith({String? projectId, String? start, String? until}) =>
      SuspensionRow(
        projectId: projectId ?? this.projectId,
        start: start ?? this.start,
        until: until ?? this.until,
      );
  SuspensionRow copyWithCompanion(SuspensionsCompanion data) {
    return SuspensionRow(
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      start: data.start.present ? data.start.value : this.start,
      until: data.until.present ? data.until.value : this.until,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SuspensionRow(')
          ..write('projectId: $projectId, ')
          ..write('start: $start, ')
          ..write('until: $until')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(projectId, start, until);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SuspensionRow &&
          other.projectId == this.projectId &&
          other.start == this.start &&
          other.until == this.until);
}

class SuspensionsCompanion extends UpdateCompanion<SuspensionRow> {
  final Value<String> projectId;
  final Value<String> start;
  final Value<String> until;
  final Value<int> rowid;
  const SuspensionsCompanion({
    this.projectId = const Value.absent(),
    this.start = const Value.absent(),
    this.until = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SuspensionsCompanion.insert({
    required String projectId,
    required String start,
    required String until,
    this.rowid = const Value.absent(),
  }) : projectId = Value(projectId),
       start = Value(start),
       until = Value(until);
  static Insertable<SuspensionRow> custom({
    Expression<String>? projectId,
    Expression<String>? start,
    Expression<String>? until,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (projectId != null) 'project_id': projectId,
      if (start != null) 'start': start,
      if (until != null) 'until': until,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SuspensionsCompanion copyWith({
    Value<String>? projectId,
    Value<String>? start,
    Value<String>? until,
    Value<int>? rowid,
  }) {
    return SuspensionsCompanion(
      projectId: projectId ?? this.projectId,
      start: start ?? this.start,
      until: until ?? this.until,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (start.present) {
      map['start'] = Variable<String>(start.value);
    }
    if (until.present) {
      map['until'] = Variable<String>(until.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SuspensionsCompanion(')
          ..write('projectId: $projectId, ')
          ..write('start: $start, ')
          ..write('until: $until, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectMediaItemsTable extends ProjectMediaItems
    with TableInfo<$ProjectMediaItemsTable, MediaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectMediaItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, projectId, kind, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'project_media_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $ProjectMediaItemsTable createAlias(String alias) {
    return $ProjectMediaItemsTable(attachedDatabase, alias);
  }
}

class MediaRow extends DataClass implements Insertable<MediaRow> {
  final String id;
  final String projectId;
  final String kind;
  final int position;
  const MediaRow({
    required this.id,
    required this.projectId,
    required this.kind,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['kind'] = Variable<String>(kind);
    map['position'] = Variable<int>(position);
    return map;
  }

  ProjectMediaItemsCompanion toCompanion(bool nullToAbsent) {
    return ProjectMediaItemsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      kind: Value(kind),
      position: Value(position),
    );
  }

  factory MediaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      kind: serializer.fromJson<String>(json['kind']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'kind': serializer.toJson<String>(kind),
      'position': serializer.toJson<int>(position),
    };
  }

  MediaRow copyWith({
    String? id,
    String? projectId,
    String? kind,
    int? position,
  }) => MediaRow(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    kind: kind ?? this.kind,
    position: position ?? this.position,
  );
  MediaRow copyWithCompanion(ProjectMediaItemsCompanion data) {
    return MediaRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      kind: data.kind.present ? data.kind.value : this.kind,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('kind: $kind, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, kind, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.kind == this.kind &&
          other.position == this.position);
}

class ProjectMediaItemsCompanion extends UpdateCompanion<MediaRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> kind;
  final Value<int> position;
  final Value<int> rowid;
  const ProjectMediaItemsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.kind = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectMediaItemsCompanion.insert({
    required String id,
    required String projectId,
    required String kind,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       kind = Value(kind),
       position = Value(position);
  static Insertable<MediaRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? kind,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (kind != null) 'kind': kind,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectMediaItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? kind,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return ProjectMediaItemsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      kind: kind ?? this.kind,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectMediaItemsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('kind: $kind, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$BudgetDatabase extends GeneratedDatabase {
  _$BudgetDatabase(QueryExecutor e) : super(e);
  $BudgetDatabaseManager get managers => $BudgetDatabaseManager(this);
  late final $MovementsTable movements = $MovementsTable(this);
  late final $EnvelopesTable envelopes = $EnvelopesTable(this);
  late final $ReservesTable reserves = $ReservesTable(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  late final $MilestonesTable milestones = $MilestonesTable(this);
  late final $ChallengesTable challenges = $ChallengesTable(this);
  late final $AdviceRefusalsTable adviceRefusals = $AdviceRefusalsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $PostponedPurchasesTable postponedPurchases =
      $PostponedPurchasesTable(this);
  late final $UsageEventsTable usageEvents = $UsageEventsTable(this);
  late final $SuspensionsTable suspensions = $SuspensionsTable(this);
  late final $ProjectMediaItemsTable projectMediaItems =
      $ProjectMediaItemsTable(this);
  late final Index movementsOperation = Index(
    'movements_operation',
    'CREATE INDEX movements_operation ON movements (operation_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    movements,
    envelopes,
    reserves,
    projects,
    milestones,
    challenges,
    adviceRefusals,
    settings,
    postponedPurchases,
    usageEvents,
    suspensions,
    projectMediaItems,
    movementsOperation,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('milestones', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('suspensions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('project_media_items', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$MovementsTableCreateCompanionBuilder =
    MovementsCompanion Function({
      Value<int> seq,
      required String id,
      required String kind,
      required String date,
      required int amount,
      Value<String?> fromKind,
      Value<String?> fromId,
      Value<String?> toKind,
      Value<String?> toId,
      Value<String?> note,
      Value<String?> fundsFrom,
      required bool isRepayment,
      required String operationId,
    });
typedef $$MovementsTableUpdateCompanionBuilder =
    MovementsCompanion Function({
      Value<int> seq,
      Value<String> id,
      Value<String> kind,
      Value<String> date,
      Value<int> amount,
      Value<String?> fromKind,
      Value<String?> fromId,
      Value<String?> toKind,
      Value<String?> toId,
      Value<String?> note,
      Value<String?> fundsFrom,
      Value<bool> isRepayment,
      Value<String> operationId,
    });

class $$MovementsTableFilterComposer
    extends Composer<_$BudgetDatabase, $MovementsTable> {
  $$MovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromKind => $composableBuilder(
    column: $table.fromKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromId => $composableBuilder(
    column: $table.fromId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toKind => $composableBuilder(
    column: $table.toKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toId => $composableBuilder(
    column: $table.toId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fundsFrom => $composableBuilder(
    column: $table.fundsFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRepayment => $composableBuilder(
    column: $table.isRepayment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MovementsTableOrderingComposer
    extends Composer<_$BudgetDatabase, $MovementsTable> {
  $$MovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromKind => $composableBuilder(
    column: $table.fromKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromId => $composableBuilder(
    column: $table.fromId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toKind => $composableBuilder(
    column: $table.toKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toId => $composableBuilder(
    column: $table.toId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fundsFrom => $composableBuilder(
    column: $table.fundsFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRepayment => $composableBuilder(
    column: $table.isRepayment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MovementsTableAnnotationComposer
    extends Composer<_$BudgetDatabase, $MovementsTable> {
  $$MovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get fromKind =>
      $composableBuilder(column: $table.fromKind, builder: (column) => column);

  GeneratedColumn<String> get fromId =>
      $composableBuilder(column: $table.fromId, builder: (column) => column);

  GeneratedColumn<String> get toKind =>
      $composableBuilder(column: $table.toKind, builder: (column) => column);

  GeneratedColumn<String> get toId =>
      $composableBuilder(column: $table.toId, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get fundsFrom =>
      $composableBuilder(column: $table.fundsFrom, builder: (column) => column);

  GeneratedColumn<bool> get isRepayment => $composableBuilder(
    column: $table.isRepayment,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );
}

class $$MovementsTableTableManager
    extends
        RootTableManager<
          _$BudgetDatabase,
          $MovementsTable,
          MovementRow,
          $$MovementsTableFilterComposer,
          $$MovementsTableOrderingComposer,
          $$MovementsTableAnnotationComposer,
          $$MovementsTableCreateCompanionBuilder,
          $$MovementsTableUpdateCompanionBuilder,
          (
            MovementRow,
            BaseReferences<_$BudgetDatabase, $MovementsTable, MovementRow>,
          ),
          MovementRow,
          PrefetchHooks Function()
        > {
  $$MovementsTableTableManager(_$BudgetDatabase db, $MovementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> fromKind = const Value.absent(),
                Value<String?> fromId = const Value.absent(),
                Value<String?> toKind = const Value.absent(),
                Value<String?> toId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> fundsFrom = const Value.absent(),
                Value<bool> isRepayment = const Value.absent(),
                Value<String> operationId = const Value.absent(),
              }) => MovementsCompanion(
                seq: seq,
                id: id,
                kind: kind,
                date: date,
                amount: amount,
                fromKind: fromKind,
                fromId: fromId,
                toKind: toKind,
                toId: toId,
                note: note,
                fundsFrom: fundsFrom,
                isRepayment: isRepayment,
                operationId: operationId,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String id,
                required String kind,
                required String date,
                required int amount,
                Value<String?> fromKind = const Value.absent(),
                Value<String?> fromId = const Value.absent(),
                Value<String?> toKind = const Value.absent(),
                Value<String?> toId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> fundsFrom = const Value.absent(),
                required bool isRepayment,
                required String operationId,
              }) => MovementsCompanion.insert(
                seq: seq,
                id: id,
                kind: kind,
                date: date,
                amount: amount,
                fromKind: fromKind,
                fromId: fromId,
                toKind: toKind,
                toId: toId,
                note: note,
                fundsFrom: fundsFrom,
                isRepayment: isRepayment,
                operationId: operationId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MovementsTable, MovementRow>(table),
                  BaseReferences<
                    _$BudgetDatabase,
                    $MovementsTable,
                    MovementRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$BudgetDatabase,
      $MovementsTable,
      MovementRow,
      $$MovementsTableFilterComposer,
      $$MovementsTableOrderingComposer,
      $$MovementsTableAnnotationComposer,
      $$MovementsTableCreateCompanionBuilder,
      $$MovementsTableUpdateCompanionBuilder,
      (
        MovementRow,
        BaseReferences<_$BudgetDatabase, $MovementsTable, MovementRow>,
      ),
      MovementRow,
      PrefetchHooks Function()
    >;
typedef $$EnvelopesTableCreateCompanionBuilder =
    EnvelopesCompanion Function({
      required String id,
      required String name,
      required int position,
      required String createdOn,
      required bool essential,
      required String period,
      required String type,
      required String leftover,
      required String fundingKind,
      Value<int?> fundingValue,
      required bool archived,
      Value<int> rowid,
    });
typedef $$EnvelopesTableUpdateCompanionBuilder =
    EnvelopesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> position,
      Value<String> createdOn,
      Value<bool> essential,
      Value<String> period,
      Value<String> type,
      Value<String> leftover,
      Value<String> fundingKind,
      Value<int?> fundingValue,
      Value<bool> archived,
      Value<int> rowid,
    });

class $$EnvelopesTableFilterComposer
    extends Composer<_$BudgetDatabase, $EnvelopesTable> {
  $$EnvelopesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdOn => $composableBuilder(
    column: $table.createdOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get essential => $composableBuilder(
    column: $table.essential,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get leftover => $composableBuilder(
    column: $table.leftover,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fundingKind => $composableBuilder(
    column: $table.fundingKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fundingValue => $composableBuilder(
    column: $table.fundingValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EnvelopesTableOrderingComposer
    extends Composer<_$BudgetDatabase, $EnvelopesTable> {
  $$EnvelopesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdOn => $composableBuilder(
    column: $table.createdOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get essential => $composableBuilder(
    column: $table.essential,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get leftover => $composableBuilder(
    column: $table.leftover,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fundingKind => $composableBuilder(
    column: $table.fundingKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fundingValue => $composableBuilder(
    column: $table.fundingValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EnvelopesTableAnnotationComposer
    extends Composer<_$BudgetDatabase, $EnvelopesTable> {
  $$EnvelopesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get createdOn =>
      $composableBuilder(column: $table.createdOn, builder: (column) => column);

  GeneratedColumn<bool> get essential =>
      $composableBuilder(column: $table.essential, builder: (column) => column);

  GeneratedColumn<String> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get leftover =>
      $composableBuilder(column: $table.leftover, builder: (column) => column);

  GeneratedColumn<String> get fundingKind => $composableBuilder(
    column: $table.fundingKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fundingValue => $composableBuilder(
    column: $table.fundingValue,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);
}

class $$EnvelopesTableTableManager
    extends
        RootTableManager<
          _$BudgetDatabase,
          $EnvelopesTable,
          EnvelopeRow,
          $$EnvelopesTableFilterComposer,
          $$EnvelopesTableOrderingComposer,
          $$EnvelopesTableAnnotationComposer,
          $$EnvelopesTableCreateCompanionBuilder,
          $$EnvelopesTableUpdateCompanionBuilder,
          (
            EnvelopeRow,
            BaseReferences<_$BudgetDatabase, $EnvelopesTable, EnvelopeRow>,
          ),
          EnvelopeRow,
          PrefetchHooks Function()
        > {
  $$EnvelopesTableTableManager(_$BudgetDatabase db, $EnvelopesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EnvelopesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EnvelopesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EnvelopesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> createdOn = const Value.absent(),
                Value<bool> essential = const Value.absent(),
                Value<String> period = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> leftover = const Value.absent(),
                Value<String> fundingKind = const Value.absent(),
                Value<int?> fundingValue = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnvelopesCompanion(
                id: id,
                name: name,
                position: position,
                createdOn: createdOn,
                essential: essential,
                period: period,
                type: type,
                leftover: leftover,
                fundingKind: fundingKind,
                fundingValue: fundingValue,
                archived: archived,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int position,
                required String createdOn,
                required bool essential,
                required String period,
                required String type,
                required String leftover,
                required String fundingKind,
                Value<int?> fundingValue = const Value.absent(),
                required bool archived,
                Value<int> rowid = const Value.absent(),
              }) => EnvelopesCompanion.insert(
                id: id,
                name: name,
                position: position,
                createdOn: createdOn,
                essential: essential,
                period: period,
                type: type,
                leftover: leftover,
                fundingKind: fundingKind,
                fundingValue: fundingValue,
                archived: archived,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EnvelopesTable, EnvelopeRow>(table),
                  BaseReferences<
                    _$BudgetDatabase,
                    $EnvelopesTable,
                    EnvelopeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EnvelopesTableProcessedTableManager =
    ProcessedTableManager<
      _$BudgetDatabase,
      $EnvelopesTable,
      EnvelopeRow,
      $$EnvelopesTableFilterComposer,
      $$EnvelopesTableOrderingComposer,
      $$EnvelopesTableAnnotationComposer,
      $$EnvelopesTableCreateCompanionBuilder,
      $$EnvelopesTableUpdateCompanionBuilder,
      (
        EnvelopeRow,
        BaseReferences<_$BudgetDatabase, $EnvelopesTable, EnvelopeRow>,
      ),
      EnvelopeRow,
      PrefetchHooks Function()
    >;
typedef $$ReservesTableCreateCompanionBuilder =
    ReservesCompanion Function({
      required String id,
      required String name,
      required int target,
      required String due,
      required int dueDay,
      required String repeat,
      required bool archived,
      Value<int> rowid,
    });
typedef $$ReservesTableUpdateCompanionBuilder =
    ReservesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> target,
      Value<String> due,
      Value<int> dueDay,
      Value<String> repeat,
      Value<bool> archived,
      Value<int> rowid,
    });

class $$ReservesTableFilterComposer
    extends Composer<_$BudgetDatabase, $ReservesTable> {
  $$ReservesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReservesTableOrderingComposer
    extends Composer<_$BudgetDatabase, $ReservesTable> {
  $$ReservesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReservesTableAnnotationComposer
    extends Composer<_$BudgetDatabase, $ReservesTable> {
  $$ReservesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<String> get repeat =>
      $composableBuilder(column: $table.repeat, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);
}

class $$ReservesTableTableManager
    extends
        RootTableManager<
          _$BudgetDatabase,
          $ReservesTable,
          ReserveRow,
          $$ReservesTableFilterComposer,
          $$ReservesTableOrderingComposer,
          $$ReservesTableAnnotationComposer,
          $$ReservesTableCreateCompanionBuilder,
          $$ReservesTableUpdateCompanionBuilder,
          (
            ReserveRow,
            BaseReferences<_$BudgetDatabase, $ReservesTable, ReserveRow>,
          ),
          ReserveRow,
          PrefetchHooks Function()
        > {
  $$ReservesTableTableManager(_$BudgetDatabase db, $ReservesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReservesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReservesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReservesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<String> due = const Value.absent(),
                Value<int> dueDay = const Value.absent(),
                Value<String> repeat = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReservesCompanion(
                id: id,
                name: name,
                target: target,
                due: due,
                dueDay: dueDay,
                repeat: repeat,
                archived: archived,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int target,
                required String due,
                required int dueDay,
                required String repeat,
                required bool archived,
                Value<int> rowid = const Value.absent(),
              }) => ReservesCompanion.insert(
                id: id,
                name: name,
                target: target,
                due: due,
                dueDay: dueDay,
                repeat: repeat,
                archived: archived,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReservesTable, ReserveRow>(table),
                  BaseReferences<_$BudgetDatabase, $ReservesTable, ReserveRow>(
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

typedef $$ReservesTableProcessedTableManager =
    ProcessedTableManager<
      _$BudgetDatabase,
      $ReservesTable,
      ReserveRow,
      $$ReservesTableFilterComposer,
      $$ReservesTableOrderingComposer,
      $$ReservesTableAnnotationComposer,
      $$ReservesTableCreateCompanionBuilder,
      $$ReservesTableUpdateCompanionBuilder,
      (
        ReserveRow,
        BaseReferences<_$BudgetDatabase, $ReservesTable, ReserveRow>,
      ),
      ReserveRow,
      PrefetchHooks Function()
    >;
typedef $$ProjectsTableCreateCompanionBuilder =
    ProjectsCompanion Function({
      required String id,
      required String name,
      required int target,
      required int plannedMonthly,
      required String createdOn,
      Value<String?> resumedOn,
      required String status,
      required String fundingKind,
      Value<int?> fundingValue,
      Value<String> description,
      Value<String?> deadline,
      Value<int> rowid,
    });
typedef $$ProjectsTableUpdateCompanionBuilder =
    ProjectsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> target,
      Value<int> plannedMonthly,
      Value<String> createdOn,
      Value<String?> resumedOn,
      Value<String> status,
      Value<String> fundingKind,
      Value<int?> fundingValue,
      Value<String> description,
      Value<String?> deadline,
      Value<int> rowid,
    });

final class $$ProjectsTableReferences
    extends BaseReferences<_$BudgetDatabase, $ProjectsTable, ProjectRow> {
  $$ProjectsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MilestonesTable, List<MilestoneRow>>
  _milestonesRefsTable(_$BudgetDatabase db) => MultiTypedResultKey.fromTable(
    db.milestones,
    aliasName: 'projects__id__milestones__project_id',
  );

  $$MilestonesTableProcessedTableManager get milestonesRefs {
    final manager = $$MilestonesTableTableManager(
      $_db,
      $_db.milestones,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_milestonesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SuspensionsTable, List<SuspensionRow>>
  _suspensionsRefsTable(_$BudgetDatabase db) => MultiTypedResultKey.fromTable(
    db.suspensions,
    aliasName: 'projects__id__suspensions__project_id',
  );

  $$SuspensionsTableProcessedTableManager get suspensionsRefs {
    final manager = $$SuspensionsTableTableManager(
      $_db,
      $_db.suspensions,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_suspensionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProjectMediaItemsTable, List<MediaRow>>
  _projectMediaItemsRefsTable(_$BudgetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.projectMediaItems,
        aliasName: 'projects__id__project_media_items__project_id',
      );

  $$ProjectMediaItemsTableProcessedTableManager get projectMediaItemsRefs {
    final manager = $$ProjectMediaItemsTableTableManager(
      $_db,
      $_db.projectMediaItems,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _projectMediaItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProjectsTableFilterComposer
    extends Composer<_$BudgetDatabase, $ProjectsTable> {
  $$ProjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plannedMonthly => $composableBuilder(
    column: $table.plannedMonthly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdOn => $composableBuilder(
    column: $table.createdOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resumedOn => $composableBuilder(
    column: $table.resumedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fundingKind => $composableBuilder(
    column: $table.fundingKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fundingValue => $composableBuilder(
    column: $table.fundingValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> milestonesRefs(
    Expression<bool> Function($$MilestonesTableFilterComposer f) f,
  ) {
    final $$MilestonesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilestonesTableFilterComposer(
            $db: $db,
            $table: $db.milestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> suspensionsRefs(
    Expression<bool> Function($$SuspensionsTableFilterComposer f) f,
  ) {
    final $$SuspensionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.suspensions,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuspensionsTableFilterComposer(
            $db: $db,
            $table: $db.suspensions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> projectMediaItemsRefs(
    Expression<bool> Function($$ProjectMediaItemsTableFilterComposer f) f,
  ) {
    final $$ProjectMediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.projectMediaItems,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectMediaItemsTableFilterComposer(
            $db: $db,
            $table: $db.projectMediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectsTableOrderingComposer
    extends Composer<_$BudgetDatabase, $ProjectsTable> {
  $$ProjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plannedMonthly => $composableBuilder(
    column: $table.plannedMonthly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdOn => $composableBuilder(
    column: $table.createdOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resumedOn => $composableBuilder(
    column: $table.resumedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fundingKind => $composableBuilder(
    column: $table.fundingKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fundingValue => $composableBuilder(
    column: $table.fundingValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectsTableAnnotationComposer
    extends Composer<_$BudgetDatabase, $ProjectsTable> {
  $$ProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<int> get plannedMonthly => $composableBuilder(
    column: $table.plannedMonthly,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdOn =>
      $composableBuilder(column: $table.createdOn, builder: (column) => column);

  GeneratedColumn<String> get resumedOn =>
      $composableBuilder(column: $table.resumedOn, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get fundingKind => $composableBuilder(
    column: $table.fundingKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fundingValue => $composableBuilder(
    column: $table.fundingValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deadline =>
      $composableBuilder(column: $table.deadline, builder: (column) => column);

  Expression<T> milestonesRefs<T extends Object>(
    Expression<T> Function($$MilestonesTableAnnotationComposer a) f,
  ) {
    final $$MilestonesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilestonesTableAnnotationComposer(
            $db: $db,
            $table: $db.milestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> suspensionsRefs<T extends Object>(
    Expression<T> Function($$SuspensionsTableAnnotationComposer a) f,
  ) {
    final $$SuspensionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.suspensions,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuspensionsTableAnnotationComposer(
            $db: $db,
            $table: $db.suspensions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> projectMediaItemsRefs<T extends Object>(
    Expression<T> Function($$ProjectMediaItemsTableAnnotationComposer a) f,
  ) {
    final $$ProjectMediaItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.projectMediaItems,
          getReferencedColumn: (t) => t.projectId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProjectMediaItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.projectMediaItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProjectsTableTableManager
    extends
        RootTableManager<
          _$BudgetDatabase,
          $ProjectsTable,
          ProjectRow,
          $$ProjectsTableFilterComposer,
          $$ProjectsTableOrderingComposer,
          $$ProjectsTableAnnotationComposer,
          $$ProjectsTableCreateCompanionBuilder,
          $$ProjectsTableUpdateCompanionBuilder,
          (ProjectRow, $$ProjectsTableReferences),
          ProjectRow,
          PrefetchHooks Function({
            bool milestonesRefs,
            bool suspensionsRefs,
            bool projectMediaItemsRefs,
          })
        > {
  $$ProjectsTableTableManager(_$BudgetDatabase db, $ProjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<int> plannedMonthly = const Value.absent(),
                Value<String> createdOn = const Value.absent(),
                Value<String?> resumedOn = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> fundingKind = const Value.absent(),
                Value<int?> fundingValue = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> deadline = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectsCompanion(
                id: id,
                name: name,
                target: target,
                plannedMonthly: plannedMonthly,
                createdOn: createdOn,
                resumedOn: resumedOn,
                status: status,
                fundingKind: fundingKind,
                fundingValue: fundingValue,
                description: description,
                deadline: deadline,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int target,
                required int plannedMonthly,
                required String createdOn,
                Value<String?> resumedOn = const Value.absent(),
                required String status,
                required String fundingKind,
                Value<int?> fundingValue = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> deadline = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectsCompanion.insert(
                id: id,
                name: name,
                target: target,
                plannedMonthly: plannedMonthly,
                createdOn: createdOn,
                resumedOn: resumedOn,
                status: status,
                fundingKind: fundingKind,
                fundingValue: fundingValue,
                description: description,
                deadline: deadline,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectsTable, ProjectRow>(table),
                  $$ProjectsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                milestonesRefs = false,
                suspensionsRefs = false,
                projectMediaItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (milestonesRefs) db.milestones,
                    if (suspensionsRefs) db.suspensions,
                    if (projectMediaItemsRefs) db.projectMediaItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (milestonesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProjectRow,
                          $ProjectsTable,
                          MilestoneRow,
                          $MilestonesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._milestonesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).milestonesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                      if (suspensionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProjectRow,
                          $ProjectsTable,
                          SuspensionRow,
                          $SuspensionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._suspensionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).suspensionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                      if (projectMediaItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProjectRow,
                          $ProjectsTable,
                          MediaRow,
                          $ProjectMediaItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._projectMediaItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).projectMediaItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$BudgetDatabase,
      $ProjectsTable,
      ProjectRow,
      $$ProjectsTableFilterComposer,
      $$ProjectsTableOrderingComposer,
      $$ProjectsTableAnnotationComposer,
      $$ProjectsTableCreateCompanionBuilder,
      $$ProjectsTableUpdateCompanionBuilder,
      (ProjectRow, $$ProjectsTableReferences),
      ProjectRow,
      PrefetchHooks Function({
        bool milestonesRefs,
        bool suspensionsRefs,
        bool projectMediaItemsRefs,
      })
    >;
typedef $$MilestonesTableCreateCompanionBuilder =
    MilestonesCompanion Function({
      required String projectId,
      required int position,
      required String name,
      required int amount,
      Value<int> rowid,
    });
typedef $$MilestonesTableUpdateCompanionBuilder =
    MilestonesCompanion Function({
      Value<String> projectId,
      Value<int> position,
      Value<String> name,
      Value<int> amount,
      Value<int> rowid,
    });

final class $$MilestonesTableReferences
    extends BaseReferences<_$BudgetDatabase, $MilestonesTable, MilestoneRow> {
  $$MilestonesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _projectIdTable(_$BudgetDatabase db) =>
      db.projects.createAlias('milestones__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MilestonesTableFilterComposer
    extends Composer<_$BudgetDatabase, $MilestonesTable> {
  $$MilestonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilestonesTableOrderingComposer
    extends Composer<_$BudgetDatabase, $MilestonesTable> {
  $$MilestonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilestonesTableAnnotationComposer
    extends Composer<_$BudgetDatabase, $MilestonesTable> {
  $$MilestonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilestonesTableTableManager
    extends
        RootTableManager<
          _$BudgetDatabase,
          $MilestonesTable,
          MilestoneRow,
          $$MilestonesTableFilterComposer,
          $$MilestonesTableOrderingComposer,
          $$MilestonesTableAnnotationComposer,
          $$MilestonesTableCreateCompanionBuilder,
          $$MilestonesTableUpdateCompanionBuilder,
          (MilestoneRow, $$MilestonesTableReferences),
          MilestoneRow,
          PrefetchHooks Function({bool projectId})
        > {
  $$MilestonesTableTableManager(_$BudgetDatabase db, $MilestonesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MilestonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MilestonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MilestonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> projectId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MilestonesCompanion(
                projectId: projectId,
                position: position,
                name: name,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String projectId,
                required int position,
                required String name,
                required int amount,
                Value<int> rowid = const Value.absent(),
              }) => MilestonesCompanion.insert(
                projectId: projectId,
                position: position,
                name: name,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MilestonesTable, MilestoneRow>(table),
                  $$MilestonesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectId = false}) {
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
                    if (projectId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.projectId,
                                referencedTable: $$MilestonesTableReferences
                                    ._projectIdTable(db),
                                referencedColumn: $$MilestonesTableReferences
                                    ._projectIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$MilestonesTableProcessedTableManager =
    ProcessedTableManager<
      _$BudgetDatabase,
      $MilestonesTable,
      MilestoneRow,
      $$MilestonesTableFilterComposer,
      $$MilestonesTableOrderingComposer,
      $$MilestonesTableAnnotationComposer,
      $$MilestonesTableCreateCompanionBuilder,
      $$MilestonesTableUpdateCompanionBuilder,
      (MilestoneRow, $$MilestonesTableReferences),
      MilestoneRow,
      PrefetchHooks Function({bool projectId})
    >;
typedef $$ChallengesTableCreateCompanionBuilder =
    ChallengesCompanion Function({
      required String envelopeId,
      required String weekStart,
      required String weekEnd,
      required int reference,
      required int target,
      required String state,
      Value<int> rowid,
    });
typedef $$ChallengesTableUpdateCompanionBuilder =
    ChallengesCompanion Function({
      Value<String> envelopeId,
      Value<String> weekStart,
      Value<String> weekEnd,
      Value<int> reference,
      Value<int> target,
      Value<String> state,
      Value<int> rowid,
    });

class $$ChallengesTableFilterComposer
    extends Composer<_$BudgetDatabase, $ChallengesTable> {
  $$ChallengesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weekEnd => $composableBuilder(
    column: $table.weekEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChallengesTableOrderingComposer
    extends Composer<_$BudgetDatabase, $ChallengesTable> {
  $$ChallengesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekEnd => $composableBuilder(
    column: $table.weekEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChallengesTableAnnotationComposer
    extends Composer<_$BudgetDatabase, $ChallengesTable> {
  $$ChallengesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<String> get weekEnd =>
      $composableBuilder(column: $table.weekEnd, builder: (column) => column);

  GeneratedColumn<int> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);
}

class $$ChallengesTableTableManager
    extends
        RootTableManager<
          _$BudgetDatabase,
          $ChallengesTable,
          ChallengeRow,
          $$ChallengesTableFilterComposer,
          $$ChallengesTableOrderingComposer,
          $$ChallengesTableAnnotationComposer,
          $$ChallengesTableCreateCompanionBuilder,
          $$ChallengesTableUpdateCompanionBuilder,
          (
            ChallengeRow,
            BaseReferences<_$BudgetDatabase, $ChallengesTable, ChallengeRow>,
          ),
          ChallengeRow,
          PrefetchHooks Function()
        > {
  $$ChallengesTableTableManager(_$BudgetDatabase db, $ChallengesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChallengesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChallengesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChallengesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> envelopeId = const Value.absent(),
                Value<String> weekStart = const Value.absent(),
                Value<String> weekEnd = const Value.absent(),
                Value<int> reference = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChallengesCompanion(
                envelopeId: envelopeId,
                weekStart: weekStart,
                weekEnd: weekEnd,
                reference: reference,
                target: target,
                state: state,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String envelopeId,
                required String weekStart,
                required String weekEnd,
                required int reference,
                required int target,
                required String state,
                Value<int> rowid = const Value.absent(),
              }) => ChallengesCompanion.insert(
                envelopeId: envelopeId,
                weekStart: weekStart,
                weekEnd: weekEnd,
                reference: reference,
                target: target,
                state: state,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChallengesTable, ChallengeRow>(table),
                  BaseReferences<
                    _$BudgetDatabase,
                    $ChallengesTable,
                    ChallengeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChallengesTableProcessedTableManager =
    ProcessedTableManager<
      _$BudgetDatabase,
      $ChallengesTable,
      ChallengeRow,
      $$ChallengesTableFilterComposer,
      $$ChallengesTableOrderingComposer,
      $$ChallengesTableAnnotationComposer,
      $$ChallengesTableCreateCompanionBuilder,
      $$ChallengesTableUpdateCompanionBuilder,
      (
        ChallengeRow,
        BaseReferences<_$BudgetDatabase, $ChallengesTable, ChallengeRow>,
      ),
      ChallengeRow,
      PrefetchHooks Function()
    >;
typedef $$AdviceRefusalsTableCreateCompanionBuilder =
    AdviceRefusalsCompanion Function({
      required String key,
      required String refusedOn,
      Value<int> rowid,
    });
typedef $$AdviceRefusalsTableUpdateCompanionBuilder =
    AdviceRefusalsCompanion Function({
      Value<String> key,
      Value<String> refusedOn,
      Value<int> rowid,
    });

class $$AdviceRefusalsTableFilterComposer
    extends Composer<_$BudgetDatabase, $AdviceRefusalsTable> {
  $$AdviceRefusalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refusedOn => $composableBuilder(
    column: $table.refusedOn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AdviceRefusalsTableOrderingComposer
    extends Composer<_$BudgetDatabase, $AdviceRefusalsTable> {
  $$AdviceRefusalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refusedOn => $composableBuilder(
    column: $table.refusedOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AdviceRefusalsTableAnnotationComposer
    extends Composer<_$BudgetDatabase, $AdviceRefusalsTable> {
  $$AdviceRefusalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get refusedOn =>
      $composableBuilder(column: $table.refusedOn, builder: (column) => column);
}

class $$AdviceRefusalsTableTableManager
    extends
        RootTableManager<
          _$BudgetDatabase,
          $AdviceRefusalsTable,
          AdviceRefusalRow,
          $$AdviceRefusalsTableFilterComposer,
          $$AdviceRefusalsTableOrderingComposer,
          $$AdviceRefusalsTableAnnotationComposer,
          $$AdviceRefusalsTableCreateCompanionBuilder,
          $$AdviceRefusalsTableUpdateCompanionBuilder,
          (
            AdviceRefusalRow,
            BaseReferences<
              _$BudgetDatabase,
              $AdviceRefusalsTable,
              AdviceRefusalRow
            >,
          ),
          AdviceRefusalRow,
          PrefetchHooks Function()
        > {
  $$AdviceRefusalsTableTableManager(
    _$BudgetDatabase db,
    $AdviceRefusalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdviceRefusalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdviceRefusalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdviceRefusalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> refusedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdviceRefusalsCompanion(
                key: key,
                refusedOn: refusedOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String refusedOn,
                Value<int> rowid = const Value.absent(),
              }) => AdviceRefusalsCompanion.insert(
                key: key,
                refusedOn: refusedOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdviceRefusalsTable, AdviceRefusalRow>(table),
                  BaseReferences<
                    _$BudgetDatabase,
                    $AdviceRefusalsTable,
                    AdviceRefusalRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AdviceRefusalsTableProcessedTableManager =
    ProcessedTableManager<
      _$BudgetDatabase,
      $AdviceRefusalsTable,
      AdviceRefusalRow,
      $$AdviceRefusalsTableFilterComposer,
      $$AdviceRefusalsTableOrderingComposer,
      $$AdviceRefusalsTableAnnotationComposer,
      $$AdviceRefusalsTableCreateCompanionBuilder,
      $$AdviceRefusalsTableUpdateCompanionBuilder,
      (
        AdviceRefusalRow,
        BaseReferences<
          _$BudgetDatabase,
          $AdviceRefusalsTable,
          AdviceRefusalRow
        >,
      ),
      AdviceRefusalRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      Value<int> id,
      required int startDay,
      Value<String?> closedThrough,
      Value<String?> shownOn,
      Value<String?> shownRule,
      Value<String?> shownTarget,
      Value<int?> shownAmount,
      Value<String?> reconciledOn,
      Value<bool> isLocked,
      Value<bool> hidesAmounts,
      Value<String?> exportedOn,
      Value<String?> backupLaterOn,
      Value<String?> mainProjectId,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<int> id,
      Value<int> startDay,
      Value<String?> closedThrough,
      Value<String?> shownOn,
      Value<String?> shownRule,
      Value<String?> shownTarget,
      Value<int?> shownAmount,
      Value<String?> reconciledOn,
      Value<bool> isLocked,
      Value<bool> hidesAmounts,
      Value<String?> exportedOn,
      Value<String?> backupLaterOn,
      Value<String?> mainProjectId,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$BudgetDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

  ColumnFilters<int> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get closedThrough => $composableBuilder(
    column: $table.closedThrough,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shownOn => $composableBuilder(
    column: $table.shownOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shownRule => $composableBuilder(
    column: $table.shownRule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shownTarget => $composableBuilder(
    column: $table.shownTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shownAmount => $composableBuilder(
    column: $table.shownAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reconciledOn => $composableBuilder(
    column: $table.reconciledOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidesAmounts => $composableBuilder(
    column: $table.hidesAmounts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exportedOn => $composableBuilder(
    column: $table.exportedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backupLaterOn => $composableBuilder(
    column: $table.backupLaterOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mainProjectId => $composableBuilder(
    column: $table.mainProjectId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$BudgetDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

  ColumnOrderings<int> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get closedThrough => $composableBuilder(
    column: $table.closedThrough,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shownOn => $composableBuilder(
    column: $table.shownOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shownRule => $composableBuilder(
    column: $table.shownRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shownTarget => $composableBuilder(
    column: $table.shownTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shownAmount => $composableBuilder(
    column: $table.shownAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reconciledOn => $composableBuilder(
    column: $table.reconciledOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidesAmounts => $composableBuilder(
    column: $table.hidesAmounts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exportedOn => $composableBuilder(
    column: $table.exportedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backupLaterOn => $composableBuilder(
    column: $table.backupLaterOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mainProjectId => $composableBuilder(
    column: $table.mainProjectId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$BudgetDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startDay =>
      $composableBuilder(column: $table.startDay, builder: (column) => column);

  GeneratedColumn<String> get closedThrough => $composableBuilder(
    column: $table.closedThrough,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shownOn =>
      $composableBuilder(column: $table.shownOn, builder: (column) => column);

  GeneratedColumn<String> get shownRule =>
      $composableBuilder(column: $table.shownRule, builder: (column) => column);

  GeneratedColumn<String> get shownTarget => $composableBuilder(
    column: $table.shownTarget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shownAmount => $composableBuilder(
    column: $table.shownAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reconciledOn => $composableBuilder(
    column: $table.reconciledOn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLocked =>
      $composableBuilder(column: $table.isLocked, builder: (column) => column);

  GeneratedColumn<bool> get hidesAmounts => $composableBuilder(
    column: $table.hidesAmounts,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exportedOn => $composableBuilder(
    column: $table.exportedOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get backupLaterOn => $composableBuilder(
    column: $table.backupLaterOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mainProjectId => $composableBuilder(
    column: $table.mainProjectId,
    builder: (column) => column,
  );
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$BudgetDatabase,
          $SettingsTable,
          SettingsRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingsRow,
            BaseReferences<_$BudgetDatabase, $SettingsTable, SettingsRow>,
          ),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$BudgetDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> startDay = const Value.absent(),
                Value<String?> closedThrough = const Value.absent(),
                Value<String?> shownOn = const Value.absent(),
                Value<String?> shownRule = const Value.absent(),
                Value<String?> shownTarget = const Value.absent(),
                Value<int?> shownAmount = const Value.absent(),
                Value<String?> reconciledOn = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
                Value<bool> hidesAmounts = const Value.absent(),
                Value<String?> exportedOn = const Value.absent(),
                Value<String?> backupLaterOn = const Value.absent(),
                Value<String?> mainProjectId = const Value.absent(),
              }) => SettingsCompanion(
                id: id,
                startDay: startDay,
                closedThrough: closedThrough,
                shownOn: shownOn,
                shownRule: shownRule,
                shownTarget: shownTarget,
                shownAmount: shownAmount,
                reconciledOn: reconciledOn,
                isLocked: isLocked,
                hidesAmounts: hidesAmounts,
                exportedOn: exportedOn,
                backupLaterOn: backupLaterOn,
                mainProjectId: mainProjectId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int startDay,
                Value<String?> closedThrough = const Value.absent(),
                Value<String?> shownOn = const Value.absent(),
                Value<String?> shownRule = const Value.absent(),
                Value<String?> shownTarget = const Value.absent(),
                Value<int?> shownAmount = const Value.absent(),
                Value<String?> reconciledOn = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
                Value<bool> hidesAmounts = const Value.absent(),
                Value<String?> exportedOn = const Value.absent(),
                Value<String?> backupLaterOn = const Value.absent(),
                Value<String?> mainProjectId = const Value.absent(),
              }) => SettingsCompanion.insert(
                id: id,
                startDay: startDay,
                closedThrough: closedThrough,
                shownOn: shownOn,
                shownRule: shownRule,
                shownTarget: shownTarget,
                shownAmount: shownAmount,
                reconciledOn: reconciledOn,
                isLocked: isLocked,
                hidesAmounts: hidesAmounts,
                exportedOn: exportedOn,
                backupLaterOn: backupLaterOn,
                mainProjectId: mainProjectId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingsRow>(table),
                  BaseReferences<_$BudgetDatabase, $SettingsTable, SettingsRow>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$BudgetDatabase,
      $SettingsTable,
      SettingsRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (
        SettingsRow,
        BaseReferences<_$BudgetDatabase, $SettingsTable, SettingsRow>,
      ),
      SettingsRow,
      PrefetchHooks Function()
    >;
typedef $$PostponedPurchasesTableCreateCompanionBuilder =
    PostponedPurchasesCompanion Function({
      required String id,
      Value<String?> name,
      required int price,
      required String envelopeId,
      required String remindOn,
      Value<int> rowid,
    });
typedef $$PostponedPurchasesTableUpdateCompanionBuilder =
    PostponedPurchasesCompanion Function({
      Value<String> id,
      Value<String?> name,
      Value<int> price,
      Value<String> envelopeId,
      Value<String> remindOn,
      Value<int> rowid,
    });

class $$PostponedPurchasesTableFilterComposer
    extends Composer<_$BudgetDatabase, $PostponedPurchasesTable> {
  $$PostponedPurchasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remindOn => $composableBuilder(
    column: $table.remindOn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PostponedPurchasesTableOrderingComposer
    extends Composer<_$BudgetDatabase, $PostponedPurchasesTable> {
  $$PostponedPurchasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remindOn => $composableBuilder(
    column: $table.remindOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PostponedPurchasesTableAnnotationComposer
    extends Composer<_$BudgetDatabase, $PostponedPurchasesTable> {
  $$PostponedPurchasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remindOn =>
      $composableBuilder(column: $table.remindOn, builder: (column) => column);
}

class $$PostponedPurchasesTableTableManager
    extends
        RootTableManager<
          _$BudgetDatabase,
          $PostponedPurchasesTable,
          PostponedRow,
          $$PostponedPurchasesTableFilterComposer,
          $$PostponedPurchasesTableOrderingComposer,
          $$PostponedPurchasesTableAnnotationComposer,
          $$PostponedPurchasesTableCreateCompanionBuilder,
          $$PostponedPurchasesTableUpdateCompanionBuilder,
          (
            PostponedRow,
            BaseReferences<
              _$BudgetDatabase,
              $PostponedPurchasesTable,
              PostponedRow
            >,
          ),
          PostponedRow,
          PrefetchHooks Function()
        > {
  $$PostponedPurchasesTableTableManager(
    _$BudgetDatabase db,
    $PostponedPurchasesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PostponedPurchasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PostponedPurchasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PostponedPurchasesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<String> envelopeId = const Value.absent(),
                Value<String> remindOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PostponedPurchasesCompanion(
                id: id,
                name: name,
                price: price,
                envelopeId: envelopeId,
                remindOn: remindOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> name = const Value.absent(),
                required int price,
                required String envelopeId,
                required String remindOn,
                Value<int> rowid = const Value.absent(),
              }) => PostponedPurchasesCompanion.insert(
                id: id,
                name: name,
                price: price,
                envelopeId: envelopeId,
                remindOn: remindOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PostponedPurchasesTable, PostponedRow>(table),
                  BaseReferences<
                    _$BudgetDatabase,
                    $PostponedPurchasesTable,
                    PostponedRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PostponedPurchasesTableProcessedTableManager =
    ProcessedTableManager<
      _$BudgetDatabase,
      $PostponedPurchasesTable,
      PostponedRow,
      $$PostponedPurchasesTableFilterComposer,
      $$PostponedPurchasesTableOrderingComposer,
      $$PostponedPurchasesTableAnnotationComposer,
      $$PostponedPurchasesTableCreateCompanionBuilder,
      $$PostponedPurchasesTableUpdateCompanionBuilder,
      (
        PostponedRow,
        BaseReferences<
          _$BudgetDatabase,
          $PostponedPurchasesTable,
          PostponedRow
        >,
      ),
      PostponedRow,
      PrefetchHooks Function()
    >;
typedef $$UsageEventsTableCreateCompanionBuilder =
    UsageEventsCompanion Function({
      Value<int> seq,
      required String kind,
      required String day,
      Value<int?> millis,
    });
typedef $$UsageEventsTableUpdateCompanionBuilder =
    UsageEventsCompanion Function({
      Value<int> seq,
      Value<String> kind,
      Value<String> day,
      Value<int?> millis,
    });

class $$UsageEventsTableFilterComposer
    extends Composer<_$BudgetDatabase, $UsageEventsTable> {
  $$UsageEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get millis => $composableBuilder(
    column: $table.millis,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsageEventsTableOrderingComposer
    extends Composer<_$BudgetDatabase, $UsageEventsTable> {
  $$UsageEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get millis => $composableBuilder(
    column: $table.millis,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsageEventsTableAnnotationComposer
    extends Composer<_$BudgetDatabase, $UsageEventsTable> {
  $$UsageEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get millis =>
      $composableBuilder(column: $table.millis, builder: (column) => column);
}

class $$UsageEventsTableTableManager
    extends
        RootTableManager<
          _$BudgetDatabase,
          $UsageEventsTable,
          UsageRow,
          $$UsageEventsTableFilterComposer,
          $$UsageEventsTableOrderingComposer,
          $$UsageEventsTableAnnotationComposer,
          $$UsageEventsTableCreateCompanionBuilder,
          $$UsageEventsTableUpdateCompanionBuilder,
          (
            UsageRow,
            BaseReferences<_$BudgetDatabase, $UsageEventsTable, UsageRow>,
          ),
          UsageRow,
          PrefetchHooks Function()
        > {
  $$UsageEventsTableTableManager(_$BudgetDatabase db, $UsageEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsageEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsageEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsageEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int?> millis = const Value.absent(),
              }) => UsageEventsCompanion(
                seq: seq,
                kind: kind,
                day: day,
                millis: millis,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String kind,
                required String day,
                Value<int?> millis = const Value.absent(),
              }) => UsageEventsCompanion.insert(
                seq: seq,
                kind: kind,
                day: day,
                millis: millis,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsageEventsTable, UsageRow>(table),
                  BaseReferences<_$BudgetDatabase, $UsageEventsTable, UsageRow>(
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

typedef $$UsageEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$BudgetDatabase,
      $UsageEventsTable,
      UsageRow,
      $$UsageEventsTableFilterComposer,
      $$UsageEventsTableOrderingComposer,
      $$UsageEventsTableAnnotationComposer,
      $$UsageEventsTableCreateCompanionBuilder,
      $$UsageEventsTableUpdateCompanionBuilder,
      (UsageRow, BaseReferences<_$BudgetDatabase, $UsageEventsTable, UsageRow>),
      UsageRow,
      PrefetchHooks Function()
    >;
typedef $$SuspensionsTableCreateCompanionBuilder =
    SuspensionsCompanion Function({
      required String projectId,
      required String start,
      required String until,
      Value<int> rowid,
    });
typedef $$SuspensionsTableUpdateCompanionBuilder =
    SuspensionsCompanion Function({
      Value<String> projectId,
      Value<String> start,
      Value<String> until,
      Value<int> rowid,
    });

final class $$SuspensionsTableReferences
    extends BaseReferences<_$BudgetDatabase, $SuspensionsTable, SuspensionRow> {
  $$SuspensionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _projectIdTable(_$BudgetDatabase db) =>
      db.projects.createAlias('suspensions__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SuspensionsTableFilterComposer
    extends Composer<_$BudgetDatabase, $SuspensionsTable> {
  $$SuspensionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get until => $composableBuilder(
    column: $table.until,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SuspensionsTableOrderingComposer
    extends Composer<_$BudgetDatabase, $SuspensionsTable> {
  $$SuspensionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get until => $composableBuilder(
    column: $table.until,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SuspensionsTableAnnotationComposer
    extends Composer<_$BudgetDatabase, $SuspensionsTable> {
  $$SuspensionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<String> get until =>
      $composableBuilder(column: $table.until, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SuspensionsTableTableManager
    extends
        RootTableManager<
          _$BudgetDatabase,
          $SuspensionsTable,
          SuspensionRow,
          $$SuspensionsTableFilterComposer,
          $$SuspensionsTableOrderingComposer,
          $$SuspensionsTableAnnotationComposer,
          $$SuspensionsTableCreateCompanionBuilder,
          $$SuspensionsTableUpdateCompanionBuilder,
          (SuspensionRow, $$SuspensionsTableReferences),
          SuspensionRow,
          PrefetchHooks Function({bool projectId})
        > {
  $$SuspensionsTableTableManager(_$BudgetDatabase db, $SuspensionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SuspensionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SuspensionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SuspensionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> projectId = const Value.absent(),
                Value<String> start = const Value.absent(),
                Value<String> until = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SuspensionsCompanion(
                projectId: projectId,
                start: start,
                until: until,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String projectId,
                required String start,
                required String until,
                Value<int> rowid = const Value.absent(),
              }) => SuspensionsCompanion.insert(
                projectId: projectId,
                start: start,
                until: until,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SuspensionsTable, SuspensionRow>(table),
                  $$SuspensionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectId = false}) {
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
                    if (projectId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.projectId,
                                referencedTable: $$SuspensionsTableReferences
                                    ._projectIdTable(db),
                                referencedColumn: $$SuspensionsTableReferences
                                    ._projectIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$SuspensionsTableProcessedTableManager =
    ProcessedTableManager<
      _$BudgetDatabase,
      $SuspensionsTable,
      SuspensionRow,
      $$SuspensionsTableFilterComposer,
      $$SuspensionsTableOrderingComposer,
      $$SuspensionsTableAnnotationComposer,
      $$SuspensionsTableCreateCompanionBuilder,
      $$SuspensionsTableUpdateCompanionBuilder,
      (SuspensionRow, $$SuspensionsTableReferences),
      SuspensionRow,
      PrefetchHooks Function({bool projectId})
    >;
typedef $$ProjectMediaItemsTableCreateCompanionBuilder =
    ProjectMediaItemsCompanion Function({
      required String id,
      required String projectId,
      required String kind,
      required int position,
      Value<int> rowid,
    });
typedef $$ProjectMediaItemsTableUpdateCompanionBuilder =
    ProjectMediaItemsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> kind,
      Value<int> position,
      Value<int> rowid,
    });

final class $$ProjectMediaItemsTableReferences
    extends
        BaseReferences<_$BudgetDatabase, $ProjectMediaItemsTable, MediaRow> {
  $$ProjectMediaItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectsTable _projectIdTable(_$BudgetDatabase db) =>
      db.projects.createAlias('project_media_items__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProjectMediaItemsTableFilterComposer
    extends Composer<_$BudgetDatabase, $ProjectMediaItemsTable> {
  $$ProjectMediaItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProjectMediaItemsTableOrderingComposer
    extends Composer<_$BudgetDatabase, $ProjectMediaItemsTable> {
  $$ProjectMediaItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProjectMediaItemsTableAnnotationComposer
    extends Composer<_$BudgetDatabase, $ProjectMediaItemsTable> {
  $$ProjectMediaItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProjectMediaItemsTableTableManager
    extends
        RootTableManager<
          _$BudgetDatabase,
          $ProjectMediaItemsTable,
          MediaRow,
          $$ProjectMediaItemsTableFilterComposer,
          $$ProjectMediaItemsTableOrderingComposer,
          $$ProjectMediaItemsTableAnnotationComposer,
          $$ProjectMediaItemsTableCreateCompanionBuilder,
          $$ProjectMediaItemsTableUpdateCompanionBuilder,
          (MediaRow, $$ProjectMediaItemsTableReferences),
          MediaRow,
          PrefetchHooks Function({bool projectId})
        > {
  $$ProjectMediaItemsTableTableManager(
    _$BudgetDatabase db,
    $ProjectMediaItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectMediaItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectMediaItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectMediaItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectMediaItemsCompanion(
                id: id,
                projectId: projectId,
                kind: kind,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String kind,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => ProjectMediaItemsCompanion.insert(
                id: id,
                projectId: projectId,
                kind: kind,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectMediaItemsTable, MediaRow>(table),
                  $$ProjectMediaItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectId = false}) {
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
                    if (projectId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.projectId,
                                referencedTable:
                                    $$ProjectMediaItemsTableReferences
                                        ._projectIdTable(db),
                                referencedColumn:
                                    $$ProjectMediaItemsTableReferences
                                        ._projectIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$ProjectMediaItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$BudgetDatabase,
      $ProjectMediaItemsTable,
      MediaRow,
      $$ProjectMediaItemsTableFilterComposer,
      $$ProjectMediaItemsTableOrderingComposer,
      $$ProjectMediaItemsTableAnnotationComposer,
      $$ProjectMediaItemsTableCreateCompanionBuilder,
      $$ProjectMediaItemsTableUpdateCompanionBuilder,
      (MediaRow, $$ProjectMediaItemsTableReferences),
      MediaRow,
      PrefetchHooks Function({bool projectId})
    >;

class $BudgetDatabaseManager {
  final _$BudgetDatabase _db;
  $BudgetDatabaseManager(this._db);
  $$MovementsTableTableManager get movements =>
      $$MovementsTableTableManager(_db, _db.movements);
  $$EnvelopesTableTableManager get envelopes =>
      $$EnvelopesTableTableManager(_db, _db.envelopes);
  $$ReservesTableTableManager get reserves =>
      $$ReservesTableTableManager(_db, _db.reserves);
  $$ProjectsTableTableManager get projects =>
      $$ProjectsTableTableManager(_db, _db.projects);
  $$MilestonesTableTableManager get milestones =>
      $$MilestonesTableTableManager(_db, _db.milestones);
  $$ChallengesTableTableManager get challenges =>
      $$ChallengesTableTableManager(_db, _db.challenges);
  $$AdviceRefusalsTableTableManager get adviceRefusals =>
      $$AdviceRefusalsTableTableManager(_db, _db.adviceRefusals);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$PostponedPurchasesTableTableManager get postponedPurchases =>
      $$PostponedPurchasesTableTableManager(_db, _db.postponedPurchases);
  $$UsageEventsTableTableManager get usageEvents =>
      $$UsageEventsTableTableManager(_db, _db.usageEvents);
  $$SuspensionsTableTableManager get suspensions =>
      $$SuspensionsTableTableManager(_db, _db.suspensions);
  $$ProjectMediaItemsTableTableManager get projectMediaItems =>
      $$ProjectMediaItemsTableTableManager(_db, _db.projectMediaItems);
}
