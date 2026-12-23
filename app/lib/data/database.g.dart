// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $DrugsTable extends Drugs with TableInfo<$DrugsTable, Drug> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DrugsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formMeta = const VerificationMeta('form');
  @override
  late final GeneratedColumn<String> form = GeneratedColumn<String>(
    'form',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 50),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _clearedMeta = const VerificationMeta(
    'cleared',
  );
  @override
  late final GeneratedColumn<bool> cleared = GeneratedColumn<bool>(
    'cleared',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("cleared" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _asNeededMeta = const VerificationMeta(
    'asNeeded',
  );
  @override
  late final GeneratedColumn<bool> asNeeded = GeneratedColumn<bool>(
    'as_needed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("as_needed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _instructionMeta = const VerificationMeta(
    'instruction',
  );
  @override
  late final GeneratedColumn<String> instruction = GeneratedColumn<String>(
    'instruction',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 200),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    form,
    notes,
    active,
    cleared,
    asNeeded,
    instruction,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drugs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Drug> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('form')) {
      context.handle(
        _formMeta,
        form.isAcceptableOrUnknown(data['form']!, _formMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('cleared')) {
      context.handle(
        _clearedMeta,
        cleared.isAcceptableOrUnknown(data['cleared']!, _clearedMeta),
      );
    }
    if (data.containsKey('as_needed')) {
      context.handle(
        _asNeededMeta,
        asNeeded.isAcceptableOrUnknown(data['as_needed']!, _asNeededMeta),
      );
    }
    if (data.containsKey('instruction')) {
      context.handle(
        _instructionMeta,
        instruction.isAcceptableOrUnknown(
          data['instruction']!,
          _instructionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Drug map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Drug(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      form: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      cleared: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}cleared'],
      )!,
      asNeeded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}as_needed'],
      )!,
      instruction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instruction'],
      ),
    );
  }

  @override
  $DrugsTable createAlias(String alias) {
    return $DrugsTable(attachedDatabase, alias);
  }
}

class Drug extends DataClass implements Insertable<Drug> {
  final int id;
  final String name;
  final String? form;
  final String? notes;

  /// Soft delete: history keeps pointing to archived drugs.
  final bool active;

  /// Archived drug taken out of the « Arrêtés » list (deleted or list cleared).
  final bool cleared;

  /// Taken only when needed (paracetamol…): no schedule, doses logged one by one.
  final bool asNeeded;

  /// Specific instruction typed by the user (« pendant le repas », « 3 par jour au
  /// maximum »), for information only: shown as is, never checked or computed.
  final String? instruction;
  const Drug({
    required this.id,
    required this.name,
    this.form,
    this.notes,
    required this.active,
    required this.cleared,
    required this.asNeeded,
    this.instruction,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || form != null) {
      map['form'] = Variable<String>(form);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['active'] = Variable<bool>(active);
    map['cleared'] = Variable<bool>(cleared);
    map['as_needed'] = Variable<bool>(asNeeded);
    if (!nullToAbsent || instruction != null) {
      map['instruction'] = Variable<String>(instruction);
    }
    return map;
  }

  DrugsCompanion toCompanion(bool nullToAbsent) {
    return DrugsCompanion(
      id: Value(id),
      name: Value(name),
      form: form == null && nullToAbsent ? const Value.absent() : Value(form),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      active: Value(active),
      cleared: Value(cleared),
      asNeeded: Value(asNeeded),
      instruction: instruction == null && nullToAbsent
          ? const Value.absent()
          : Value(instruction),
    );
  }

  factory Drug.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Drug(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      form: serializer.fromJson<String?>(json['form']),
      notes: serializer.fromJson<String?>(json['notes']),
      active: serializer.fromJson<bool>(json['active']),
      cleared: serializer.fromJson<bool>(json['cleared']),
      asNeeded: serializer.fromJson<bool>(json['asNeeded']),
      instruction: serializer.fromJson<String?>(json['instruction']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'form': serializer.toJson<String?>(form),
      'notes': serializer.toJson<String?>(notes),
      'active': serializer.toJson<bool>(active),
      'cleared': serializer.toJson<bool>(cleared),
      'asNeeded': serializer.toJson<bool>(asNeeded),
      'instruction': serializer.toJson<String?>(instruction),
    };
  }

  Drug copyWith({
    int? id,
    String? name,
    Value<String?> form = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? active,
    bool? cleared,
    bool? asNeeded,
    Value<String?> instruction = const Value.absent(),
  }) => Drug(
    id: id ?? this.id,
    name: name ?? this.name,
    form: form.present ? form.value : this.form,
    notes: notes.present ? notes.value : this.notes,
    active: active ?? this.active,
    cleared: cleared ?? this.cleared,
    asNeeded: asNeeded ?? this.asNeeded,
    instruction: instruction.present ? instruction.value : this.instruction,
  );
  Drug copyWithCompanion(DrugsCompanion data) {
    return Drug(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      form: data.form.present ? data.form.value : this.form,
      notes: data.notes.present ? data.notes.value : this.notes,
      active: data.active.present ? data.active.value : this.active,
      cleared: data.cleared.present ? data.cleared.value : this.cleared,
      asNeeded: data.asNeeded.present ? data.asNeeded.value : this.asNeeded,
      instruction: data.instruction.present
          ? data.instruction.value
          : this.instruction,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Drug(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('form: $form, ')
          ..write('notes: $notes, ')
          ..write('active: $active, ')
          ..write('cleared: $cleared, ')
          ..write('asNeeded: $asNeeded, ')
          ..write('instruction: $instruction')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    form,
    notes,
    active,
    cleared,
    asNeeded,
    instruction,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Drug &&
          other.id == this.id &&
          other.name == this.name &&
          other.form == this.form &&
          other.notes == this.notes &&
          other.active == this.active &&
          other.cleared == this.cleared &&
          other.asNeeded == this.asNeeded &&
          other.instruction == this.instruction);
}

class DrugsCompanion extends UpdateCompanion<Drug> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> form;
  final Value<String?> notes;
  final Value<bool> active;
  final Value<bool> cleared;
  final Value<bool> asNeeded;
  final Value<String?> instruction;
  const DrugsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.form = const Value.absent(),
    this.notes = const Value.absent(),
    this.active = const Value.absent(),
    this.cleared = const Value.absent(),
    this.asNeeded = const Value.absent(),
    this.instruction = const Value.absent(),
  });
  DrugsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.form = const Value.absent(),
    this.notes = const Value.absent(),
    this.active = const Value.absent(),
    this.cleared = const Value.absent(),
    this.asNeeded = const Value.absent(),
    this.instruction = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Drug> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? form,
    Expression<String>? notes,
    Expression<bool>? active,
    Expression<bool>? cleared,
    Expression<bool>? asNeeded,
    Expression<String>? instruction,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (form != null) 'form': form,
      if (notes != null) 'notes': notes,
      if (active != null) 'active': active,
      if (cleared != null) 'cleared': cleared,
      if (asNeeded != null) 'as_needed': asNeeded,
      if (instruction != null) 'instruction': instruction,
    });
  }

  DrugsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? form,
    Value<String?>? notes,
    Value<bool>? active,
    Value<bool>? cleared,
    Value<bool>? asNeeded,
    Value<String?>? instruction,
  }) {
    return DrugsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      form: form ?? this.form,
      notes: notes ?? this.notes,
      active: active ?? this.active,
      cleared: cleared ?? this.cleared,
      asNeeded: asNeeded ?? this.asNeeded,
      instruction: instruction ?? this.instruction,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (form.present) {
      map['form'] = Variable<String>(form.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (cleared.present) {
      map['cleared'] = Variable<bool>(cleared.value);
    }
    if (asNeeded.present) {
      map['as_needed'] = Variable<bool>(asNeeded.value);
    }
    if (instruction.present) {
      map['instruction'] = Variable<String>(instruction.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DrugsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('form: $form, ')
          ..write('notes: $notes, ')
          ..write('active: $active, ')
          ..write('cleared: $cleared, ')
          ..write('asNeeded: $asNeeded, ')
          ..write('instruction: $instruction')
          ..write(')'))
        .toString();
  }
}

class $DrugBoxesTable extends DrugBoxes
    with TableInfo<$DrugBoxesTable, DrugBox> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DrugBoxesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _drugIdMeta = const VerificationMeta('drugId');
  @override
  late final GeneratedColumn<int> drugId = GeneratedColumn<int>(
    'drug_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES drugs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _strengthMeta = const VerificationMeta(
    'strength',
  );
  @override
  late final GeneratedColumn<String> strength = GeneratedColumn<String>(
    'strength',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 50),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, DateTime> openedOn =
      GeneratedColumn<DateTime>(
        'opened_on',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($DrugBoxesTable.$converteropenedOnn);
  static const VerificationMeta _reserveMeta = const VerificationMeta(
    'reserve',
  );
  @override
  late final GeneratedColumn<String> reserve = GeneratedColumn<String>(
    'reserve',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _splittableMeta = const VerificationMeta(
    'splittable',
  );
  @override
  late final GeneratedColumn<bool> splittable = GeneratedColumn<bool>(
    'splittable',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("splittable" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    drugId,
    strength,
    size,
    openedOn,
    reserve,
    splittable,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drug_boxes';
  @override
  VerificationContext validateIntegrity(
    Insertable<DrugBox> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('drug_id')) {
      context.handle(
        _drugIdMeta,
        drugId.isAcceptableOrUnknown(data['drug_id']!, _drugIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drugIdMeta);
    }
    if (data.containsKey('strength')) {
      context.handle(
        _strengthMeta,
        strength.isAcceptableOrUnknown(data['strength']!, _strengthMeta),
      );
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    }
    if (data.containsKey('reserve')) {
      context.handle(
        _reserveMeta,
        reserve.isAcceptableOrUnknown(data['reserve']!, _reserveMeta),
      );
    }
    if (data.containsKey('splittable')) {
      context.handle(
        _splittableMeta,
        splittable.isAcceptableOrUnknown(data['splittable']!, _splittableMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DrugBox map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DrugBox(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      drugId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}drug_id'],
      )!,
      strength: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strength'],
      ),
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      ),
      openedOn: $DrugBoxesTable.$converteropenedOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}opened_on'],
        ),
      ),
      reserve: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reserve'],
      ),
      splittable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}splittable'],
      ),
    );
  }

  @override
  $DrugBoxesTable createAlias(String alias) {
    return $DrugBoxesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, DateTime> $converteropenedOn =
      const CalendarDay();
  static TypeConverter<DateTime?, DateTime?> $converteropenedOnn =
      NullAwareTypeConverter.wrap($converteropenedOn);
}

class DrugBox extends DataClass implements Insertable<DrugBox> {
  final int id;
  final int drugId;
  final String? strength;

  /// Units (tablets, capsules…) in a box, for the renewal reminder.
  final int? size;

  /// Day the current box was opened.
  final DateTime? openedOn;

  /// Units of each box in reserve, in order ("30,90"); the next one takes over
  /// when the current box ends.
  final String? reserve;

  /// Tablets can be cut in half: from the drug database when they are not
  /// scored (false), otherwise the user's answer; null = not asked yet.
  final bool? splittable;
  const DrugBox({
    required this.id,
    required this.drugId,
    this.strength,
    this.size,
    this.openedOn,
    this.reserve,
    this.splittable,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['drug_id'] = Variable<int>(drugId);
    if (!nullToAbsent || strength != null) {
      map['strength'] = Variable<String>(strength);
    }
    if (!nullToAbsent || size != null) {
      map['size'] = Variable<int>(size);
    }
    if (!nullToAbsent || openedOn != null) {
      map['opened_on'] = Variable<DateTime>(
        $DrugBoxesTable.$converteropenedOnn.toSql(openedOn),
      );
    }
    if (!nullToAbsent || reserve != null) {
      map['reserve'] = Variable<String>(reserve);
    }
    if (!nullToAbsent || splittable != null) {
      map['splittable'] = Variable<bool>(splittable);
    }
    return map;
  }

  DrugBoxesCompanion toCompanion(bool nullToAbsent) {
    return DrugBoxesCompanion(
      id: Value(id),
      drugId: Value(drugId),
      strength: strength == null && nullToAbsent
          ? const Value.absent()
          : Value(strength),
      size: size == null && nullToAbsent ? const Value.absent() : Value(size),
      openedOn: openedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(openedOn),
      reserve: reserve == null && nullToAbsent
          ? const Value.absent()
          : Value(reserve),
      splittable: splittable == null && nullToAbsent
          ? const Value.absent()
          : Value(splittable),
    );
  }

  factory DrugBox.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DrugBox(
      id: serializer.fromJson<int>(json['id']),
      drugId: serializer.fromJson<int>(json['drugId']),
      strength: serializer.fromJson<String?>(json['strength']),
      size: serializer.fromJson<int?>(json['size']),
      openedOn: serializer.fromJson<DateTime?>(json['openedOn']),
      reserve: serializer.fromJson<String?>(json['reserve']),
      splittable: serializer.fromJson<bool?>(json['splittable']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'drugId': serializer.toJson<int>(drugId),
      'strength': serializer.toJson<String?>(strength),
      'size': serializer.toJson<int?>(size),
      'openedOn': serializer.toJson<DateTime?>(openedOn),
      'reserve': serializer.toJson<String?>(reserve),
      'splittable': serializer.toJson<bool?>(splittable),
    };
  }

  DrugBox copyWith({
    int? id,
    int? drugId,
    Value<String?> strength = const Value.absent(),
    Value<int?> size = const Value.absent(),
    Value<DateTime?> openedOn = const Value.absent(),
    Value<String?> reserve = const Value.absent(),
    Value<bool?> splittable = const Value.absent(),
  }) => DrugBox(
    id: id ?? this.id,
    drugId: drugId ?? this.drugId,
    strength: strength.present ? strength.value : this.strength,
    size: size.present ? size.value : this.size,
    openedOn: openedOn.present ? openedOn.value : this.openedOn,
    reserve: reserve.present ? reserve.value : this.reserve,
    splittable: splittable.present ? splittable.value : this.splittable,
  );
  DrugBox copyWithCompanion(DrugBoxesCompanion data) {
    return DrugBox(
      id: data.id.present ? data.id.value : this.id,
      drugId: data.drugId.present ? data.drugId.value : this.drugId,
      strength: data.strength.present ? data.strength.value : this.strength,
      size: data.size.present ? data.size.value : this.size,
      openedOn: data.openedOn.present ? data.openedOn.value : this.openedOn,
      reserve: data.reserve.present ? data.reserve.value : this.reserve,
      splittable: data.splittable.present
          ? data.splittable.value
          : this.splittable,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DrugBox(')
          ..write('id: $id, ')
          ..write('drugId: $drugId, ')
          ..write('strength: $strength, ')
          ..write('size: $size, ')
          ..write('openedOn: $openedOn, ')
          ..write('reserve: $reserve, ')
          ..write('splittable: $splittable')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, drugId, strength, size, openedOn, reserve, splittable);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DrugBox &&
          other.id == this.id &&
          other.drugId == this.drugId &&
          other.strength == this.strength &&
          other.size == this.size &&
          other.openedOn == this.openedOn &&
          other.reserve == this.reserve &&
          other.splittable == this.splittable);
}

class DrugBoxesCompanion extends UpdateCompanion<DrugBox> {
  final Value<int> id;
  final Value<int> drugId;
  final Value<String?> strength;
  final Value<int?> size;
  final Value<DateTime?> openedOn;
  final Value<String?> reserve;
  final Value<bool?> splittable;
  const DrugBoxesCompanion({
    this.id = const Value.absent(),
    this.drugId = const Value.absent(),
    this.strength = const Value.absent(),
    this.size = const Value.absent(),
    this.openedOn = const Value.absent(),
    this.reserve = const Value.absent(),
    this.splittable = const Value.absent(),
  });
  DrugBoxesCompanion.insert({
    this.id = const Value.absent(),
    required int drugId,
    this.strength = const Value.absent(),
    this.size = const Value.absent(),
    this.openedOn = const Value.absent(),
    this.reserve = const Value.absent(),
    this.splittable = const Value.absent(),
  }) : drugId = Value(drugId);
  static Insertable<DrugBox> custom({
    Expression<int>? id,
    Expression<int>? drugId,
    Expression<String>? strength,
    Expression<int>? size,
    Expression<DateTime>? openedOn,
    Expression<String>? reserve,
    Expression<bool>? splittable,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (drugId != null) 'drug_id': drugId,
      if (strength != null) 'strength': strength,
      if (size != null) 'size': size,
      if (openedOn != null) 'opened_on': openedOn,
      if (reserve != null) 'reserve': reserve,
      if (splittable != null) 'splittable': splittable,
    });
  }

  DrugBoxesCompanion copyWith({
    Value<int>? id,
    Value<int>? drugId,
    Value<String?>? strength,
    Value<int?>? size,
    Value<DateTime?>? openedOn,
    Value<String?>? reserve,
    Value<bool?>? splittable,
  }) {
    return DrugBoxesCompanion(
      id: id ?? this.id,
      drugId: drugId ?? this.drugId,
      strength: strength ?? this.strength,
      size: size ?? this.size,
      openedOn: openedOn ?? this.openedOn,
      reserve: reserve ?? this.reserve,
      splittable: splittable ?? this.splittable,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (drugId.present) {
      map['drug_id'] = Variable<int>(drugId.value);
    }
    if (strength.present) {
      map['strength'] = Variable<String>(strength.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (openedOn.present) {
      map['opened_on'] = Variable<DateTime>(
        $DrugBoxesTable.$converteropenedOnn.toSql(openedOn.value),
      );
    }
    if (reserve.present) {
      map['reserve'] = Variable<String>(reserve.value);
    }
    if (splittable.present) {
      map['splittable'] = Variable<bool>(splittable.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DrugBoxesCompanion(')
          ..write('id: $id, ')
          ..write('drugId: $drugId, ')
          ..write('strength: $strength, ')
          ..write('size: $size, ')
          ..write('openedOn: $openedOn, ')
          ..write('reserve: $reserve, ')
          ..write('splittable: $splittable')
          ..write(')'))
        .toString();
  }
}

class $IntakesTable extends Intakes with TableInfo<$IntakesTable, Intake> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IntakesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    check: () => ComparableExpr(minutes).isBetweenValues(0, 1439),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formerTimesMeta = const VerificationMeta(
    'formerTimes',
  );
  @override
  late final GeneratedColumn<String> formerTimes = GeneratedColumn<String>(
    'former_times',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReminderLevel?, String>
  reminderLevel = GeneratedColumn<String>(
    'reminder_level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ReminderLevel?>($IntakesTable.$converterreminderLeveln);
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    label,
    minutes,
    formerTimes,
    createdAt,
    reminderLevel,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'intakes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Intake> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('former_times')) {
      context.handle(
        _formerTimesMeta,
        formerTimes.isAcceptableOrUnknown(
          data['former_times']!,
          _formerTimesMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Intake map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Intake(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
      formerTimes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}former_times'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      reminderLevel: $IntakesTable.$converterreminderLeveln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reminder_level'],
        ),
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $IntakesTable createAlias(String alias) {
    return $IntakesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ReminderLevel, String, String>
  $converterreminderLevel = const EnumNameConverter<ReminderLevel>(
    ReminderLevel.values,
  );
  static JsonTypeConverter2<ReminderLevel?, String?, String?>
  $converterreminderLeveln = JsonTypeConverter2.asNullable(
    $converterreminderLevel,
  );
}

class Intake extends DataClass implements Insertable<Intake> {
  final int id;
  final String label;

  /// Minutes since midnight, local time.
  final int minutes;

  /// Times before the changes of [minutes], see `minutesOn`; null = none.
  final String? formerTimes;

  /// Occurrences before this are ignored; set by [AppDatabase.saveIntake].
  final DateTime? createdAt;

  /// Null = use the global reminder level.
  final ReminderLevel? reminderLevel;
  final bool active;
  const Intake({
    required this.id,
    required this.label,
    required this.minutes,
    this.formerTimes,
    this.createdAt,
    this.reminderLevel,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['label'] = Variable<String>(label);
    map['minutes'] = Variable<int>(minutes);
    if (!nullToAbsent || formerTimes != null) {
      map['former_times'] = Variable<String>(formerTimes);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || reminderLevel != null) {
      map['reminder_level'] = Variable<String>(
        $IntakesTable.$converterreminderLeveln.toSql(reminderLevel),
      );
    }
    map['active'] = Variable<bool>(active);
    return map;
  }

  IntakesCompanion toCompanion(bool nullToAbsent) {
    return IntakesCompanion(
      id: Value(id),
      label: Value(label),
      minutes: Value(minutes),
      formerTimes: formerTimes == null && nullToAbsent
          ? const Value.absent()
          : Value(formerTimes),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      reminderLevel: reminderLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderLevel),
      active: Value(active),
    );
  }

  factory Intake.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Intake(
      id: serializer.fromJson<int>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      minutes: serializer.fromJson<int>(json['minutes']),
      formerTimes: serializer.fromJson<String?>(json['formerTimes']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      reminderLevel: $IntakesTable.$converterreminderLeveln.fromJson(
        serializer.fromJson<String?>(json['reminderLevel']),
      ),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'label': serializer.toJson<String>(label),
      'minutes': serializer.toJson<int>(minutes),
      'formerTimes': serializer.toJson<String?>(formerTimes),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'reminderLevel': serializer.toJson<String?>(
        $IntakesTable.$converterreminderLeveln.toJson(reminderLevel),
      ),
      'active': serializer.toJson<bool>(active),
    };
  }

  Intake copyWith({
    int? id,
    String? label,
    int? minutes,
    Value<String?> formerTimes = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<ReminderLevel?> reminderLevel = const Value.absent(),
    bool? active,
  }) => Intake(
    id: id ?? this.id,
    label: label ?? this.label,
    minutes: minutes ?? this.minutes,
    formerTimes: formerTimes.present ? formerTimes.value : this.formerTimes,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    reminderLevel: reminderLevel.present
        ? reminderLevel.value
        : this.reminderLevel,
    active: active ?? this.active,
  );
  Intake copyWithCompanion(IntakesCompanion data) {
    return Intake(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      formerTimes: data.formerTimes.present
          ? data.formerTimes.value
          : this.formerTimes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      reminderLevel: data.reminderLevel.present
          ? data.reminderLevel.value
          : this.reminderLevel,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Intake(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('minutes: $minutes, ')
          ..write('formerTimes: $formerTimes, ')
          ..write('createdAt: $createdAt, ')
          ..write('reminderLevel: $reminderLevel, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    label,
    minutes,
    formerTimes,
    createdAt,
    reminderLevel,
    active,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Intake &&
          other.id == this.id &&
          other.label == this.label &&
          other.minutes == this.minutes &&
          other.formerTimes == this.formerTimes &&
          other.createdAt == this.createdAt &&
          other.reminderLevel == this.reminderLevel &&
          other.active == this.active);
}

class IntakesCompanion extends UpdateCompanion<Intake> {
  final Value<int> id;
  final Value<String> label;
  final Value<int> minutes;
  final Value<String?> formerTimes;
  final Value<DateTime?> createdAt;
  final Value<ReminderLevel?> reminderLevel;
  final Value<bool> active;
  const IntakesCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.minutes = const Value.absent(),
    this.formerTimes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.reminderLevel = const Value.absent(),
    this.active = const Value.absent(),
  });
  IntakesCompanion.insert({
    this.id = const Value.absent(),
    required String label,
    required int minutes,
    this.formerTimes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.reminderLevel = const Value.absent(),
    this.active = const Value.absent(),
  }) : label = Value(label),
       minutes = Value(minutes);
  static Insertable<Intake> custom({
    Expression<int>? id,
    Expression<String>? label,
    Expression<int>? minutes,
    Expression<String>? formerTimes,
    Expression<DateTime>? createdAt,
    Expression<String>? reminderLevel,
    Expression<bool>? active,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (minutes != null) 'minutes': minutes,
      if (formerTimes != null) 'former_times': formerTimes,
      if (createdAt != null) 'created_at': createdAt,
      if (reminderLevel != null) 'reminder_level': reminderLevel,
      if (active != null) 'active': active,
    });
  }

  IntakesCompanion copyWith({
    Value<int>? id,
    Value<String>? label,
    Value<int>? minutes,
    Value<String?>? formerTimes,
    Value<DateTime?>? createdAt,
    Value<ReminderLevel?>? reminderLevel,
    Value<bool>? active,
  }) {
    return IntakesCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      minutes: minutes ?? this.minutes,
      formerTimes: formerTimes ?? this.formerTimes,
      createdAt: createdAt ?? this.createdAt,
      reminderLevel: reminderLevel ?? this.reminderLevel,
      active: active ?? this.active,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (formerTimes.present) {
      map['former_times'] = Variable<String>(formerTimes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (reminderLevel.present) {
      map['reminder_level'] = Variable<String>(
        $IntakesTable.$converterreminderLeveln.toSql(reminderLevel.value),
      );
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IntakesCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('minutes: $minutes, ')
          ..write('formerTimes: $formerTimes, ')
          ..write('createdAt: $createdAt, ')
          ..write('reminderLevel: $reminderLevel, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }
}

class $IntakeDrugsTable extends IntakeDrugs
    with TableInfo<$IntakeDrugsTable, IntakeDrug> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IntakeDrugsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _intakeIdMeta = const VerificationMeta(
    'intakeId',
  );
  @override
  late final GeneratedColumn<int> intakeId = GeneratedColumn<int>(
    'intake_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES intakes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _drugIdMeta = const VerificationMeta('drugId');
  @override
  late final GeneratedColumn<int> drugId = GeneratedColumn<int>(
    'drug_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES drugs (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _doseMeta = const VerificationMeta('dose');
  @override
  late final GeneratedColumn<String> dose = GeneratedColumn<String>(
    'dose',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdaysMeta = const VerificationMeta(
    'weekdays',
  );
  @override
  late final GeneratedColumn<int> weekdays = GeneratedColumn<int>(
    'weekdays',
    aliasedName,
    false,
    check: () => ComparableExpr(weekdays).isBetweenValues(1, 127),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(127),
  );
  static const VerificationMeta _everyDaysMeta = const VerificationMeta(
    'everyDays',
  );
  @override
  late final GeneratedColumn<int> everyDays = GeneratedColumn<int>(
    'every_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _everyMonthsMeta = const VerificationMeta(
    'everyMonths',
  );
  @override
  late final GeneratedColumn<int> everyMonths = GeneratedColumn<int>(
    'every_months',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayParityMeta = const VerificationMeta(
    'dayParity',
  );
  @override
  late final GeneratedColumn<int> dayParity = GeneratedColumn<int>(
    'day_parity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, DateTime> startOn =
      GeneratedColumn<DateTime>(
        'start_on',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($IntakeDrugsTable.$converterstartOnn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, DateTime> endOn =
      GeneratedColumn<DateTime>(
        'end_on',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($IntakeDrugsTable.$converterendOnn);
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _removedAtMeta = const VerificationMeta(
    'removedAt',
  );
  @override
  late final GeneratedColumn<DateTime> removedAt = GeneratedColumn<DateTime>(
    'removed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    intakeId,
    drugId,
    dose,
    weekdays,
    everyDays,
    everyMonths,
    dayParity,
    startOn,
    endOn,
    addedAt,
    removedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'intake_drugs';
  @override
  VerificationContext validateIntegrity(
    Insertable<IntakeDrug> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('intake_id')) {
      context.handle(
        _intakeIdMeta,
        intakeId.isAcceptableOrUnknown(data['intake_id']!, _intakeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_intakeIdMeta);
    }
    if (data.containsKey('drug_id')) {
      context.handle(
        _drugIdMeta,
        drugId.isAcceptableOrUnknown(data['drug_id']!, _drugIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drugIdMeta);
    }
    if (data.containsKey('dose')) {
      context.handle(
        _doseMeta,
        dose.isAcceptableOrUnknown(data['dose']!, _doseMeta),
      );
    } else if (isInserting) {
      context.missing(_doseMeta);
    }
    if (data.containsKey('weekdays')) {
      context.handle(
        _weekdaysMeta,
        weekdays.isAcceptableOrUnknown(data['weekdays']!, _weekdaysMeta),
      );
    }
    if (data.containsKey('every_days')) {
      context.handle(
        _everyDaysMeta,
        everyDays.isAcceptableOrUnknown(data['every_days']!, _everyDaysMeta),
      );
    }
    if (data.containsKey('every_months')) {
      context.handle(
        _everyMonthsMeta,
        everyMonths.isAcceptableOrUnknown(
          data['every_months']!,
          _everyMonthsMeta,
        ),
      );
    }
    if (data.containsKey('day_parity')) {
      context.handle(
        _dayParityMeta,
        dayParity.isAcceptableOrUnknown(data['day_parity']!, _dayParityMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    if (data.containsKey('removed_at')) {
      context.handle(
        _removedAtMeta,
        removedAt.isAcceptableOrUnknown(data['removed_at']!, _removedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IntakeDrug map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IntakeDrug(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      intakeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intake_id'],
      )!,
      drugId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}drug_id'],
      )!,
      dose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose'],
      )!,
      weekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays'],
      )!,
      everyDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}every_days'],
      ),
      everyMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}every_months'],
      ),
      dayParity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_parity'],
      ),
      startOn: $IntakeDrugsTable.$converterstartOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}start_on'],
        ),
      ),
      endOn: $IntakeDrugsTable.$converterendOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}end_on'],
        ),
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      ),
      removedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}removed_at'],
      ),
    );
  }

  @override
  $IntakeDrugsTable createAlias(String alias) {
    return $IntakeDrugsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, DateTime> $converterstartOn =
      const CalendarDay();
  static TypeConverter<DateTime?, DateTime?> $converterstartOnn =
      NullAwareTypeConverter.wrap($converterstartOn);
  static TypeConverter<DateTime, DateTime> $converterendOn =
      const CalendarDay();
  static TypeConverter<DateTime?, DateTime?> $converterendOnn =
      NullAwareTypeConverter.wrap($converterendOn);
}

class IntakeDrug extends DataClass implements Insertable<IntakeDrug> {
  final int id;
  final int intakeId;
  final int drugId;
  final String dose;

  /// Bit (weekday - 1) set when the drug is due that day; 127 = every day.
  final int weekdays;

  /// Every N days from [startOn] instead of [weekdays].
  final int? everyDays;

  /// Every N months on the day of month of [startOn] instead of [weekdays].
  final int? everyMonths;

  /// Odd (1) or even (2) days of the month instead of [weekdays].
  final int? dayParity;

  /// First day of the drug in this intake, and anchor of [everyDays] / [everyMonths].
  final DateTime? startOn;

  /// Last day of the drug in this intake (a course), included.
  final DateTime? endOn;

  /// When the line started applying (drug joined or line edited); null = since
  /// the intake's creation. Earlier occurrences use the previous line, if any.
  final DateTime? addedAt;

  /// When the line stopped applying (edited or removed); null = current.
  /// Occurrences scheduled before it keep this line.
  final DateTime? removedAt;
  const IntakeDrug({
    required this.id,
    required this.intakeId,
    required this.drugId,
    required this.dose,
    required this.weekdays,
    this.everyDays,
    this.everyMonths,
    this.dayParity,
    this.startOn,
    this.endOn,
    this.addedAt,
    this.removedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['intake_id'] = Variable<int>(intakeId);
    map['drug_id'] = Variable<int>(drugId);
    map['dose'] = Variable<String>(dose);
    map['weekdays'] = Variable<int>(weekdays);
    if (!nullToAbsent || everyDays != null) {
      map['every_days'] = Variable<int>(everyDays);
    }
    if (!nullToAbsent || everyMonths != null) {
      map['every_months'] = Variable<int>(everyMonths);
    }
    if (!nullToAbsent || dayParity != null) {
      map['day_parity'] = Variable<int>(dayParity);
    }
    if (!nullToAbsent || startOn != null) {
      map['start_on'] = Variable<DateTime>(
        $IntakeDrugsTable.$converterstartOnn.toSql(startOn),
      );
    }
    if (!nullToAbsent || endOn != null) {
      map['end_on'] = Variable<DateTime>(
        $IntakeDrugsTable.$converterendOnn.toSql(endOn),
      );
    }
    if (!nullToAbsent || addedAt != null) {
      map['added_at'] = Variable<DateTime>(addedAt);
    }
    if (!nullToAbsent || removedAt != null) {
      map['removed_at'] = Variable<DateTime>(removedAt);
    }
    return map;
  }

  IntakeDrugsCompanion toCompanion(bool nullToAbsent) {
    return IntakeDrugsCompanion(
      id: Value(id),
      intakeId: Value(intakeId),
      drugId: Value(drugId),
      dose: Value(dose),
      weekdays: Value(weekdays),
      everyDays: everyDays == null && nullToAbsent
          ? const Value.absent()
          : Value(everyDays),
      everyMonths: everyMonths == null && nullToAbsent
          ? const Value.absent()
          : Value(everyMonths),
      dayParity: dayParity == null && nullToAbsent
          ? const Value.absent()
          : Value(dayParity),
      startOn: startOn == null && nullToAbsent
          ? const Value.absent()
          : Value(startOn),
      endOn: endOn == null && nullToAbsent
          ? const Value.absent()
          : Value(endOn),
      addedAt: addedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(addedAt),
      removedAt: removedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(removedAt),
    );
  }

  factory IntakeDrug.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IntakeDrug(
      id: serializer.fromJson<int>(json['id']),
      intakeId: serializer.fromJson<int>(json['intakeId']),
      drugId: serializer.fromJson<int>(json['drugId']),
      dose: serializer.fromJson<String>(json['dose']),
      weekdays: serializer.fromJson<int>(json['weekdays']),
      everyDays: serializer.fromJson<int?>(json['everyDays']),
      everyMonths: serializer.fromJson<int?>(json['everyMonths']),
      dayParity: serializer.fromJson<int?>(json['dayParity']),
      startOn: serializer.fromJson<DateTime?>(json['startOn']),
      endOn: serializer.fromJson<DateTime?>(json['endOn']),
      addedAt: serializer.fromJson<DateTime?>(json['addedAt']),
      removedAt: serializer.fromJson<DateTime?>(json['removedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'intakeId': serializer.toJson<int>(intakeId),
      'drugId': serializer.toJson<int>(drugId),
      'dose': serializer.toJson<String>(dose),
      'weekdays': serializer.toJson<int>(weekdays),
      'everyDays': serializer.toJson<int?>(everyDays),
      'everyMonths': serializer.toJson<int?>(everyMonths),
      'dayParity': serializer.toJson<int?>(dayParity),
      'startOn': serializer.toJson<DateTime?>(startOn),
      'endOn': serializer.toJson<DateTime?>(endOn),
      'addedAt': serializer.toJson<DateTime?>(addedAt),
      'removedAt': serializer.toJson<DateTime?>(removedAt),
    };
  }

  IntakeDrug copyWith({
    int? id,
    int? intakeId,
    int? drugId,
    String? dose,
    int? weekdays,
    Value<int?> everyDays = const Value.absent(),
    Value<int?> everyMonths = const Value.absent(),
    Value<int?> dayParity = const Value.absent(),
    Value<DateTime?> startOn = const Value.absent(),
    Value<DateTime?> endOn = const Value.absent(),
    Value<DateTime?> addedAt = const Value.absent(),
    Value<DateTime?> removedAt = const Value.absent(),
  }) => IntakeDrug(
    id: id ?? this.id,
    intakeId: intakeId ?? this.intakeId,
    drugId: drugId ?? this.drugId,
    dose: dose ?? this.dose,
    weekdays: weekdays ?? this.weekdays,
    everyDays: everyDays.present ? everyDays.value : this.everyDays,
    everyMonths: everyMonths.present ? everyMonths.value : this.everyMonths,
    dayParity: dayParity.present ? dayParity.value : this.dayParity,
    startOn: startOn.present ? startOn.value : this.startOn,
    endOn: endOn.present ? endOn.value : this.endOn,
    addedAt: addedAt.present ? addedAt.value : this.addedAt,
    removedAt: removedAt.present ? removedAt.value : this.removedAt,
  );
  IntakeDrug copyWithCompanion(IntakeDrugsCompanion data) {
    return IntakeDrug(
      id: data.id.present ? data.id.value : this.id,
      intakeId: data.intakeId.present ? data.intakeId.value : this.intakeId,
      drugId: data.drugId.present ? data.drugId.value : this.drugId,
      dose: data.dose.present ? data.dose.value : this.dose,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
      everyDays: data.everyDays.present ? data.everyDays.value : this.everyDays,
      everyMonths: data.everyMonths.present
          ? data.everyMonths.value
          : this.everyMonths,
      dayParity: data.dayParity.present ? data.dayParity.value : this.dayParity,
      startOn: data.startOn.present ? data.startOn.value : this.startOn,
      endOn: data.endOn.present ? data.endOn.value : this.endOn,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      removedAt: data.removedAt.present ? data.removedAt.value : this.removedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IntakeDrug(')
          ..write('id: $id, ')
          ..write('intakeId: $intakeId, ')
          ..write('drugId: $drugId, ')
          ..write('dose: $dose, ')
          ..write('weekdays: $weekdays, ')
          ..write('everyDays: $everyDays, ')
          ..write('everyMonths: $everyMonths, ')
          ..write('dayParity: $dayParity, ')
          ..write('startOn: $startOn, ')
          ..write('endOn: $endOn, ')
          ..write('addedAt: $addedAt, ')
          ..write('removedAt: $removedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    intakeId,
    drugId,
    dose,
    weekdays,
    everyDays,
    everyMonths,
    dayParity,
    startOn,
    endOn,
    addedAt,
    removedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IntakeDrug &&
          other.id == this.id &&
          other.intakeId == this.intakeId &&
          other.drugId == this.drugId &&
          other.dose == this.dose &&
          other.weekdays == this.weekdays &&
          other.everyDays == this.everyDays &&
          other.everyMonths == this.everyMonths &&
          other.dayParity == this.dayParity &&
          other.startOn == this.startOn &&
          other.endOn == this.endOn &&
          other.addedAt == this.addedAt &&
          other.removedAt == this.removedAt);
}

class IntakeDrugsCompanion extends UpdateCompanion<IntakeDrug> {
  final Value<int> id;
  final Value<int> intakeId;
  final Value<int> drugId;
  final Value<String> dose;
  final Value<int> weekdays;
  final Value<int?> everyDays;
  final Value<int?> everyMonths;
  final Value<int?> dayParity;
  final Value<DateTime?> startOn;
  final Value<DateTime?> endOn;
  final Value<DateTime?> addedAt;
  final Value<DateTime?> removedAt;
  const IntakeDrugsCompanion({
    this.id = const Value.absent(),
    this.intakeId = const Value.absent(),
    this.drugId = const Value.absent(),
    this.dose = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.everyDays = const Value.absent(),
    this.everyMonths = const Value.absent(),
    this.dayParity = const Value.absent(),
    this.startOn = const Value.absent(),
    this.endOn = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.removedAt = const Value.absent(),
  });
  IntakeDrugsCompanion.insert({
    this.id = const Value.absent(),
    required int intakeId,
    required int drugId,
    required String dose,
    this.weekdays = const Value.absent(),
    this.everyDays = const Value.absent(),
    this.everyMonths = const Value.absent(),
    this.dayParity = const Value.absent(),
    this.startOn = const Value.absent(),
    this.endOn = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.removedAt = const Value.absent(),
  }) : intakeId = Value(intakeId),
       drugId = Value(drugId),
       dose = Value(dose);
  static Insertable<IntakeDrug> custom({
    Expression<int>? id,
    Expression<int>? intakeId,
    Expression<int>? drugId,
    Expression<String>? dose,
    Expression<int>? weekdays,
    Expression<int>? everyDays,
    Expression<int>? everyMonths,
    Expression<int>? dayParity,
    Expression<DateTime>? startOn,
    Expression<DateTime>? endOn,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? removedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (intakeId != null) 'intake_id': intakeId,
      if (drugId != null) 'drug_id': drugId,
      if (dose != null) 'dose': dose,
      if (weekdays != null) 'weekdays': weekdays,
      if (everyDays != null) 'every_days': everyDays,
      if (everyMonths != null) 'every_months': everyMonths,
      if (dayParity != null) 'day_parity': dayParity,
      if (startOn != null) 'start_on': startOn,
      if (endOn != null) 'end_on': endOn,
      if (addedAt != null) 'added_at': addedAt,
      if (removedAt != null) 'removed_at': removedAt,
    });
  }

  IntakeDrugsCompanion copyWith({
    Value<int>? id,
    Value<int>? intakeId,
    Value<int>? drugId,
    Value<String>? dose,
    Value<int>? weekdays,
    Value<int?>? everyDays,
    Value<int?>? everyMonths,
    Value<int?>? dayParity,
    Value<DateTime?>? startOn,
    Value<DateTime?>? endOn,
    Value<DateTime?>? addedAt,
    Value<DateTime?>? removedAt,
  }) {
    return IntakeDrugsCompanion(
      id: id ?? this.id,
      intakeId: intakeId ?? this.intakeId,
      drugId: drugId ?? this.drugId,
      dose: dose ?? this.dose,
      weekdays: weekdays ?? this.weekdays,
      everyDays: everyDays ?? this.everyDays,
      everyMonths: everyMonths ?? this.everyMonths,
      dayParity: dayParity ?? this.dayParity,
      startOn: startOn ?? this.startOn,
      endOn: endOn ?? this.endOn,
      addedAt: addedAt ?? this.addedAt,
      removedAt: removedAt ?? this.removedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (intakeId.present) {
      map['intake_id'] = Variable<int>(intakeId.value);
    }
    if (drugId.present) {
      map['drug_id'] = Variable<int>(drugId.value);
    }
    if (dose.present) {
      map['dose'] = Variable<String>(dose.value);
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<int>(weekdays.value);
    }
    if (everyDays.present) {
      map['every_days'] = Variable<int>(everyDays.value);
    }
    if (everyMonths.present) {
      map['every_months'] = Variable<int>(everyMonths.value);
    }
    if (dayParity.present) {
      map['day_parity'] = Variable<int>(dayParity.value);
    }
    if (startOn.present) {
      map['start_on'] = Variable<DateTime>(
        $IntakeDrugsTable.$converterstartOnn.toSql(startOn.value),
      );
    }
    if (endOn.present) {
      map['end_on'] = Variable<DateTime>(
        $IntakeDrugsTable.$converterendOnn.toSql(endOn.value),
      );
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (removedAt.present) {
      map['removed_at'] = Variable<DateTime>(removedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IntakeDrugsCompanion(')
          ..write('id: $id, ')
          ..write('intakeId: $intakeId, ')
          ..write('drugId: $drugId, ')
          ..write('dose: $dose, ')
          ..write('weekdays: $weekdays, ')
          ..write('everyDays: $everyDays, ')
          ..write('everyMonths: $everyMonths, ')
          ..write('dayParity: $dayParity, ')
          ..write('startOn: $startOn, ')
          ..write('endOn: $endOn, ')
          ..write('addedAt: $addedAt, ')
          ..write('removedAt: $removedAt')
          ..write(')'))
        .toString();
  }
}

class $IntakeBoxesTable extends IntakeBoxes
    with TableInfo<$IntakeBoxesTable, IntakeBox> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IntakeBoxesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _intakeDrugIdMeta = const VerificationMeta(
    'intakeDrugId',
  );
  @override
  late final GeneratedColumn<int> intakeDrugId = GeneratedColumn<int>(
    'intake_drug_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES intake_drugs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _boxIdMeta = const VerificationMeta('boxId');
  @override
  late final GeneratedColumn<int> boxId = GeneratedColumn<int>(
    'box_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES drug_boxes (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<double> units = GeneratedColumn<double>(
    'units',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, intakeDrugId, boxId, units];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'intake_boxes';
  @override
  VerificationContext validateIntegrity(
    Insertable<IntakeBox> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('intake_drug_id')) {
      context.handle(
        _intakeDrugIdMeta,
        intakeDrugId.isAcceptableOrUnknown(
          data['intake_drug_id']!,
          _intakeDrugIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_intakeDrugIdMeta);
    }
    if (data.containsKey('box_id')) {
      context.handle(
        _boxIdMeta,
        boxId.isAcceptableOrUnknown(data['box_id']!, _boxIdMeta),
      );
    } else if (isInserting) {
      context.missing(_boxIdMeta);
    }
    if (data.containsKey('units')) {
      context.handle(
        _unitsMeta,
        units.isAcceptableOrUnknown(data['units']!, _unitsMeta),
      );
    } else if (isInserting) {
      context.missing(_unitsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {intakeDrugId, boxId},
  ];
  @override
  IntakeBox map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IntakeBox(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      intakeDrugId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intake_drug_id'],
      )!,
      boxId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}box_id'],
      )!,
      units: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}units'],
      )!,
    );
  }

  @override
  $IntakeBoxesTable createAlias(String alias) {
    return $IntakeBoxesTable(attachedDatabase, alias);
  }
}

class IntakeBox extends DataClass implements Insertable<IntakeBox> {
  final int id;
  final int intakeDrugId;
  final int boxId;
  final double units;
  const IntakeBox({
    required this.id,
    required this.intakeDrugId,
    required this.boxId,
    required this.units,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['intake_drug_id'] = Variable<int>(intakeDrugId);
    map['box_id'] = Variable<int>(boxId);
    map['units'] = Variable<double>(units);
    return map;
  }

  IntakeBoxesCompanion toCompanion(bool nullToAbsent) {
    return IntakeBoxesCompanion(
      id: Value(id),
      intakeDrugId: Value(intakeDrugId),
      boxId: Value(boxId),
      units: Value(units),
    );
  }

  factory IntakeBox.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IntakeBox(
      id: serializer.fromJson<int>(json['id']),
      intakeDrugId: serializer.fromJson<int>(json['intakeDrugId']),
      boxId: serializer.fromJson<int>(json['boxId']),
      units: serializer.fromJson<double>(json['units']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'intakeDrugId': serializer.toJson<int>(intakeDrugId),
      'boxId': serializer.toJson<int>(boxId),
      'units': serializer.toJson<double>(units),
    };
  }

  IntakeBox copyWith({int? id, int? intakeDrugId, int? boxId, double? units}) =>
      IntakeBox(
        id: id ?? this.id,
        intakeDrugId: intakeDrugId ?? this.intakeDrugId,
        boxId: boxId ?? this.boxId,
        units: units ?? this.units,
      );
  IntakeBox copyWithCompanion(IntakeBoxesCompanion data) {
    return IntakeBox(
      id: data.id.present ? data.id.value : this.id,
      intakeDrugId: data.intakeDrugId.present
          ? data.intakeDrugId.value
          : this.intakeDrugId,
      boxId: data.boxId.present ? data.boxId.value : this.boxId,
      units: data.units.present ? data.units.value : this.units,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IntakeBox(')
          ..write('id: $id, ')
          ..write('intakeDrugId: $intakeDrugId, ')
          ..write('boxId: $boxId, ')
          ..write('units: $units')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, intakeDrugId, boxId, units);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IntakeBox &&
          other.id == this.id &&
          other.intakeDrugId == this.intakeDrugId &&
          other.boxId == this.boxId &&
          other.units == this.units);
}

class IntakeBoxesCompanion extends UpdateCompanion<IntakeBox> {
  final Value<int> id;
  final Value<int> intakeDrugId;
  final Value<int> boxId;
  final Value<double> units;
  const IntakeBoxesCompanion({
    this.id = const Value.absent(),
    this.intakeDrugId = const Value.absent(),
    this.boxId = const Value.absent(),
    this.units = const Value.absent(),
  });
  IntakeBoxesCompanion.insert({
    this.id = const Value.absent(),
    required int intakeDrugId,
    required int boxId,
    required double units,
  }) : intakeDrugId = Value(intakeDrugId),
       boxId = Value(boxId),
       units = Value(units);
  static Insertable<IntakeBox> custom({
    Expression<int>? id,
    Expression<int>? intakeDrugId,
    Expression<int>? boxId,
    Expression<double>? units,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (intakeDrugId != null) 'intake_drug_id': intakeDrugId,
      if (boxId != null) 'box_id': boxId,
      if (units != null) 'units': units,
    });
  }

  IntakeBoxesCompanion copyWith({
    Value<int>? id,
    Value<int>? intakeDrugId,
    Value<int>? boxId,
    Value<double>? units,
  }) {
    return IntakeBoxesCompanion(
      id: id ?? this.id,
      intakeDrugId: intakeDrugId ?? this.intakeDrugId,
      boxId: boxId ?? this.boxId,
      units: units ?? this.units,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (intakeDrugId.present) {
      map['intake_drug_id'] = Variable<int>(intakeDrugId.value);
    }
    if (boxId.present) {
      map['box_id'] = Variable<int>(boxId.value);
    }
    if (units.present) {
      map['units'] = Variable<double>(units.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IntakeBoxesCompanion(')
          ..write('id: $id, ')
          ..write('intakeDrugId: $intakeDrugId, ')
          ..write('boxId: $boxId, ')
          ..write('units: $units')
          ..write(')'))
        .toString();
  }
}

class $HistoryTable extends History
    with TableInfo<$HistoryTable, HistoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _intakeIdMeta = const VerificationMeta(
    'intakeId',
  );
  @override
  late final GeneratedColumn<int> intakeId = GeneratedColumn<int>(
    'intake_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES intakes (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _drugIdMeta = const VerificationMeta('drugId');
  @override
  late final GeneratedColumn<int> drugId = GeneratedColumn<int>(
    'drug_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES drugs (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledAt = GeneratedColumn<DateTime>(
    'scheduled_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doseMeta = const VerificationMeta('dose');
  @override
  late final GeneratedColumn<String> dose = GeneratedColumn<String>(
    'dose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<IntakeStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<IntakeStatus>($HistoryTable.$converterstatus);
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    intakeId,
    drugId,
    scheduledAt,
    dose,
    detail,
    status,
    takenAt,
    note,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'history';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('intake_id')) {
      context.handle(
        _intakeIdMeta,
        intakeId.isAcceptableOrUnknown(data['intake_id']!, _intakeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_intakeIdMeta);
    }
    if (data.containsKey('drug_id')) {
      context.handle(
        _drugIdMeta,
        drugId.isAcceptableOrUnknown(data['drug_id']!, _drugIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drugIdMeta);
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(
          data['scheduled_at']!,
          _scheduledAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledAtMeta);
    }
    if (data.containsKey('dose')) {
      context.handle(
        _doseMeta,
        dose.isAcceptableOrUnknown(data['dose']!, _doseMeta),
      );
    } else if (isInserting) {
      context.missing(_doseMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {intakeId, drugId, scheduledAt},
  ];
  @override
  HistoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      intakeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intake_id'],
      )!,
      drugId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}drug_id'],
      )!,
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_at'],
      )!,
      dose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
      status: $HistoryTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}taken_at'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $HistoryTable createAlias(String alias) {
    return $HistoryTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<IntakeStatus, String, String> $converterstatus =
      const EnumNameConverter<IntakeStatus>(IntakeStatus.values);
}

class HistoryEntry extends DataClass implements Insertable<HistoryEntry> {
  final int id;
  final int intakeId;
  final int drugId;

  /// Scheduled local date-time of the occurrence.
  final DateTime scheduledAt;

  /// Dose at the time of the occurrence, kept if the intake changes later.
  final String dose;

  /// Units per box at that time ("1 × 5 mg + 2 × 1 mg"), null when not detailed.
  final String? detail;
  final IntakeStatus status;

  /// Actual intake time when taken (may differ from [scheduledAt]).
  final DateTime? takenAt;

  /// Optional free text entered when settling a missed intake.
  final String? note;
  final DateTime recordedAt;
  const HistoryEntry({
    required this.id,
    required this.intakeId,
    required this.drugId,
    required this.scheduledAt,
    required this.dose,
    this.detail,
    required this.status,
    this.takenAt,
    this.note,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['intake_id'] = Variable<int>(intakeId);
    map['drug_id'] = Variable<int>(drugId);
    map['scheduled_at'] = Variable<DateTime>(scheduledAt);
    map['dose'] = Variable<String>(dose);
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    {
      map['status'] = Variable<String>(
        $HistoryTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || takenAt != null) {
      map['taken_at'] = Variable<DateTime>(takenAt);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  HistoryCompanion toCompanion(bool nullToAbsent) {
    return HistoryCompanion(
      id: Value(id),
      intakeId: Value(intakeId),
      drugId: Value(drugId),
      scheduledAt: Value(scheduledAt),
      dose: Value(dose),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
      status: Value(status),
      takenAt: takenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(takenAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      recordedAt: Value(recordedAt),
    );
  }

  factory HistoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoryEntry(
      id: serializer.fromJson<int>(json['id']),
      intakeId: serializer.fromJson<int>(json['intakeId']),
      drugId: serializer.fromJson<int>(json['drugId']),
      scheduledAt: serializer.fromJson<DateTime>(json['scheduledAt']),
      dose: serializer.fromJson<String>(json['dose']),
      detail: serializer.fromJson<String?>(json['detail']),
      status: $HistoryTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      takenAt: serializer.fromJson<DateTime?>(json['takenAt']),
      note: serializer.fromJson<String?>(json['note']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'intakeId': serializer.toJson<int>(intakeId),
      'drugId': serializer.toJson<int>(drugId),
      'scheduledAt': serializer.toJson<DateTime>(scheduledAt),
      'dose': serializer.toJson<String>(dose),
      'detail': serializer.toJson<String?>(detail),
      'status': serializer.toJson<String>(
        $HistoryTable.$converterstatus.toJson(status),
      ),
      'takenAt': serializer.toJson<DateTime?>(takenAt),
      'note': serializer.toJson<String?>(note),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  HistoryEntry copyWith({
    int? id,
    int? intakeId,
    int? drugId,
    DateTime? scheduledAt,
    String? dose,
    Value<String?> detail = const Value.absent(),
    IntakeStatus? status,
    Value<DateTime?> takenAt = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? recordedAt,
  }) => HistoryEntry(
    id: id ?? this.id,
    intakeId: intakeId ?? this.intakeId,
    drugId: drugId ?? this.drugId,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    dose: dose ?? this.dose,
    detail: detail.present ? detail.value : this.detail,
    status: status ?? this.status,
    takenAt: takenAt.present ? takenAt.value : this.takenAt,
    note: note.present ? note.value : this.note,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  HistoryEntry copyWithCompanion(HistoryCompanion data) {
    return HistoryEntry(
      id: data.id.present ? data.id.value : this.id,
      intakeId: data.intakeId.present ? data.intakeId.value : this.intakeId,
      drugId: data.drugId.present ? data.drugId.value : this.drugId,
      scheduledAt: data.scheduledAt.present
          ? data.scheduledAt.value
          : this.scheduledAt,
      dose: data.dose.present ? data.dose.value : this.dose,
      detail: data.detail.present ? data.detail.value : this.detail,
      status: data.status.present ? data.status.value : this.status,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      note: data.note.present ? data.note.value : this.note,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoryEntry(')
          ..write('id: $id, ')
          ..write('intakeId: $intakeId, ')
          ..write('drugId: $drugId, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('dose: $dose, ')
          ..write('detail: $detail, ')
          ..write('status: $status, ')
          ..write('takenAt: $takenAt, ')
          ..write('note: $note, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    intakeId,
    drugId,
    scheduledAt,
    dose,
    detail,
    status,
    takenAt,
    note,
    recordedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoryEntry &&
          other.id == this.id &&
          other.intakeId == this.intakeId &&
          other.drugId == this.drugId &&
          other.scheduledAt == this.scheduledAt &&
          other.dose == this.dose &&
          other.detail == this.detail &&
          other.status == this.status &&
          other.takenAt == this.takenAt &&
          other.note == this.note &&
          other.recordedAt == this.recordedAt);
}

class HistoryCompanion extends UpdateCompanion<HistoryEntry> {
  final Value<int> id;
  final Value<int> intakeId;
  final Value<int> drugId;
  final Value<DateTime> scheduledAt;
  final Value<String> dose;
  final Value<String?> detail;
  final Value<IntakeStatus> status;
  final Value<DateTime?> takenAt;
  final Value<String?> note;
  final Value<DateTime> recordedAt;
  const HistoryCompanion({
    this.id = const Value.absent(),
    this.intakeId = const Value.absent(),
    this.drugId = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.dose = const Value.absent(),
    this.detail = const Value.absent(),
    this.status = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.note = const Value.absent(),
    this.recordedAt = const Value.absent(),
  });
  HistoryCompanion.insert({
    this.id = const Value.absent(),
    required int intakeId,
    required int drugId,
    required DateTime scheduledAt,
    required String dose,
    this.detail = const Value.absent(),
    required IntakeStatus status,
    this.takenAt = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime recordedAt,
  }) : intakeId = Value(intakeId),
       drugId = Value(drugId),
       scheduledAt = Value(scheduledAt),
       dose = Value(dose),
       status = Value(status),
       recordedAt = Value(recordedAt);
  static Insertable<HistoryEntry> custom({
    Expression<int>? id,
    Expression<int>? intakeId,
    Expression<int>? drugId,
    Expression<DateTime>? scheduledAt,
    Expression<String>? dose,
    Expression<String>? detail,
    Expression<String>? status,
    Expression<DateTime>? takenAt,
    Expression<String>? note,
    Expression<DateTime>? recordedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (intakeId != null) 'intake_id': intakeId,
      if (drugId != null) 'drug_id': drugId,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (dose != null) 'dose': dose,
      if (detail != null) 'detail': detail,
      if (status != null) 'status': status,
      if (takenAt != null) 'taken_at': takenAt,
      if (note != null) 'note': note,
      if (recordedAt != null) 'recorded_at': recordedAt,
    });
  }

  HistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? intakeId,
    Value<int>? drugId,
    Value<DateTime>? scheduledAt,
    Value<String>? dose,
    Value<String?>? detail,
    Value<IntakeStatus>? status,
    Value<DateTime?>? takenAt,
    Value<String?>? note,
    Value<DateTime>? recordedAt,
  }) {
    return HistoryCompanion(
      id: id ?? this.id,
      intakeId: intakeId ?? this.intakeId,
      drugId: drugId ?? this.drugId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      dose: dose ?? this.dose,
      detail: detail ?? this.detail,
      status: status ?? this.status,
      takenAt: takenAt ?? this.takenAt,
      note: note ?? this.note,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (intakeId.present) {
      map['intake_id'] = Variable<int>(intakeId.value);
    }
    if (drugId.present) {
      map['drug_id'] = Variable<int>(drugId.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt.value);
    }
    if (dose.present) {
      map['dose'] = Variable<String>(dose.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $HistoryTable.$converterstatus.toSql(status.value),
      );
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoryCompanion(')
          ..write('id: $id, ')
          ..write('intakeId: $intakeId, ')
          ..write('drugId: $drugId, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('dose: $dose, ')
          ..write('detail: $detail, ')
          ..write('status: $status, ')
          ..write('takenAt: $takenAt, ')
          ..write('note: $note, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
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
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MeasurementsTable extends Measurements
    with TableInfo<$MeasurementsTable, Measurement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _parameterMeta = const VerificationMeta(
    'parameter',
  );
  @override
  late final GeneratedColumn<String> parameter = GeneratedColumn<String>(
    'parameter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _value2Meta = const VerificationMeta('value2');
  @override
  late final GeneratedColumn<double> value2 = GeneratedColumn<double>(
    'value2',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _measuredAtMeta = const VerificationMeta(
    'measuredAt',
  );
  @override
  late final GeneratedColumn<DateTime> measuredAt = GeneratedColumn<DateTime>(
    'measured_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    parameter,
    value,
    value2,
    measuredAt,
    note,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Measurement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('parameter')) {
      context.handle(
        _parameterMeta,
        parameter.isAcceptableOrUnknown(data['parameter']!, _parameterMeta),
      );
    } else if (isInserting) {
      context.missing(_parameterMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('value2')) {
      context.handle(
        _value2Meta,
        value2.isAcceptableOrUnknown(data['value2']!, _value2Meta),
      );
    }
    if (data.containsKey('measured_at')) {
      context.handle(
        _measuredAtMeta,
        measuredAt.isAcceptableOrUnknown(data['measured_at']!, _measuredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_measuredAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Measurement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Measurement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      parameter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parameter'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      value2: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value2'],
      ),
      measuredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}measured_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $MeasurementsTable createAlias(String alias) {
    return $MeasurementsTable(attachedDatabase, alias);
  }
}

class Measurement extends DataClass implements Insertable<Measurement> {
  final int id;

  /// [Parameter.key]: catalog key or `custom.<id>`.
  final String parameter;
  final double value;

  /// Diastolic pressure for blood pressure, null otherwise.
  final double? value2;
  final DateTime measuredAt;
  final String? note;
  final DateTime recordedAt;
  const Measurement({
    required this.id,
    required this.parameter,
    required this.value,
    this.value2,
    required this.measuredAt,
    this.note,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['parameter'] = Variable<String>(parameter);
    map['value'] = Variable<double>(value);
    if (!nullToAbsent || value2 != null) {
      map['value2'] = Variable<double>(value2);
    }
    map['measured_at'] = Variable<DateTime>(measuredAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  MeasurementsCompanion toCompanion(bool nullToAbsent) {
    return MeasurementsCompanion(
      id: Value(id),
      parameter: Value(parameter),
      value: Value(value),
      value2: value2 == null && nullToAbsent
          ? const Value.absent()
          : Value(value2),
      measuredAt: Value(measuredAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      recordedAt: Value(recordedAt),
    );
  }

  factory Measurement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Measurement(
      id: serializer.fromJson<int>(json['id']),
      parameter: serializer.fromJson<String>(json['parameter']),
      value: serializer.fromJson<double>(json['value']),
      value2: serializer.fromJson<double?>(json['value2']),
      measuredAt: serializer.fromJson<DateTime>(json['measuredAt']),
      note: serializer.fromJson<String?>(json['note']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'parameter': serializer.toJson<String>(parameter),
      'value': serializer.toJson<double>(value),
      'value2': serializer.toJson<double?>(value2),
      'measuredAt': serializer.toJson<DateTime>(measuredAt),
      'note': serializer.toJson<String?>(note),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  Measurement copyWith({
    int? id,
    String? parameter,
    double? value,
    Value<double?> value2 = const Value.absent(),
    DateTime? measuredAt,
    Value<String?> note = const Value.absent(),
    DateTime? recordedAt,
  }) => Measurement(
    id: id ?? this.id,
    parameter: parameter ?? this.parameter,
    value: value ?? this.value,
    value2: value2.present ? value2.value : this.value2,
    measuredAt: measuredAt ?? this.measuredAt,
    note: note.present ? note.value : this.note,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  Measurement copyWithCompanion(MeasurementsCompanion data) {
    return Measurement(
      id: data.id.present ? data.id.value : this.id,
      parameter: data.parameter.present ? data.parameter.value : this.parameter,
      value: data.value.present ? data.value.value : this.value,
      value2: data.value2.present ? data.value2.value : this.value2,
      measuredAt: data.measuredAt.present
          ? data.measuredAt.value
          : this.measuredAt,
      note: data.note.present ? data.note.value : this.note,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Measurement(')
          ..write('id: $id, ')
          ..write('parameter: $parameter, ')
          ..write('value: $value, ')
          ..write('value2: $value2, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('note: $note, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, parameter, value, value2, measuredAt, note, recordedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Measurement &&
          other.id == this.id &&
          other.parameter == this.parameter &&
          other.value == this.value &&
          other.value2 == this.value2 &&
          other.measuredAt == this.measuredAt &&
          other.note == this.note &&
          other.recordedAt == this.recordedAt);
}

class MeasurementsCompanion extends UpdateCompanion<Measurement> {
  final Value<int> id;
  final Value<String> parameter;
  final Value<double> value;
  final Value<double?> value2;
  final Value<DateTime> measuredAt;
  final Value<String?> note;
  final Value<DateTime> recordedAt;
  const MeasurementsCompanion({
    this.id = const Value.absent(),
    this.parameter = const Value.absent(),
    this.value = const Value.absent(),
    this.value2 = const Value.absent(),
    this.measuredAt = const Value.absent(),
    this.note = const Value.absent(),
    this.recordedAt = const Value.absent(),
  });
  MeasurementsCompanion.insert({
    this.id = const Value.absent(),
    required String parameter,
    required double value,
    this.value2 = const Value.absent(),
    required DateTime measuredAt,
    this.note = const Value.absent(),
    required DateTime recordedAt,
  }) : parameter = Value(parameter),
       value = Value(value),
       measuredAt = Value(measuredAt),
       recordedAt = Value(recordedAt);
  static Insertable<Measurement> custom({
    Expression<int>? id,
    Expression<String>? parameter,
    Expression<double>? value,
    Expression<double>? value2,
    Expression<DateTime>? measuredAt,
    Expression<String>? note,
    Expression<DateTime>? recordedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (parameter != null) 'parameter': parameter,
      if (value != null) 'value': value,
      if (value2 != null) 'value2': value2,
      if (measuredAt != null) 'measured_at': measuredAt,
      if (note != null) 'note': note,
      if (recordedAt != null) 'recorded_at': recordedAt,
    });
  }

  MeasurementsCompanion copyWith({
    Value<int>? id,
    Value<String>? parameter,
    Value<double>? value,
    Value<double?>? value2,
    Value<DateTime>? measuredAt,
    Value<String?>? note,
    Value<DateTime>? recordedAt,
  }) {
    return MeasurementsCompanion(
      id: id ?? this.id,
      parameter: parameter ?? this.parameter,
      value: value ?? this.value,
      value2: value2 ?? this.value2,
      measuredAt: measuredAt ?? this.measuredAt,
      note: note ?? this.note,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (parameter.present) {
      map['parameter'] = Variable<String>(parameter.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (value2.present) {
      map['value2'] = Variable<double>(value2.value);
    }
    if (measuredAt.present) {
      map['measured_at'] = Variable<DateTime>(measuredAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('parameter: $parameter, ')
          ..write('value: $value, ')
          ..write('value2: $value2, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('note: $note, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }
}

class $CustomParametersTable extends CustomParameters
    with TableInfo<$CustomParametersTable, CustomParameter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomParametersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ParameterKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ParameterKind>($CustomParametersTable.$converterkind);
  static const VerificationMeta _twoValuesMeta = const VerificationMeta(
    'twoValues',
  );
  @override
  late final GeneratedColumn<bool> twoValues = GeneratedColumn<bool>(
    'two_values',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("two_values" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, unit, kind, twoValues];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_parameters';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomParameter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('two_values')) {
      context.handle(
        _twoValuesMeta,
        twoValues.isAcceptableOrUnknown(data['two_values']!, _twoValuesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomParameter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomParameter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      kind: $CustomParametersTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      twoValues: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}two_values'],
      )!,
    );
  }

  @override
  $CustomParametersTable createAlias(String alias) {
    return $CustomParametersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ParameterKind, String, String> $converterkind =
      const EnumNameConverter<ParameterKind>(ParameterKind.values);
}

class CustomParameter extends DataClass implements Insertable<CustomParameter> {
  final int id;
  final String name;
  final String unit;
  final ParameterKind kind;
  final bool twoValues;
  const CustomParameter({
    required this.id,
    required this.name,
    required this.unit,
    required this.kind,
    required this.twoValues,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['unit'] = Variable<String>(unit);
    {
      map['kind'] = Variable<String>(
        $CustomParametersTable.$converterkind.toSql(kind),
      );
    }
    map['two_values'] = Variable<bool>(twoValues);
    return map;
  }

  CustomParametersCompanion toCompanion(bool nullToAbsent) {
    return CustomParametersCompanion(
      id: Value(id),
      name: Value(name),
      unit: Value(unit),
      kind: Value(kind),
      twoValues: Value(twoValues),
    );
  }

  factory CustomParameter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomParameter(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      unit: serializer.fromJson<String>(json['unit']),
      kind: $CustomParametersTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      twoValues: serializer.fromJson<bool>(json['twoValues']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'unit': serializer.toJson<String>(unit),
      'kind': serializer.toJson<String>(
        $CustomParametersTable.$converterkind.toJson(kind),
      ),
      'twoValues': serializer.toJson<bool>(twoValues),
    };
  }

  CustomParameter copyWith({
    int? id,
    String? name,
    String? unit,
    ParameterKind? kind,
    bool? twoValues,
  }) => CustomParameter(
    id: id ?? this.id,
    name: name ?? this.name,
    unit: unit ?? this.unit,
    kind: kind ?? this.kind,
    twoValues: twoValues ?? this.twoValues,
  );
  CustomParameter copyWithCompanion(CustomParametersCompanion data) {
    return CustomParameter(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      unit: data.unit.present ? data.unit.value : this.unit,
      kind: data.kind.present ? data.kind.value : this.kind,
      twoValues: data.twoValues.present ? data.twoValues.value : this.twoValues,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomParameter(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('unit: $unit, ')
          ..write('kind: $kind, ')
          ..write('twoValues: $twoValues')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, unit, kind, twoValues);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomParameter &&
          other.id == this.id &&
          other.name == this.name &&
          other.unit == this.unit &&
          other.kind == this.kind &&
          other.twoValues == this.twoValues);
}

class CustomParametersCompanion extends UpdateCompanion<CustomParameter> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> unit;
  final Value<ParameterKind> kind;
  final Value<bool> twoValues;
  const CustomParametersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.unit = const Value.absent(),
    this.kind = const Value.absent(),
    this.twoValues = const Value.absent(),
  });
  CustomParametersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String unit,
    required ParameterKind kind,
    this.twoValues = const Value.absent(),
  }) : name = Value(name),
       unit = Value(unit),
       kind = Value(kind);
  static Insertable<CustomParameter> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? unit,
    Expression<String>? kind,
    Expression<bool>? twoValues,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (unit != null) 'unit': unit,
      if (kind != null) 'kind': kind,
      if (twoValues != null) 'two_values': twoValues,
    });
  }

  CustomParametersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? unit,
    Value<ParameterKind>? kind,
    Value<bool>? twoValues,
  }) {
    return CustomParametersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      kind: kind ?? this.kind,
      twoValues: twoValues ?? this.twoValues,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $CustomParametersTable.$converterkind.toSql(kind.value),
      );
    }
    if (twoValues.present) {
      map['two_values'] = Variable<bool>(twoValues.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomParametersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('unit: $unit, ')
          ..write('kind: $kind, ')
          ..write('twoValues: $twoValues')
          ..write(')'))
        .toString();
  }
}

class $AppointmentsTable extends Appointments
    with TableInfo<$AppointmentsTable, Appointment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppointmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AppointmentKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AppointmentKind>($AppointmentsTable.$converterkind);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 100),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 200),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindersMeta = const VerificationMeta(
    'reminders',
  );
  @override
  late final GeneratedColumn<String> reminders = GeneratedColumn<String>(
    'reminders',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _beforeIntakeMeta = const VerificationMeta(
    'beforeIntake',
  );
  @override
  late final GeneratedColumn<bool> beforeIntake = GeneratedColumn<bool>(
    'before_intake',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("before_intake" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _resultsHandledMeta = const VerificationMeta(
    'resultsHandled',
  );
  @override
  late final GeneratedColumn<bool> resultsHandled = GeneratedColumn<bool>(
    'results_handled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("results_handled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    title,
    at,
    place,
    notes,
    reminders,
    beforeIntake,
    resultsHandled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'appointments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Appointment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('reminders')) {
      context.handle(
        _remindersMeta,
        reminders.isAcceptableOrUnknown(data['reminders']!, _remindersMeta),
      );
    } else if (isInserting) {
      context.missing(_remindersMeta);
    }
    if (data.containsKey('before_intake')) {
      context.handle(
        _beforeIntakeMeta,
        beforeIntake.isAcceptableOrUnknown(
          data['before_intake']!,
          _beforeIntakeMeta,
        ),
      );
    }
    if (data.containsKey('results_handled')) {
      context.handle(
        _resultsHandledMeta,
        resultsHandled.isAcceptableOrUnknown(
          data['results_handled']!,
          _resultsHandledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Appointment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Appointment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: $AppointmentsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      reminders: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminders'],
      )!,
      beforeIntake: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}before_intake'],
      )!,
      resultsHandled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}results_handled'],
      )!,
    );
  }

  @override
  $AppointmentsTable createAlias(String alias) {
    return $AppointmentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AppointmentKind, String, String> $converterkind =
      const EnumNameConverter<AppointmentKind>(AppointmentKind.values);
}

class Appointment extends DataClass implements Insertable<Appointment> {
  final int id;
  final AppointmentKind kind;
  final String? title;
  final DateTime at;
  final String? place;
  final String? notes;

  /// Reminder offsets in minutes before [at], comma-separated.
  final String reminders;

  /// Blood test to be drawn before the day's first intake.
  final bool beforeIntake;

  /// Results entered, or dismissed by the user (blood tests).
  final bool resultsHandled;
  const Appointment({
    required this.id,
    required this.kind,
    this.title,
    required this.at,
    this.place,
    this.notes,
    required this.reminders,
    required this.beforeIntake,
    required this.resultsHandled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['kind'] = Variable<String>(
        $AppointmentsTable.$converterkind.toSql(kind),
      );
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['at'] = Variable<DateTime>(at);
    if (!nullToAbsent || place != null) {
      map['place'] = Variable<String>(place);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['reminders'] = Variable<String>(reminders);
    map['before_intake'] = Variable<bool>(beforeIntake);
    map['results_handled'] = Variable<bool>(resultsHandled);
    return map;
  }

  AppointmentsCompanion toCompanion(bool nullToAbsent) {
    return AppointmentsCompanion(
      id: Value(id),
      kind: Value(kind),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      at: Value(at),
      place: place == null && nullToAbsent
          ? const Value.absent()
          : Value(place),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      reminders: Value(reminders),
      beforeIntake: Value(beforeIntake),
      resultsHandled: Value(resultsHandled),
    );
  }

  factory Appointment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Appointment(
      id: serializer.fromJson<int>(json['id']),
      kind: $AppointmentsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      title: serializer.fromJson<String?>(json['title']),
      at: serializer.fromJson<DateTime>(json['at']),
      place: serializer.fromJson<String?>(json['place']),
      notes: serializer.fromJson<String?>(json['notes']),
      reminders: serializer.fromJson<String>(json['reminders']),
      beforeIntake: serializer.fromJson<bool>(json['beforeIntake']),
      resultsHandled: serializer.fromJson<bool>(json['resultsHandled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(
        $AppointmentsTable.$converterkind.toJson(kind),
      ),
      'title': serializer.toJson<String?>(title),
      'at': serializer.toJson<DateTime>(at),
      'place': serializer.toJson<String?>(place),
      'notes': serializer.toJson<String?>(notes),
      'reminders': serializer.toJson<String>(reminders),
      'beforeIntake': serializer.toJson<bool>(beforeIntake),
      'resultsHandled': serializer.toJson<bool>(resultsHandled),
    };
  }

  Appointment copyWith({
    int? id,
    AppointmentKind? kind,
    Value<String?> title = const Value.absent(),
    DateTime? at,
    Value<String?> place = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    String? reminders,
    bool? beforeIntake,
    bool? resultsHandled,
  }) => Appointment(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    title: title.present ? title.value : this.title,
    at: at ?? this.at,
    place: place.present ? place.value : this.place,
    notes: notes.present ? notes.value : this.notes,
    reminders: reminders ?? this.reminders,
    beforeIntake: beforeIntake ?? this.beforeIntake,
    resultsHandled: resultsHandled ?? this.resultsHandled,
  );
  Appointment copyWithCompanion(AppointmentsCompanion data) {
    return Appointment(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      at: data.at.present ? data.at.value : this.at,
      place: data.place.present ? data.place.value : this.place,
      notes: data.notes.present ? data.notes.value : this.notes,
      reminders: data.reminders.present ? data.reminders.value : this.reminders,
      beforeIntake: data.beforeIntake.present
          ? data.beforeIntake.value
          : this.beforeIntake,
      resultsHandled: data.resultsHandled.present
          ? data.resultsHandled.value
          : this.resultsHandled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Appointment(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('at: $at, ')
          ..write('place: $place, ')
          ..write('notes: $notes, ')
          ..write('reminders: $reminders, ')
          ..write('beforeIntake: $beforeIntake, ')
          ..write('resultsHandled: $resultsHandled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    title,
    at,
    place,
    notes,
    reminders,
    beforeIntake,
    resultsHandled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Appointment &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.at == this.at &&
          other.place == this.place &&
          other.notes == this.notes &&
          other.reminders == this.reminders &&
          other.beforeIntake == this.beforeIntake &&
          other.resultsHandled == this.resultsHandled);
}

class AppointmentsCompanion extends UpdateCompanion<Appointment> {
  final Value<int> id;
  final Value<AppointmentKind> kind;
  final Value<String?> title;
  final Value<DateTime> at;
  final Value<String?> place;
  final Value<String?> notes;
  final Value<String> reminders;
  final Value<bool> beforeIntake;
  final Value<bool> resultsHandled;
  const AppointmentsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.at = const Value.absent(),
    this.place = const Value.absent(),
    this.notes = const Value.absent(),
    this.reminders = const Value.absent(),
    this.beforeIntake = const Value.absent(),
    this.resultsHandled = const Value.absent(),
  });
  AppointmentsCompanion.insert({
    this.id = const Value.absent(),
    required AppointmentKind kind,
    this.title = const Value.absent(),
    required DateTime at,
    this.place = const Value.absent(),
    this.notes = const Value.absent(),
    required String reminders,
    this.beforeIntake = const Value.absent(),
    this.resultsHandled = const Value.absent(),
  }) : kind = Value(kind),
       at = Value(at),
       reminders = Value(reminders);
  static Insertable<Appointment> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<DateTime>? at,
    Expression<String>? place,
    Expression<String>? notes,
    Expression<String>? reminders,
    Expression<bool>? beforeIntake,
    Expression<bool>? resultsHandled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (at != null) 'at': at,
      if (place != null) 'place': place,
      if (notes != null) 'notes': notes,
      if (reminders != null) 'reminders': reminders,
      if (beforeIntake != null) 'before_intake': beforeIntake,
      if (resultsHandled != null) 'results_handled': resultsHandled,
    });
  }

  AppointmentsCompanion copyWith({
    Value<int>? id,
    Value<AppointmentKind>? kind,
    Value<String?>? title,
    Value<DateTime>? at,
    Value<String?>? place,
    Value<String?>? notes,
    Value<String>? reminders,
    Value<bool>? beforeIntake,
    Value<bool>? resultsHandled,
  }) {
    return AppointmentsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      at: at ?? this.at,
      place: place ?? this.place,
      notes: notes ?? this.notes,
      reminders: reminders ?? this.reminders,
      beforeIntake: beforeIntake ?? this.beforeIntake,
      resultsHandled: resultsHandled ?? this.resultsHandled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $AppointmentsTable.$converterkind.toSql(kind.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (reminders.present) {
      map['reminders'] = Variable<String>(reminders.value);
    }
    if (beforeIntake.present) {
      map['before_intake'] = Variable<bool>(beforeIntake.value);
    }
    if (resultsHandled.present) {
      map['results_handled'] = Variable<bool>(resultsHandled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppointmentsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('at: $at, ')
          ..write('place: $place, ')
          ..write('notes: $notes, ')
          ..write('reminders: $reminders, ')
          ..write('beforeIntake: $beforeIntake, ')
          ..write('resultsHandled: $resultsHandled')
          ..write(')'))
        .toString();
  }
}

class $DoseStepsTable extends DoseSteps
    with TableInfo<$DoseStepsTable, DoseStep> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DoseStepsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _intakeIdMeta = const VerificationMeta(
    'intakeId',
  );
  @override
  late final GeneratedColumn<int> intakeId = GeneratedColumn<int>(
    'intake_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES intakes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _drugIdMeta = const VerificationMeta('drugId');
  @override
  late final GeneratedColumn<int> drugId = GeneratedColumn<int>(
    'drug_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES drugs (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, DateTime> startOn =
      GeneratedColumn<DateTime>(
        'start_on',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DoseStepsTable.$converterstartOn);
  static const VerificationMeta _doseMeta = const VerificationMeta('dose');
  @override
  late final GeneratedColumn<String> dose = GeneratedColumn<String>(
    'dose',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 50),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _partsMeta = const VerificationMeta('parts');
  @override
  late final GeneratedColumn<String> parts = GeneratedColumn<String>(
    'parts',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    intakeId,
    drugId,
    startOn,
    dose,
    parts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dose_steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<DoseStep> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('intake_id')) {
      context.handle(
        _intakeIdMeta,
        intakeId.isAcceptableOrUnknown(data['intake_id']!, _intakeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_intakeIdMeta);
    }
    if (data.containsKey('drug_id')) {
      context.handle(
        _drugIdMeta,
        drugId.isAcceptableOrUnknown(data['drug_id']!, _drugIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drugIdMeta);
    }
    if (data.containsKey('dose')) {
      context.handle(
        _doseMeta,
        dose.isAcceptableOrUnknown(data['dose']!, _doseMeta),
      );
    }
    if (data.containsKey('parts')) {
      context.handle(
        _partsMeta,
        parts.isAcceptableOrUnknown(data['parts']!, _partsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DoseStep map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DoseStep(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      intakeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intake_id'],
      )!,
      drugId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}drug_id'],
      )!,
      startOn: $DoseStepsTable.$converterstartOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}start_on'],
        )!,
      ),
      dose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose'],
      ),
      parts: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parts'],
      ),
    );
  }

  @override
  $DoseStepsTable createAlias(String alias) {
    return $DoseStepsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, DateTime> $converterstartOn =
      const CalendarDay();
}

class DoseStep extends DataClass implements Insertable<DoseStep> {
  final int id;
  final int intakeId;
  final int drugId;
  final DateTime startOn;
  final String? dose;

  /// Units per box ("12:1,13:2" = box id:units), suggested when the plan is saved.
  final String? parts;
  const DoseStep({
    required this.id,
    required this.intakeId,
    required this.drugId,
    required this.startOn,
    this.dose,
    this.parts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['intake_id'] = Variable<int>(intakeId);
    map['drug_id'] = Variable<int>(drugId);
    {
      map['start_on'] = Variable<DateTime>(
        $DoseStepsTable.$converterstartOn.toSql(startOn),
      );
    }
    if (!nullToAbsent || dose != null) {
      map['dose'] = Variable<String>(dose);
    }
    if (!nullToAbsent || parts != null) {
      map['parts'] = Variable<String>(parts);
    }
    return map;
  }

  DoseStepsCompanion toCompanion(bool nullToAbsent) {
    return DoseStepsCompanion(
      id: Value(id),
      intakeId: Value(intakeId),
      drugId: Value(drugId),
      startOn: Value(startOn),
      dose: dose == null && nullToAbsent ? const Value.absent() : Value(dose),
      parts: parts == null && nullToAbsent
          ? const Value.absent()
          : Value(parts),
    );
  }

  factory DoseStep.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DoseStep(
      id: serializer.fromJson<int>(json['id']),
      intakeId: serializer.fromJson<int>(json['intakeId']),
      drugId: serializer.fromJson<int>(json['drugId']),
      startOn: serializer.fromJson<DateTime>(json['startOn']),
      dose: serializer.fromJson<String?>(json['dose']),
      parts: serializer.fromJson<String?>(json['parts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'intakeId': serializer.toJson<int>(intakeId),
      'drugId': serializer.toJson<int>(drugId),
      'startOn': serializer.toJson<DateTime>(startOn),
      'dose': serializer.toJson<String?>(dose),
      'parts': serializer.toJson<String?>(parts),
    };
  }

  DoseStep copyWith({
    int? id,
    int? intakeId,
    int? drugId,
    DateTime? startOn,
    Value<String?> dose = const Value.absent(),
    Value<String?> parts = const Value.absent(),
  }) => DoseStep(
    id: id ?? this.id,
    intakeId: intakeId ?? this.intakeId,
    drugId: drugId ?? this.drugId,
    startOn: startOn ?? this.startOn,
    dose: dose.present ? dose.value : this.dose,
    parts: parts.present ? parts.value : this.parts,
  );
  DoseStep copyWithCompanion(DoseStepsCompanion data) {
    return DoseStep(
      id: data.id.present ? data.id.value : this.id,
      intakeId: data.intakeId.present ? data.intakeId.value : this.intakeId,
      drugId: data.drugId.present ? data.drugId.value : this.drugId,
      startOn: data.startOn.present ? data.startOn.value : this.startOn,
      dose: data.dose.present ? data.dose.value : this.dose,
      parts: data.parts.present ? data.parts.value : this.parts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DoseStep(')
          ..write('id: $id, ')
          ..write('intakeId: $intakeId, ')
          ..write('drugId: $drugId, ')
          ..write('startOn: $startOn, ')
          ..write('dose: $dose, ')
          ..write('parts: $parts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, intakeId, drugId, startOn, dose, parts);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DoseStep &&
          other.id == this.id &&
          other.intakeId == this.intakeId &&
          other.drugId == this.drugId &&
          other.startOn == this.startOn &&
          other.dose == this.dose &&
          other.parts == this.parts);
}

class DoseStepsCompanion extends UpdateCompanion<DoseStep> {
  final Value<int> id;
  final Value<int> intakeId;
  final Value<int> drugId;
  final Value<DateTime> startOn;
  final Value<String?> dose;
  final Value<String?> parts;
  const DoseStepsCompanion({
    this.id = const Value.absent(),
    this.intakeId = const Value.absent(),
    this.drugId = const Value.absent(),
    this.startOn = const Value.absent(),
    this.dose = const Value.absent(),
    this.parts = const Value.absent(),
  });
  DoseStepsCompanion.insert({
    this.id = const Value.absent(),
    required int intakeId,
    required int drugId,
    required DateTime startOn,
    this.dose = const Value.absent(),
    this.parts = const Value.absent(),
  }) : intakeId = Value(intakeId),
       drugId = Value(drugId),
       startOn = Value(startOn);
  static Insertable<DoseStep> custom({
    Expression<int>? id,
    Expression<int>? intakeId,
    Expression<int>? drugId,
    Expression<DateTime>? startOn,
    Expression<String>? dose,
    Expression<String>? parts,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (intakeId != null) 'intake_id': intakeId,
      if (drugId != null) 'drug_id': drugId,
      if (startOn != null) 'start_on': startOn,
      if (dose != null) 'dose': dose,
      if (parts != null) 'parts': parts,
    });
  }

  DoseStepsCompanion copyWith({
    Value<int>? id,
    Value<int>? intakeId,
    Value<int>? drugId,
    Value<DateTime>? startOn,
    Value<String?>? dose,
    Value<String?>? parts,
  }) {
    return DoseStepsCompanion(
      id: id ?? this.id,
      intakeId: intakeId ?? this.intakeId,
      drugId: drugId ?? this.drugId,
      startOn: startOn ?? this.startOn,
      dose: dose ?? this.dose,
      parts: parts ?? this.parts,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (intakeId.present) {
      map['intake_id'] = Variable<int>(intakeId.value);
    }
    if (drugId.present) {
      map['drug_id'] = Variable<int>(drugId.value);
    }
    if (startOn.present) {
      map['start_on'] = Variable<DateTime>(
        $DoseStepsTable.$converterstartOn.toSql(startOn.value),
      );
    }
    if (dose.present) {
      map['dose'] = Variable<String>(dose.value);
    }
    if (parts.present) {
      map['parts'] = Variable<String>(parts.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DoseStepsCompanion(')
          ..write('id: $id, ')
          ..write('intakeId: $intakeId, ')
          ..write('drugId: $drugId, ')
          ..write('startOn: $startOn, ')
          ..write('dose: $dose, ')
          ..write('parts: $parts')
          ..write(')'))
        .toString();
  }
}

class $PharmacyOrdersTable extends PharmacyOrders
    with TableInfo<$PharmacyOrdersTable, PharmacyOrder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PharmacyOrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _drugIdMeta = const VerificationMeta('drugId');
  @override
  late final GeneratedColumn<int> drugId = GeneratedColumn<int>(
    'drug_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES drugs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _boxIdMeta = const VerificationMeta('boxId');
  @override
  late final GeneratedColumn<int> boxId = GeneratedColumn<int>(
    'box_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES drug_boxes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, DateTime> orderedOn =
      GeneratedColumn<DateTime>(
        'ordered_on',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PharmacyOrdersTable.$converterorderedOn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    drugId,
    boxId,
    count,
    size,
    orderedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pharmacy_orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<PharmacyOrder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('drug_id')) {
      context.handle(
        _drugIdMeta,
        drugId.isAcceptableOrUnknown(data['drug_id']!, _drugIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drugIdMeta);
    }
    if (data.containsKey('box_id')) {
      context.handle(
        _boxIdMeta,
        boxId.isAcceptableOrUnknown(data['box_id']!, _boxIdMeta),
      );
    } else if (isInserting) {
      context.missing(_boxIdMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PharmacyOrder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PharmacyOrder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      drugId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}drug_id'],
      )!,
      boxId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}box_id'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      ),
      orderedOn: $PharmacyOrdersTable.$converterorderedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}ordered_on'],
        )!,
      ),
    );
  }

  @override
  $PharmacyOrdersTable createAlias(String alias) {
    return $PharmacyOrdersTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, DateTime> $converterorderedOn =
      const CalendarDay();
}

class PharmacyOrder extends DataClass implements Insertable<PharmacyOrder> {
  final int id;
  final int drugId;
  final int boxId;
  final int count;

  /// Units per box, null when not known yet.
  final int? size;

  /// Day of the visit the order was placed.
  final DateTime orderedOn;
  const PharmacyOrder({
    required this.id,
    required this.drugId,
    required this.boxId,
    required this.count,
    this.size,
    required this.orderedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['drug_id'] = Variable<int>(drugId);
    map['box_id'] = Variable<int>(boxId);
    map['count'] = Variable<int>(count);
    if (!nullToAbsent || size != null) {
      map['size'] = Variable<int>(size);
    }
    {
      map['ordered_on'] = Variable<DateTime>(
        $PharmacyOrdersTable.$converterorderedOn.toSql(orderedOn),
      );
    }
    return map;
  }

  PharmacyOrdersCompanion toCompanion(bool nullToAbsent) {
    return PharmacyOrdersCompanion(
      id: Value(id),
      drugId: Value(drugId),
      boxId: Value(boxId),
      count: Value(count),
      size: size == null && nullToAbsent ? const Value.absent() : Value(size),
      orderedOn: Value(orderedOn),
    );
  }

  factory PharmacyOrder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PharmacyOrder(
      id: serializer.fromJson<int>(json['id']),
      drugId: serializer.fromJson<int>(json['drugId']),
      boxId: serializer.fromJson<int>(json['boxId']),
      count: serializer.fromJson<int>(json['count']),
      size: serializer.fromJson<int?>(json['size']),
      orderedOn: serializer.fromJson<DateTime>(json['orderedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'drugId': serializer.toJson<int>(drugId),
      'boxId': serializer.toJson<int>(boxId),
      'count': serializer.toJson<int>(count),
      'size': serializer.toJson<int?>(size),
      'orderedOn': serializer.toJson<DateTime>(orderedOn),
    };
  }

  PharmacyOrder copyWith({
    int? id,
    int? drugId,
    int? boxId,
    int? count,
    Value<int?> size = const Value.absent(),
    DateTime? orderedOn,
  }) => PharmacyOrder(
    id: id ?? this.id,
    drugId: drugId ?? this.drugId,
    boxId: boxId ?? this.boxId,
    count: count ?? this.count,
    size: size.present ? size.value : this.size,
    orderedOn: orderedOn ?? this.orderedOn,
  );
  PharmacyOrder copyWithCompanion(PharmacyOrdersCompanion data) {
    return PharmacyOrder(
      id: data.id.present ? data.id.value : this.id,
      drugId: data.drugId.present ? data.drugId.value : this.drugId,
      boxId: data.boxId.present ? data.boxId.value : this.boxId,
      count: data.count.present ? data.count.value : this.count,
      size: data.size.present ? data.size.value : this.size,
      orderedOn: data.orderedOn.present ? data.orderedOn.value : this.orderedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PharmacyOrder(')
          ..write('id: $id, ')
          ..write('drugId: $drugId, ')
          ..write('boxId: $boxId, ')
          ..write('count: $count, ')
          ..write('size: $size, ')
          ..write('orderedOn: $orderedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, drugId, boxId, count, size, orderedOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PharmacyOrder &&
          other.id == this.id &&
          other.drugId == this.drugId &&
          other.boxId == this.boxId &&
          other.count == this.count &&
          other.size == this.size &&
          other.orderedOn == this.orderedOn);
}

class PharmacyOrdersCompanion extends UpdateCompanion<PharmacyOrder> {
  final Value<int> id;
  final Value<int> drugId;
  final Value<int> boxId;
  final Value<int> count;
  final Value<int?> size;
  final Value<DateTime> orderedOn;
  const PharmacyOrdersCompanion({
    this.id = const Value.absent(),
    this.drugId = const Value.absent(),
    this.boxId = const Value.absent(),
    this.count = const Value.absent(),
    this.size = const Value.absent(),
    this.orderedOn = const Value.absent(),
  });
  PharmacyOrdersCompanion.insert({
    this.id = const Value.absent(),
    required int drugId,
    required int boxId,
    required int count,
    this.size = const Value.absent(),
    required DateTime orderedOn,
  }) : drugId = Value(drugId),
       boxId = Value(boxId),
       count = Value(count),
       orderedOn = Value(orderedOn);
  static Insertable<PharmacyOrder> custom({
    Expression<int>? id,
    Expression<int>? drugId,
    Expression<int>? boxId,
    Expression<int>? count,
    Expression<int>? size,
    Expression<DateTime>? orderedOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (drugId != null) 'drug_id': drugId,
      if (boxId != null) 'box_id': boxId,
      if (count != null) 'count': count,
      if (size != null) 'size': size,
      if (orderedOn != null) 'ordered_on': orderedOn,
    });
  }

  PharmacyOrdersCompanion copyWith({
    Value<int>? id,
    Value<int>? drugId,
    Value<int>? boxId,
    Value<int>? count,
    Value<int?>? size,
    Value<DateTime>? orderedOn,
  }) {
    return PharmacyOrdersCompanion(
      id: id ?? this.id,
      drugId: drugId ?? this.drugId,
      boxId: boxId ?? this.boxId,
      count: count ?? this.count,
      size: size ?? this.size,
      orderedOn: orderedOn ?? this.orderedOn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (drugId.present) {
      map['drug_id'] = Variable<int>(drugId.value);
    }
    if (boxId.present) {
      map['box_id'] = Variable<int>(boxId.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (orderedOn.present) {
      map['ordered_on'] = Variable<DateTime>(
        $PharmacyOrdersTable.$converterorderedOn.toSql(orderedOn.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PharmacyOrdersCompanion(')
          ..write('id: $id, ')
          ..write('drugId: $drugId, ')
          ..write('boxId: $boxId, ')
          ..write('count: $count, ')
          ..write('size: $size, ')
          ..write('orderedOn: $orderedOn')
          ..write(')'))
        .toString();
  }
}

class $ScannedCodesTable extends ScannedCodes
    with TableInfo<$ScannedCodesTable, ScannedCode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScannedCodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _drugIdMeta = const VerificationMeta('drugId');
  @override
  late final GeneratedColumn<int> drugId = GeneratedColumn<int>(
    'drug_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES drugs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _boxIdMeta = const VerificationMeta('boxId');
  @override
  late final GeneratedColumn<int> boxId = GeneratedColumn<int>(
    'box_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES drug_boxes (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [code, drugId, boxId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scanned_codes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScannedCode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('drug_id')) {
      context.handle(
        _drugIdMeta,
        drugId.isAcceptableOrUnknown(data['drug_id']!, _drugIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drugIdMeta);
    }
    if (data.containsKey('box_id')) {
      context.handle(
        _boxIdMeta,
        boxId.isAcceptableOrUnknown(data['box_id']!, _boxIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  ScannedCode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScannedCode(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      drugId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}drug_id'],
      )!,
      boxId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}box_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ScannedCodesTable createAlias(String alias) {
    return $ScannedCodesTable(attachedDatabase, alias);
  }
}

class ScannedCode extends DataClass implements Insertable<ScannedCode> {
  final String code;
  final int drugId;
  final int? boxId;
  final DateTime createdAt;
  const ScannedCode({
    required this.code,
    required this.drugId,
    this.boxId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['drug_id'] = Variable<int>(drugId);
    if (!nullToAbsent || boxId != null) {
      map['box_id'] = Variable<int>(boxId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ScannedCodesCompanion toCompanion(bool nullToAbsent) {
    return ScannedCodesCompanion(
      code: Value(code),
      drugId: Value(drugId),
      boxId: boxId == null && nullToAbsent
          ? const Value.absent()
          : Value(boxId),
      createdAt: Value(createdAt),
    );
  }

  factory ScannedCode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScannedCode(
      code: serializer.fromJson<String>(json['code']),
      drugId: serializer.fromJson<int>(json['drugId']),
      boxId: serializer.fromJson<int?>(json['boxId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'drugId': serializer.toJson<int>(drugId),
      'boxId': serializer.toJson<int?>(boxId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ScannedCode copyWith({
    String? code,
    int? drugId,
    Value<int?> boxId = const Value.absent(),
    DateTime? createdAt,
  }) => ScannedCode(
    code: code ?? this.code,
    drugId: drugId ?? this.drugId,
    boxId: boxId.present ? boxId.value : this.boxId,
    createdAt: createdAt ?? this.createdAt,
  );
  ScannedCode copyWithCompanion(ScannedCodesCompanion data) {
    return ScannedCode(
      code: data.code.present ? data.code.value : this.code,
      drugId: data.drugId.present ? data.drugId.value : this.drugId,
      boxId: data.boxId.present ? data.boxId.value : this.boxId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScannedCode(')
          ..write('code: $code, ')
          ..write('drugId: $drugId, ')
          ..write('boxId: $boxId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, drugId, boxId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScannedCode &&
          other.code == this.code &&
          other.drugId == this.drugId &&
          other.boxId == this.boxId &&
          other.createdAt == this.createdAt);
}

class ScannedCodesCompanion extends UpdateCompanion<ScannedCode> {
  final Value<String> code;
  final Value<int> drugId;
  final Value<int?> boxId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ScannedCodesCompanion({
    this.code = const Value.absent(),
    this.drugId = const Value.absent(),
    this.boxId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScannedCodesCompanion.insert({
    required String code,
    required int drugId,
    this.boxId = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       drugId = Value(drugId),
       createdAt = Value(createdAt);
  static Insertable<ScannedCode> custom({
    Expression<String>? code,
    Expression<int>? drugId,
    Expression<int>? boxId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (drugId != null) 'drug_id': drugId,
      if (boxId != null) 'box_id': boxId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScannedCodesCompanion copyWith({
    Value<String>? code,
    Value<int>? drugId,
    Value<int?>? boxId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ScannedCodesCompanion(
      code: code ?? this.code,
      drugId: drugId ?? this.drugId,
      boxId: boxId ?? this.boxId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (drugId.present) {
      map['drug_id'] = Variable<int>(drugId.value);
    }
    if (boxId.present) {
      map['box_id'] = Variable<int>(boxId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScannedCodesCompanion(')
          ..write('code: $code, ')
          ..write('drugId: $drugId, ')
          ..write('boxId: $boxId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AsNeededDosesTable extends AsNeededDoses
    with TableInfo<$AsNeededDosesTable, AsNeededDose> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AsNeededDosesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _drugIdMeta = const VerificationMeta('drugId');
  @override
  late final GeneratedColumn<int> drugId = GeneratedColumn<int>(
    'drug_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES drugs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _boxIdMeta = const VerificationMeta('boxId');
  @override
  late final GeneratedColumn<int> boxId = GeneratedColumn<int>(
    'box_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES drug_boxes (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<double> units = GeneratedColumn<double>(
    'units',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doseMeta = const VerificationMeta('dose');
  @override
  late final GeneratedColumn<String> dose = GeneratedColumn<String>(
    'dose',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    drugId,
    boxId,
    units,
    dose,
    takenAt,
    note,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'as_needed_doses';
  @override
  VerificationContext validateIntegrity(
    Insertable<AsNeededDose> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('drug_id')) {
      context.handle(
        _drugIdMeta,
        drugId.isAcceptableOrUnknown(data['drug_id']!, _drugIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drugIdMeta);
    }
    if (data.containsKey('box_id')) {
      context.handle(
        _boxIdMeta,
        boxId.isAcceptableOrUnknown(data['box_id']!, _boxIdMeta),
      );
    }
    if (data.containsKey('units')) {
      context.handle(
        _unitsMeta,
        units.isAcceptableOrUnknown(data['units']!, _unitsMeta),
      );
    }
    if (data.containsKey('dose')) {
      context.handle(
        _doseMeta,
        dose.isAcceptableOrUnknown(data['dose']!, _doseMeta),
      );
    } else if (isInserting) {
      context.missing(_doseMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AsNeededDose map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AsNeededDose(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      drugId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}drug_id'],
      )!,
      boxId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}box_id'],
      ),
      units: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}units'],
      ),
      dose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose'],
      )!,
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}taken_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $AsNeededDosesTable createAlias(String alias) {
    return $AsNeededDosesTable(attachedDatabase, alias);
  }
}

class AsNeededDose extends DataClass implements Insertable<AsNeededDose> {
  final int id;
  final int drugId;

  /// Box the units came from, for the stock; null for a drug without box.
  final int? boxId;
  final double? units;
  final String dose;
  final DateTime takenAt;
  final String? note;
  final DateTime recordedAt;
  const AsNeededDose({
    required this.id,
    required this.drugId,
    this.boxId,
    this.units,
    required this.dose,
    required this.takenAt,
    this.note,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['drug_id'] = Variable<int>(drugId);
    if (!nullToAbsent || boxId != null) {
      map['box_id'] = Variable<int>(boxId);
    }
    if (!nullToAbsent || units != null) {
      map['units'] = Variable<double>(units);
    }
    map['dose'] = Variable<String>(dose);
    map['taken_at'] = Variable<DateTime>(takenAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  AsNeededDosesCompanion toCompanion(bool nullToAbsent) {
    return AsNeededDosesCompanion(
      id: Value(id),
      drugId: Value(drugId),
      boxId: boxId == null && nullToAbsent
          ? const Value.absent()
          : Value(boxId),
      units: units == null && nullToAbsent
          ? const Value.absent()
          : Value(units),
      dose: Value(dose),
      takenAt: Value(takenAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      recordedAt: Value(recordedAt),
    );
  }

  factory AsNeededDose.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AsNeededDose(
      id: serializer.fromJson<int>(json['id']),
      drugId: serializer.fromJson<int>(json['drugId']),
      boxId: serializer.fromJson<int?>(json['boxId']),
      units: serializer.fromJson<double?>(json['units']),
      dose: serializer.fromJson<String>(json['dose']),
      takenAt: serializer.fromJson<DateTime>(json['takenAt']),
      note: serializer.fromJson<String?>(json['note']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'drugId': serializer.toJson<int>(drugId),
      'boxId': serializer.toJson<int?>(boxId),
      'units': serializer.toJson<double?>(units),
      'dose': serializer.toJson<String>(dose),
      'takenAt': serializer.toJson<DateTime>(takenAt),
      'note': serializer.toJson<String?>(note),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  AsNeededDose copyWith({
    int? id,
    int? drugId,
    Value<int?> boxId = const Value.absent(),
    Value<double?> units = const Value.absent(),
    String? dose,
    DateTime? takenAt,
    Value<String?> note = const Value.absent(),
    DateTime? recordedAt,
  }) => AsNeededDose(
    id: id ?? this.id,
    drugId: drugId ?? this.drugId,
    boxId: boxId.present ? boxId.value : this.boxId,
    units: units.present ? units.value : this.units,
    dose: dose ?? this.dose,
    takenAt: takenAt ?? this.takenAt,
    note: note.present ? note.value : this.note,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  AsNeededDose copyWithCompanion(AsNeededDosesCompanion data) {
    return AsNeededDose(
      id: data.id.present ? data.id.value : this.id,
      drugId: data.drugId.present ? data.drugId.value : this.drugId,
      boxId: data.boxId.present ? data.boxId.value : this.boxId,
      units: data.units.present ? data.units.value : this.units,
      dose: data.dose.present ? data.dose.value : this.dose,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      note: data.note.present ? data.note.value : this.note,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AsNeededDose(')
          ..write('id: $id, ')
          ..write('drugId: $drugId, ')
          ..write('boxId: $boxId, ')
          ..write('units: $units, ')
          ..write('dose: $dose, ')
          ..write('takenAt: $takenAt, ')
          ..write('note: $note, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, drugId, boxId, units, dose, takenAt, note, recordedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AsNeededDose &&
          other.id == this.id &&
          other.drugId == this.drugId &&
          other.boxId == this.boxId &&
          other.units == this.units &&
          other.dose == this.dose &&
          other.takenAt == this.takenAt &&
          other.note == this.note &&
          other.recordedAt == this.recordedAt);
}

class AsNeededDosesCompanion extends UpdateCompanion<AsNeededDose> {
  final Value<int> id;
  final Value<int> drugId;
  final Value<int?> boxId;
  final Value<double?> units;
  final Value<String> dose;
  final Value<DateTime> takenAt;
  final Value<String?> note;
  final Value<DateTime> recordedAt;
  const AsNeededDosesCompanion({
    this.id = const Value.absent(),
    this.drugId = const Value.absent(),
    this.boxId = const Value.absent(),
    this.units = const Value.absent(),
    this.dose = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.note = const Value.absent(),
    this.recordedAt = const Value.absent(),
  });
  AsNeededDosesCompanion.insert({
    this.id = const Value.absent(),
    required int drugId,
    this.boxId = const Value.absent(),
    this.units = const Value.absent(),
    required String dose,
    required DateTime takenAt,
    this.note = const Value.absent(),
    required DateTime recordedAt,
  }) : drugId = Value(drugId),
       dose = Value(dose),
       takenAt = Value(takenAt),
       recordedAt = Value(recordedAt);
  static Insertable<AsNeededDose> custom({
    Expression<int>? id,
    Expression<int>? drugId,
    Expression<int>? boxId,
    Expression<double>? units,
    Expression<String>? dose,
    Expression<DateTime>? takenAt,
    Expression<String>? note,
    Expression<DateTime>? recordedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (drugId != null) 'drug_id': drugId,
      if (boxId != null) 'box_id': boxId,
      if (units != null) 'units': units,
      if (dose != null) 'dose': dose,
      if (takenAt != null) 'taken_at': takenAt,
      if (note != null) 'note': note,
      if (recordedAt != null) 'recorded_at': recordedAt,
    });
  }

  AsNeededDosesCompanion copyWith({
    Value<int>? id,
    Value<int>? drugId,
    Value<int?>? boxId,
    Value<double?>? units,
    Value<String>? dose,
    Value<DateTime>? takenAt,
    Value<String?>? note,
    Value<DateTime>? recordedAt,
  }) {
    return AsNeededDosesCompanion(
      id: id ?? this.id,
      drugId: drugId ?? this.drugId,
      boxId: boxId ?? this.boxId,
      units: units ?? this.units,
      dose: dose ?? this.dose,
      takenAt: takenAt ?? this.takenAt,
      note: note ?? this.note,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (drugId.present) {
      map['drug_id'] = Variable<int>(drugId.value);
    }
    if (boxId.present) {
      map['box_id'] = Variable<int>(boxId.value);
    }
    if (units.present) {
      map['units'] = Variable<double>(units.value);
    }
    if (dose.present) {
      map['dose'] = Variable<String>(dose.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AsNeededDosesCompanion(')
          ..write('id: $id, ')
          ..write('drugId: $drugId, ')
          ..write('boxId: $boxId, ')
          ..write('units: $units, ')
          ..write('dose: $dose, ')
          ..write('takenAt: $takenAt, ')
          ..write('note: $note, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DrugsTable drugs = $DrugsTable(this);
  late final $DrugBoxesTable drugBoxes = $DrugBoxesTable(this);
  late final $IntakesTable intakes = $IntakesTable(this);
  late final $IntakeDrugsTable intakeDrugs = $IntakeDrugsTable(this);
  late final $IntakeBoxesTable intakeBoxes = $IntakeBoxesTable(this);
  late final $HistoryTable history = $HistoryTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $MeasurementsTable measurements = $MeasurementsTable(this);
  late final $CustomParametersTable customParameters = $CustomParametersTable(
    this,
  );
  late final $AppointmentsTable appointments = $AppointmentsTable(this);
  late final $DoseStepsTable doseSteps = $DoseStepsTable(this);
  late final $PharmacyOrdersTable pharmacyOrders = $PharmacyOrdersTable(this);
  late final $ScannedCodesTable scannedCodes = $ScannedCodesTable(this);
  late final $AsNeededDosesTable asNeededDoses = $AsNeededDosesTable(this);
  late final Index historyScheduledAt = Index(
    'history_scheduled_at',
    'CREATE INDEX history_scheduled_at ON history (scheduled_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    drugs,
    drugBoxes,
    intakes,
    intakeDrugs,
    intakeBoxes,
    history,
    settings,
    measurements,
    customParameters,
    appointments,
    doseSteps,
    pharmacyOrders,
    scannedCodes,
    asNeededDoses,
    historyScheduledAt,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'drugs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('drug_boxes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'intakes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('intake_drugs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'intake_drugs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('intake_boxes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'intakes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dose_steps', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'drugs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dose_steps', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'drugs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pharmacy_orders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'drug_boxes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pharmacy_orders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'drugs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('scanned_codes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'drug_boxes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('scanned_codes', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'drugs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('as_needed_doses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'drug_boxes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('as_needed_doses', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$DrugsTableCreateCompanionBuilder = DrugsCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> form,
  Value<String?> notes,
  Value<bool> active,
  Value<bool> cleared,
  Value<bool> asNeeded,
  Value<String?> instruction,
});
typedef $$DrugsTableUpdateCompanionBuilder = DrugsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> form,
  Value<String?> notes,
  Value<bool> active,
  Value<bool> cleared,
  Value<bool> asNeeded,
  Value<String?> instruction,
});

final class $$DrugsTableReferences
    extends BaseReferences<_$AppDatabase, $DrugsTable, Drug> {
  $$DrugsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DrugBoxesTable, List<DrugBox>>
  _drugBoxesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.drugBoxes,
    aliasName: 'drugs__id__drug_boxes__drug_id',
  );

  $$DrugBoxesTableProcessedTableManager get drugBoxesRefs {
    final manager = $$DrugBoxesTableTableManager(
      $_db,
      $_db.drugBoxes,
    ).filter((f) => f.drugId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_drugBoxesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IntakeDrugsTable, List<IntakeDrug>>
  _intakeDrugsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.intakeDrugs,
    aliasName: 'drugs__id__intake_drugs__drug_id',
  );

  $$IntakeDrugsTableProcessedTableManager get intakeDrugsRefs {
    final manager = $$IntakeDrugsTableTableManager(
      $_db,
      $_db.intakeDrugs,
    ).filter((f) => f.drugId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_intakeDrugsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$HistoryTable, List<HistoryEntry>>
  _historyRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.history,
    aliasName: 'drugs__id__history__drug_id',
  );

  $$HistoryTableProcessedTableManager get historyRefs {
    final manager = $$HistoryTableTableManager(
      $_db,
      $_db.history,
    ).filter((f) => f.drugId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_historyRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DoseStepsTable, List<DoseStep>>
  _doseStepsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.doseSteps,
    aliasName: 'drugs__id__dose_steps__drug_id',
  );

  $$DoseStepsTableProcessedTableManager get doseStepsRefs {
    final manager = $$DoseStepsTableTableManager(
      $_db,
      $_db.doseSteps,
    ).filter((f) => f.drugId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_doseStepsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PharmacyOrdersTable, List<PharmacyOrder>>
  _pharmacyOrdersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pharmacyOrders,
    aliasName: 'drugs__id__pharmacy_orders__drug_id',
  );

  $$PharmacyOrdersTableProcessedTableManager get pharmacyOrdersRefs {
    final manager = $$PharmacyOrdersTableTableManager(
      $_db,
      $_db.pharmacyOrders,
    ).filter((f) => f.drugId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pharmacyOrdersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ScannedCodesTable, List<ScannedCode>>
  _scannedCodesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.scannedCodes,
    aliasName: 'drugs__id__scanned_codes__drug_id',
  );

  $$ScannedCodesTableProcessedTableManager get scannedCodesRefs {
    final manager = $$ScannedCodesTableTableManager(
      $_db,
      $_db.scannedCodes,
    ).filter((f) => f.drugId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_scannedCodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AsNeededDosesTable, List<AsNeededDose>>
  _asNeededDosesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.asNeededDoses,
    aliasName: 'drugs__id__as_needed_doses__drug_id',
  );

  $$AsNeededDosesTableProcessedTableManager get asNeededDosesRefs {
    final manager = $$AsNeededDosesTableTableManager(
      $_db,
      $_db.asNeededDoses,
    ).filter((f) => f.drugId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_asNeededDosesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DrugsTableFilterComposer extends Composer<_$AppDatabase, $DrugsTable> {
  $$DrugsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get cleared => $composableBuilder(
    column: $table.cleared,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get asNeeded => $composableBuilder(
    column: $table.asNeeded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instruction => $composableBuilder(
    column: $table.instruction,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> drugBoxesRefs(
    Expression<bool> Function($$DrugBoxesTableFilterComposer f) f,
  ) {
    final $$DrugBoxesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableFilterComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> intakeDrugsRefs(
    Expression<bool> Function($$IntakeDrugsTableFilterComposer f) f,
  ) {
    final $$IntakeDrugsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeDrugs,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeDrugsTableFilterComposer(
            $db: $db,
            $table: $db.intakeDrugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> historyRefs(
    Expression<bool> Function($$HistoryTableFilterComposer f) f,
  ) {
    final $$HistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.history,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistoryTableFilterComposer(
            $db: $db,
            $table: $db.history,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> doseStepsRefs(
    Expression<bool> Function($$DoseStepsTableFilterComposer f) f,
  ) {
    final $$DoseStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseSteps,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseStepsTableFilterComposer(
            $db: $db,
            $table: $db.doseSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pharmacyOrdersRefs(
    Expression<bool> Function($$PharmacyOrdersTableFilterComposer f) f,
  ) {
    final $$PharmacyOrdersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pharmacyOrders,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PharmacyOrdersTableFilterComposer(
            $db: $db,
            $table: $db.pharmacyOrders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> scannedCodesRefs(
    Expression<bool> Function($$ScannedCodesTableFilterComposer f) f,
  ) {
    final $$ScannedCodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scannedCodes,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScannedCodesTableFilterComposer(
            $db: $db,
            $table: $db.scannedCodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> asNeededDosesRefs(
    Expression<bool> Function($$AsNeededDosesTableFilterComposer f) f,
  ) {
    final $$AsNeededDosesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asNeededDoses,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsNeededDosesTableFilterComposer(
            $db: $db,
            $table: $db.asNeededDoses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DrugsTableOrderingComposer
    extends Composer<_$AppDatabase, $DrugsTable> {
  $$DrugsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get cleared => $composableBuilder(
    column: $table.cleared,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get asNeeded => $composableBuilder(
    column: $table.asNeeded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instruction => $composableBuilder(
    column: $table.instruction,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DrugsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DrugsTable> {
  $$DrugsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<bool> get cleared =>
      $composableBuilder(column: $table.cleared, builder: (column) => column);

  GeneratedColumn<bool> get asNeeded =>
      $composableBuilder(column: $table.asNeeded, builder: (column) => column);

  GeneratedColumn<String> get instruction => $composableBuilder(
    column: $table.instruction,
    builder: (column) => column,
  );

  Expression<T> drugBoxesRefs<T extends Object>(
    Expression<T> Function($$DrugBoxesTableAnnotationComposer a) f,
  ) {
    final $$DrugBoxesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableAnnotationComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> intakeDrugsRefs<T extends Object>(
    Expression<T> Function($$IntakeDrugsTableAnnotationComposer a) f,
  ) {
    final $$IntakeDrugsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeDrugs,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeDrugsTableAnnotationComposer(
            $db: $db,
            $table: $db.intakeDrugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> historyRefs<T extends Object>(
    Expression<T> Function($$HistoryTableAnnotationComposer a) f,
  ) {
    final $$HistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.history,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.history,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> doseStepsRefs<T extends Object>(
    Expression<T> Function($$DoseStepsTableAnnotationComposer a) f,
  ) {
    final $$DoseStepsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseSteps,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseStepsTableAnnotationComposer(
            $db: $db,
            $table: $db.doseSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pharmacyOrdersRefs<T extends Object>(
    Expression<T> Function($$PharmacyOrdersTableAnnotationComposer a) f,
  ) {
    final $$PharmacyOrdersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pharmacyOrders,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PharmacyOrdersTableAnnotationComposer(
            $db: $db,
            $table: $db.pharmacyOrders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> scannedCodesRefs<T extends Object>(
    Expression<T> Function($$ScannedCodesTableAnnotationComposer a) f,
  ) {
    final $$ScannedCodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scannedCodes,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScannedCodesTableAnnotationComposer(
            $db: $db,
            $table: $db.scannedCodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> asNeededDosesRefs<T extends Object>(
    Expression<T> Function($$AsNeededDosesTableAnnotationComposer a) f,
  ) {
    final $$AsNeededDosesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asNeededDoses,
      getReferencedColumn: (t) => t.drugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsNeededDosesTableAnnotationComposer(
            $db: $db,
            $table: $db.asNeededDoses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DrugsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DrugsTable,
          Drug,
          $$DrugsTableFilterComposer,
          $$DrugsTableOrderingComposer,
          $$DrugsTableAnnotationComposer,
          $$DrugsTableCreateCompanionBuilder,
          $$DrugsTableUpdateCompanionBuilder,
          (Drug, $$DrugsTableReferences),
          Drug,
          PrefetchHooks Function({
            bool drugBoxesRefs,
            bool intakeDrugsRefs,
            bool historyRefs,
            bool doseStepsRefs,
            bool pharmacyOrdersRefs,
            bool scannedCodesRefs,
            bool asNeededDosesRefs,
          })
        > {
  $$DrugsTableTableManager(_$AppDatabase db, $DrugsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DrugsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DrugsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DrugsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> form = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<bool> cleared = const Value.absent(),
                Value<bool> asNeeded = const Value.absent(),
                Value<String?> instruction = const Value.absent(),
              }) => DrugsCompanion(
                id: id,
                name: name,
                form: form,
                notes: notes,
                active: active,
                cleared: cleared,
                asNeeded: asNeeded,
                instruction: instruction,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> form = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<bool> cleared = const Value.absent(),
                Value<bool> asNeeded = const Value.absent(),
                Value<String?> instruction = const Value.absent(),
              }) => DrugsCompanion.insert(
                id: id,
                name: name,
                form: form,
                notes: notes,
                active: active,
                cleared: cleared,
                asNeeded: asNeeded,
                instruction: instruction,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DrugsTable, Drug>(table),
                  $$DrugsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                drugBoxesRefs = false,
                intakeDrugsRefs = false,
                historyRefs = false,
                doseStepsRefs = false,
                pharmacyOrdersRefs = false,
                scannedCodesRefs = false,
                asNeededDosesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (drugBoxesRefs) db.drugBoxes,
                    if (intakeDrugsRefs) db.intakeDrugs,
                    if (historyRefs) db.history,
                    if (doseStepsRefs) db.doseSteps,
                    if (pharmacyOrdersRefs) db.pharmacyOrders,
                    if (scannedCodesRefs) db.scannedCodes,
                    if (asNeededDosesRefs) db.asNeededDoses,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (drugBoxesRefs)
                        await $_getPrefetchedDataByColumns<
                          Drug,
                          $DrugsTable,
                          DrugBox,
                          $DrugBoxesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DrugsTableReferences
                              ._drugBoxesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DrugsTableReferences(
                                db,
                                table,
                                p0,
                              ).drugBoxesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'drug_id',
                          typedResults: items,
                        ),
                      if (intakeDrugsRefs)
                        await $_getPrefetchedDataByColumns<
                          Drug,
                          $DrugsTable,
                          IntakeDrug,
                          $IntakeDrugsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DrugsTableReferences
                              ._intakeDrugsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DrugsTableReferences(
                                db,
                                table,
                                p0,
                              ).intakeDrugsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'drug_id',
                          typedResults: items,
                        ),
                      if (historyRefs)
                        await $_getPrefetchedDataByColumns<
                          Drug,
                          $DrugsTable,
                          HistoryEntry,
                          $HistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$DrugsTableReferences
                              ._historyRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DrugsTableReferences(db, table, p0).historyRefs,
                          currentColumn: 'id',
                          referencedColumn: 'drug_id',
                          typedResults: items,
                        ),
                      if (doseStepsRefs)
                        await $_getPrefetchedDataByColumns<
                          Drug,
                          $DrugsTable,
                          DoseStep,
                          $DoseStepsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DrugsTableReferences
                              ._doseStepsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DrugsTableReferences(
                                db,
                                table,
                                p0,
                              ).doseStepsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'drug_id',
                          typedResults: items,
                        ),
                      if (pharmacyOrdersRefs)
                        await $_getPrefetchedDataByColumns<
                          Drug,
                          $DrugsTable,
                          PharmacyOrder,
                          $PharmacyOrdersTable
                        >(
                          currentTable: table,
                          referencedTable: $$DrugsTableReferences
                              ._pharmacyOrdersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DrugsTableReferences(
                                db,
                                table,
                                p0,
                              ).pharmacyOrdersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'drug_id',
                          typedResults: items,
                        ),
                      if (scannedCodesRefs)
                        await $_getPrefetchedDataByColumns<
                          Drug,
                          $DrugsTable,
                          ScannedCode,
                          $ScannedCodesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DrugsTableReferences
                              ._scannedCodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DrugsTableReferences(
                                db,
                                table,
                                p0,
                              ).scannedCodesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'drug_id',
                          typedResults: items,
                        ),
                      if (asNeededDosesRefs)
                        await $_getPrefetchedDataByColumns<
                          Drug,
                          $DrugsTable,
                          AsNeededDose,
                          $AsNeededDosesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DrugsTableReferences
                              ._asNeededDosesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DrugsTableReferences(
                                db,
                                table,
                                p0,
                              ).asNeededDosesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'drug_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DrugsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DrugsTable,
      Drug,
      $$DrugsTableFilterComposer,
      $$DrugsTableOrderingComposer,
      $$DrugsTableAnnotationComposer,
      $$DrugsTableCreateCompanionBuilder,
      $$DrugsTableUpdateCompanionBuilder,
      (Drug, $$DrugsTableReferences),
      Drug,
      PrefetchHooks Function({
        bool drugBoxesRefs,
        bool intakeDrugsRefs,
        bool historyRefs,
        bool doseStepsRefs,
        bool pharmacyOrdersRefs,
        bool scannedCodesRefs,
        bool asNeededDosesRefs,
      })
    >;
typedef $$DrugBoxesTableCreateCompanionBuilder = DrugBoxesCompanion Function({
  Value<int> id,
  required int drugId,
  Value<String?> strength,
  Value<int?> size,
  Value<DateTime?> openedOn,
  Value<String?> reserve,
  Value<bool?> splittable,
});
typedef $$DrugBoxesTableUpdateCompanionBuilder = DrugBoxesCompanion Function({
  Value<int> id,
  Value<int> drugId,
  Value<String?> strength,
  Value<int?> size,
  Value<DateTime?> openedOn,
  Value<String?> reserve,
  Value<bool?> splittable,
});

final class $$DrugBoxesTableReferences
    extends BaseReferences<_$AppDatabase, $DrugBoxesTable, DrugBox> {
  $$DrugBoxesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DrugsTable _drugIdTable(_$AppDatabase db) =>
      db.drugs.createAlias('drug_boxes__drug_id__drugs__id');

  $$DrugsTableProcessedTableManager get drugId {
    final $_column = $_itemColumn<int>('drug_id')!;

    final manager = $$DrugsTableTableManager(
      $_db,
      $_db.drugs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_drugIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$IntakeBoxesTable, List<IntakeBox>>
  _intakeBoxesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.intakeBoxes,
    aliasName: 'drug_boxes__id__intake_boxes__box_id',
  );

  $$IntakeBoxesTableProcessedTableManager get intakeBoxesRefs {
    final manager = $$IntakeBoxesTableTableManager(
      $_db,
      $_db.intakeBoxes,
    ).filter((f) => f.boxId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_intakeBoxesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PharmacyOrdersTable, List<PharmacyOrder>>
  _pharmacyOrdersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pharmacyOrders,
    aliasName: 'drug_boxes__id__pharmacy_orders__box_id',
  );

  $$PharmacyOrdersTableProcessedTableManager get pharmacyOrdersRefs {
    final manager = $$PharmacyOrdersTableTableManager(
      $_db,
      $_db.pharmacyOrders,
    ).filter((f) => f.boxId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pharmacyOrdersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ScannedCodesTable, List<ScannedCode>>
  _scannedCodesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.scannedCodes,
    aliasName: 'drug_boxes__id__scanned_codes__box_id',
  );

  $$ScannedCodesTableProcessedTableManager get scannedCodesRefs {
    final manager = $$ScannedCodesTableTableManager(
      $_db,
      $_db.scannedCodes,
    ).filter((f) => f.boxId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_scannedCodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AsNeededDosesTable, List<AsNeededDose>>
  _asNeededDosesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.asNeededDoses,
    aliasName: 'drug_boxes__id__as_needed_doses__box_id',
  );

  $$AsNeededDosesTableProcessedTableManager get asNeededDosesRefs {
    final manager = $$AsNeededDosesTableTableManager(
      $_db,
      $_db.asNeededDoses,
    ).filter((f) => f.boxId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_asNeededDosesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DrugBoxesTableFilterComposer
    extends Composer<_$AppDatabase, $DrugBoxesTable> {
  $$DrugBoxesTableFilterComposer({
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

  ColumnFilters<String> get strength => $composableBuilder(
    column: $table.strength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, DateTime> get openedOn =>
      $composableBuilder(
        column: $table.openedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get reserve => $composableBuilder(
    column: $table.reserve,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get splittable => $composableBuilder(
    column: $table.splittable,
    builder: (column) => ColumnFilters(column),
  );

  $$DrugsTableFilterComposer get drugId {
    final $$DrugsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableFilterComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> intakeBoxesRefs(
    Expression<bool> Function($$IntakeBoxesTableFilterComposer f) f,
  ) {
    final $$IntakeBoxesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeBoxes,
      getReferencedColumn: (t) => t.boxId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeBoxesTableFilterComposer(
            $db: $db,
            $table: $db.intakeBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pharmacyOrdersRefs(
    Expression<bool> Function($$PharmacyOrdersTableFilterComposer f) f,
  ) {
    final $$PharmacyOrdersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pharmacyOrders,
      getReferencedColumn: (t) => t.boxId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PharmacyOrdersTableFilterComposer(
            $db: $db,
            $table: $db.pharmacyOrders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> scannedCodesRefs(
    Expression<bool> Function($$ScannedCodesTableFilterComposer f) f,
  ) {
    final $$ScannedCodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scannedCodes,
      getReferencedColumn: (t) => t.boxId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScannedCodesTableFilterComposer(
            $db: $db,
            $table: $db.scannedCodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> asNeededDosesRefs(
    Expression<bool> Function($$AsNeededDosesTableFilterComposer f) f,
  ) {
    final $$AsNeededDosesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asNeededDoses,
      getReferencedColumn: (t) => t.boxId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsNeededDosesTableFilterComposer(
            $db: $db,
            $table: $db.asNeededDoses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DrugBoxesTableOrderingComposer
    extends Composer<_$AppDatabase, $DrugBoxesTable> {
  $$DrugBoxesTableOrderingComposer({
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

  ColumnOrderings<String> get strength => $composableBuilder(
    column: $table.strength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reserve => $composableBuilder(
    column: $table.reserve,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get splittable => $composableBuilder(
    column: $table.splittable,
    builder: (column) => ColumnOrderings(column),
  );

  $$DrugsTableOrderingComposer get drugId {
    final $$DrugsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableOrderingComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DrugBoxesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DrugBoxesTable> {
  $$DrugBoxesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get strength =>
      $composableBuilder(column: $table.strength, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, DateTime> get openedOn =>
      $composableBuilder(column: $table.openedOn, builder: (column) => column);

  GeneratedColumn<String> get reserve =>
      $composableBuilder(column: $table.reserve, builder: (column) => column);

  GeneratedColumn<bool> get splittable => $composableBuilder(
    column: $table.splittable,
    builder: (column) => column,
  );

  $$DrugsTableAnnotationComposer get drugId {
    final $$DrugsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableAnnotationComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> intakeBoxesRefs<T extends Object>(
    Expression<T> Function($$IntakeBoxesTableAnnotationComposer a) f,
  ) {
    final $$IntakeBoxesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeBoxes,
      getReferencedColumn: (t) => t.boxId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeBoxesTableAnnotationComposer(
            $db: $db,
            $table: $db.intakeBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pharmacyOrdersRefs<T extends Object>(
    Expression<T> Function($$PharmacyOrdersTableAnnotationComposer a) f,
  ) {
    final $$PharmacyOrdersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pharmacyOrders,
      getReferencedColumn: (t) => t.boxId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PharmacyOrdersTableAnnotationComposer(
            $db: $db,
            $table: $db.pharmacyOrders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> scannedCodesRefs<T extends Object>(
    Expression<T> Function($$ScannedCodesTableAnnotationComposer a) f,
  ) {
    final $$ScannedCodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scannedCodes,
      getReferencedColumn: (t) => t.boxId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScannedCodesTableAnnotationComposer(
            $db: $db,
            $table: $db.scannedCodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> asNeededDosesRefs<T extends Object>(
    Expression<T> Function($$AsNeededDosesTableAnnotationComposer a) f,
  ) {
    final $$AsNeededDosesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asNeededDoses,
      getReferencedColumn: (t) => t.boxId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsNeededDosesTableAnnotationComposer(
            $db: $db,
            $table: $db.asNeededDoses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DrugBoxesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DrugBoxesTable,
          DrugBox,
          $$DrugBoxesTableFilterComposer,
          $$DrugBoxesTableOrderingComposer,
          $$DrugBoxesTableAnnotationComposer,
          $$DrugBoxesTableCreateCompanionBuilder,
          $$DrugBoxesTableUpdateCompanionBuilder,
          (DrugBox, $$DrugBoxesTableReferences),
          DrugBox,
          PrefetchHooks Function({
            bool drugId,
            bool intakeBoxesRefs,
            bool pharmacyOrdersRefs,
            bool scannedCodesRefs,
            bool asNeededDosesRefs,
          })
        > {
  $$DrugBoxesTableTableManager(_$AppDatabase db, $DrugBoxesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DrugBoxesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DrugBoxesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DrugBoxesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> drugId = const Value.absent(),
                Value<String?> strength = const Value.absent(),
                Value<int?> size = const Value.absent(),
                Value<DateTime?> openedOn = const Value.absent(),
                Value<String?> reserve = const Value.absent(),
                Value<bool?> splittable = const Value.absent(),
              }) => DrugBoxesCompanion(
                id: id,
                drugId: drugId,
                strength: strength,
                size: size,
                openedOn: openedOn,
                reserve: reserve,
                splittable: splittable,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int drugId,
                Value<String?> strength = const Value.absent(),
                Value<int?> size = const Value.absent(),
                Value<DateTime?> openedOn = const Value.absent(),
                Value<String?> reserve = const Value.absent(),
                Value<bool?> splittable = const Value.absent(),
              }) => DrugBoxesCompanion.insert(
                id: id,
                drugId: drugId,
                strength: strength,
                size: size,
                openedOn: openedOn,
                reserve: reserve,
                splittable: splittable,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DrugBoxesTable, DrugBox>(table),
                  $$DrugBoxesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                drugId = false,
                intakeBoxesRefs = false,
                pharmacyOrdersRefs = false,
                scannedCodesRefs = false,
                asNeededDosesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (intakeBoxesRefs) db.intakeBoxes,
                    if (pharmacyOrdersRefs) db.pharmacyOrders,
                    if (scannedCodesRefs) db.scannedCodes,
                    if (asNeededDosesRefs) db.asNeededDoses,
                  ],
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
                        if (drugId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.drugId,
                            referencedTable: $$DrugBoxesTableReferences
                                ._drugIdTable(db),
                            referencedColumn: $$DrugBoxesTableReferences
                                ._drugIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (intakeBoxesRefs)
                        await $_getPrefetchedDataByColumns<
                          DrugBox,
                          $DrugBoxesTable,
                          IntakeBox,
                          $IntakeBoxesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DrugBoxesTableReferences
                              ._intakeBoxesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DrugBoxesTableReferences(
                                db,
                                table,
                                p0,
                              ).intakeBoxesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'box_id',
                          typedResults: items,
                        ),
                      if (pharmacyOrdersRefs)
                        await $_getPrefetchedDataByColumns<
                          DrugBox,
                          $DrugBoxesTable,
                          PharmacyOrder,
                          $PharmacyOrdersTable
                        >(
                          currentTable: table,
                          referencedTable: $$DrugBoxesTableReferences
                              ._pharmacyOrdersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DrugBoxesTableReferences(
                                db,
                                table,
                                p0,
                              ).pharmacyOrdersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'box_id',
                          typedResults: items,
                        ),
                      if (scannedCodesRefs)
                        await $_getPrefetchedDataByColumns<
                          DrugBox,
                          $DrugBoxesTable,
                          ScannedCode,
                          $ScannedCodesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DrugBoxesTableReferences
                              ._scannedCodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DrugBoxesTableReferences(
                                db,
                                table,
                                p0,
                              ).scannedCodesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'box_id',
                          typedResults: items,
                        ),
                      if (asNeededDosesRefs)
                        await $_getPrefetchedDataByColumns<
                          DrugBox,
                          $DrugBoxesTable,
                          AsNeededDose,
                          $AsNeededDosesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DrugBoxesTableReferences
                              ._asNeededDosesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DrugBoxesTableReferences(
                                db,
                                table,
                                p0,
                              ).asNeededDosesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'box_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DrugBoxesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DrugBoxesTable,
      DrugBox,
      $$DrugBoxesTableFilterComposer,
      $$DrugBoxesTableOrderingComposer,
      $$DrugBoxesTableAnnotationComposer,
      $$DrugBoxesTableCreateCompanionBuilder,
      $$DrugBoxesTableUpdateCompanionBuilder,
      (DrugBox, $$DrugBoxesTableReferences),
      DrugBox,
      PrefetchHooks Function({
        bool drugId,
        bool intakeBoxesRefs,
        bool pharmacyOrdersRefs,
        bool scannedCodesRefs,
        bool asNeededDosesRefs,
      })
    >;
typedef $$IntakesTableCreateCompanionBuilder = IntakesCompanion Function({
  Value<int> id,
  required String label,
  required int minutes,
  Value<String?> formerTimes,
  Value<DateTime?> createdAt,
  Value<ReminderLevel?> reminderLevel,
  Value<bool> active,
});
typedef $$IntakesTableUpdateCompanionBuilder = IntakesCompanion Function({
  Value<int> id,
  Value<String> label,
  Value<int> minutes,
  Value<String?> formerTimes,
  Value<DateTime?> createdAt,
  Value<ReminderLevel?> reminderLevel,
  Value<bool> active,
});

final class $$IntakesTableReferences
    extends BaseReferences<_$AppDatabase, $IntakesTable, Intake> {
  $$IntakesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$IntakeDrugsTable, List<IntakeDrug>>
  _intakeDrugsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.intakeDrugs,
    aliasName: 'intakes__id__intake_drugs__intake_id',
  );

  $$IntakeDrugsTableProcessedTableManager get intakeDrugsRefs {
    final manager = $$IntakeDrugsTableTableManager(
      $_db,
      $_db.intakeDrugs,
    ).filter((f) => f.intakeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_intakeDrugsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$HistoryTable, List<HistoryEntry>>
  _historyRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.history,
    aliasName: 'intakes__id__history__intake_id',
  );

  $$HistoryTableProcessedTableManager get historyRefs {
    final manager = $$HistoryTableTableManager(
      $_db,
      $_db.history,
    ).filter((f) => f.intakeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_historyRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DoseStepsTable, List<DoseStep>>
  _doseStepsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.doseSteps,
    aliasName: 'intakes__id__dose_steps__intake_id',
  );

  $$DoseStepsTableProcessedTableManager get doseStepsRefs {
    final manager = $$DoseStepsTableTableManager(
      $_db,
      $_db.doseSteps,
    ).filter((f) => f.intakeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_doseStepsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$IntakesTableFilterComposer
    extends Composer<_$AppDatabase, $IntakesTable> {
  $$IntakesTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formerTimes => $composableBuilder(
    column: $table.formerTimes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ReminderLevel?, ReminderLevel, String>
  get reminderLevel => $composableBuilder(
    column: $table.reminderLevel,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> intakeDrugsRefs(
    Expression<bool> Function($$IntakeDrugsTableFilterComposer f) f,
  ) {
    final $$IntakeDrugsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeDrugs,
      getReferencedColumn: (t) => t.intakeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeDrugsTableFilterComposer(
            $db: $db,
            $table: $db.intakeDrugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> historyRefs(
    Expression<bool> Function($$HistoryTableFilterComposer f) f,
  ) {
    final $$HistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.history,
      getReferencedColumn: (t) => t.intakeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistoryTableFilterComposer(
            $db: $db,
            $table: $db.history,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> doseStepsRefs(
    Expression<bool> Function($$DoseStepsTableFilterComposer f) f,
  ) {
    final $$DoseStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseSteps,
      getReferencedColumn: (t) => t.intakeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseStepsTableFilterComposer(
            $db: $db,
            $table: $db.doseSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IntakesTableOrderingComposer
    extends Composer<_$AppDatabase, $IntakesTable> {
  $$IntakesTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formerTimes => $composableBuilder(
    column: $table.formerTimes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderLevel => $composableBuilder(
    column: $table.reminderLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IntakesTableAnnotationComposer
    extends Composer<_$AppDatabase, $IntakesTable> {
  $$IntakesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<String> get formerTimes => $composableBuilder(
    column: $table.formerTimes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReminderLevel?, String> get reminderLevel =>
      $composableBuilder(
        column: $table.reminderLevel,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  Expression<T> intakeDrugsRefs<T extends Object>(
    Expression<T> Function($$IntakeDrugsTableAnnotationComposer a) f,
  ) {
    final $$IntakeDrugsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeDrugs,
      getReferencedColumn: (t) => t.intakeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeDrugsTableAnnotationComposer(
            $db: $db,
            $table: $db.intakeDrugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> historyRefs<T extends Object>(
    Expression<T> Function($$HistoryTableAnnotationComposer a) f,
  ) {
    final $$HistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.history,
      getReferencedColumn: (t) => t.intakeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.history,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> doseStepsRefs<T extends Object>(
    Expression<T> Function($$DoseStepsTableAnnotationComposer a) f,
  ) {
    final $$DoseStepsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseSteps,
      getReferencedColumn: (t) => t.intakeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseStepsTableAnnotationComposer(
            $db: $db,
            $table: $db.doseSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IntakesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IntakesTable,
          Intake,
          $$IntakesTableFilterComposer,
          $$IntakesTableOrderingComposer,
          $$IntakesTableAnnotationComposer,
          $$IntakesTableCreateCompanionBuilder,
          $$IntakesTableUpdateCompanionBuilder,
          (Intake, $$IntakesTableReferences),
          Intake,
          PrefetchHooks Function({
            bool intakeDrugsRefs,
            bool historyRefs,
            bool doseStepsRefs,
          })
        > {
  $$IntakesTableTableManager(_$AppDatabase db, $IntakesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IntakesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IntakesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IntakesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<String?> formerTimes = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<ReminderLevel?> reminderLevel = const Value.absent(),
                Value<bool> active = const Value.absent(),
              }) => IntakesCompanion(
                id: id,
                label: label,
                minutes: minutes,
                formerTimes: formerTimes,
                createdAt: createdAt,
                reminderLevel: reminderLevel,
                active: active,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String label,
                required int minutes,
                Value<String?> formerTimes = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<ReminderLevel?> reminderLevel = const Value.absent(),
                Value<bool> active = const Value.absent(),
              }) => IntakesCompanion.insert(
                id: id,
                label: label,
                minutes: minutes,
                formerTimes: formerTimes,
                createdAt: createdAt,
                reminderLevel: reminderLevel,
                active: active,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IntakesTable, Intake>(table),
                  $$IntakesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                intakeDrugsRefs = false,
                historyRefs = false,
                doseStepsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (intakeDrugsRefs) db.intakeDrugs,
                    if (historyRefs) db.history,
                    if (doseStepsRefs) db.doseSteps,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (intakeDrugsRefs)
                        await $_getPrefetchedDataByColumns<
                          Intake,
                          $IntakesTable,
                          IntakeDrug,
                          $IntakeDrugsTable
                        >(
                          currentTable: table,
                          referencedTable: $$IntakesTableReferences
                              ._intakeDrugsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IntakesTableReferences(
                                db,
                                table,
                                p0,
                              ).intakeDrugsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'intake_id',
                          typedResults: items,
                        ),
                      if (historyRefs)
                        await $_getPrefetchedDataByColumns<
                          Intake,
                          $IntakesTable,
                          HistoryEntry,
                          $HistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$IntakesTableReferences
                              ._historyRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IntakesTableReferences(
                                db,
                                table,
                                p0,
                              ).historyRefs,
                          currentColumn: 'id',
                          referencedColumn: 'intake_id',
                          typedResults: items,
                        ),
                      if (doseStepsRefs)
                        await $_getPrefetchedDataByColumns<
                          Intake,
                          $IntakesTable,
                          DoseStep,
                          $DoseStepsTable
                        >(
                          currentTable: table,
                          referencedTable: $$IntakesTableReferences
                              ._doseStepsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IntakesTableReferences(
                                db,
                                table,
                                p0,
                              ).doseStepsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'intake_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$IntakesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IntakesTable,
      Intake,
      $$IntakesTableFilterComposer,
      $$IntakesTableOrderingComposer,
      $$IntakesTableAnnotationComposer,
      $$IntakesTableCreateCompanionBuilder,
      $$IntakesTableUpdateCompanionBuilder,
      (Intake, $$IntakesTableReferences),
      Intake,
      PrefetchHooks Function({
        bool intakeDrugsRefs,
        bool historyRefs,
        bool doseStepsRefs,
      })
    >;
typedef $$IntakeDrugsTableCreateCompanionBuilder =
    IntakeDrugsCompanion Function({
      Value<int> id,
      required int intakeId,
      required int drugId,
      required String dose,
      Value<int> weekdays,
      Value<int?> everyDays,
      Value<int?> everyMonths,
      Value<int?> dayParity,
      Value<DateTime?> startOn,
      Value<DateTime?> endOn,
      Value<DateTime?> addedAt,
      Value<DateTime?> removedAt,
    });
typedef $$IntakeDrugsTableUpdateCompanionBuilder =
    IntakeDrugsCompanion Function({
      Value<int> id,
      Value<int> intakeId,
      Value<int> drugId,
      Value<String> dose,
      Value<int> weekdays,
      Value<int?> everyDays,
      Value<int?> everyMonths,
      Value<int?> dayParity,
      Value<DateTime?> startOn,
      Value<DateTime?> endOn,
      Value<DateTime?> addedAt,
      Value<DateTime?> removedAt,
    });

final class $$IntakeDrugsTableReferences
    extends BaseReferences<_$AppDatabase, $IntakeDrugsTable, IntakeDrug> {
  $$IntakeDrugsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $IntakesTable _intakeIdTable(_$AppDatabase db) =>
      db.intakes.createAlias('intake_drugs__intake_id__intakes__id');

  $$IntakesTableProcessedTableManager get intakeId {
    final $_column = $_itemColumn<int>('intake_id')!;

    final manager = $$IntakesTableTableManager(
      $_db,
      $_db.intakes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_intakeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DrugsTable _drugIdTable(_$AppDatabase db) =>
      db.drugs.createAlias('intake_drugs__drug_id__drugs__id');

  $$DrugsTableProcessedTableManager get drugId {
    final $_column = $_itemColumn<int>('drug_id')!;

    final manager = $$DrugsTableTableManager(
      $_db,
      $_db.drugs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_drugIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$IntakeBoxesTable, List<IntakeBox>>
  _intakeBoxesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.intakeBoxes,
    aliasName: 'intake_drugs__id__intake_boxes__intake_drug_id',
  );

  $$IntakeBoxesTableProcessedTableManager get intakeBoxesRefs {
    final manager = $$IntakeBoxesTableTableManager(
      $_db,
      $_db.intakeBoxes,
    ).filter((f) => f.intakeDrugId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_intakeBoxesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$IntakeDrugsTableFilterComposer
    extends Composer<_$AppDatabase, $IntakeDrugsTable> {
  $$IntakeDrugsTableFilterComposer({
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

  ColumnFilters<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get everyDays => $composableBuilder(
    column: $table.everyDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get everyMonths => $composableBuilder(
    column: $table.everyMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayParity => $composableBuilder(
    column: $table.dayParity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, DateTime> get startOn =>
      $composableBuilder(
        column: $table.startOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, DateTime> get endOn =>
      $composableBuilder(
        column: $table.endOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get removedAt => $composableBuilder(
    column: $table.removedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$IntakesTableFilterComposer get intakeId {
    final $$IntakesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.intakeId,
      referencedTable: $db.intakes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakesTableFilterComposer(
            $db: $db,
            $table: $db.intakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugsTableFilterComposer get drugId {
    final $$DrugsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableFilterComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> intakeBoxesRefs(
    Expression<bool> Function($$IntakeBoxesTableFilterComposer f) f,
  ) {
    final $$IntakeBoxesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeBoxes,
      getReferencedColumn: (t) => t.intakeDrugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeBoxesTableFilterComposer(
            $db: $db,
            $table: $db.intakeBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IntakeDrugsTableOrderingComposer
    extends Composer<_$AppDatabase, $IntakeDrugsTable> {
  $$IntakeDrugsTableOrderingComposer({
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

  ColumnOrderings<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get everyDays => $composableBuilder(
    column: $table.everyDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get everyMonths => $composableBuilder(
    column: $table.everyMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayParity => $composableBuilder(
    column: $table.dayParity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startOn => $composableBuilder(
    column: $table.startOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endOn => $composableBuilder(
    column: $table.endOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get removedAt => $composableBuilder(
    column: $table.removedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$IntakesTableOrderingComposer get intakeId {
    final $$IntakesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.intakeId,
      referencedTable: $db.intakes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakesTableOrderingComposer(
            $db: $db,
            $table: $db.intakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugsTableOrderingComposer get drugId {
    final $$DrugsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableOrderingComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntakeDrugsTableAnnotationComposer
    extends Composer<_$AppDatabase, $IntakeDrugsTable> {
  $$IntakeDrugsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dose =>
      $composableBuilder(column: $table.dose, builder: (column) => column);

  GeneratedColumn<int> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);

  GeneratedColumn<int> get everyDays =>
      $composableBuilder(column: $table.everyDays, builder: (column) => column);

  GeneratedColumn<int> get everyMonths => $composableBuilder(
    column: $table.everyMonths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dayParity =>
      $composableBuilder(column: $table.dayParity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, DateTime> get startOn =>
      $composableBuilder(column: $table.startOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, DateTime> get endOn =>
      $composableBuilder(column: $table.endOn, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get removedAt =>
      $composableBuilder(column: $table.removedAt, builder: (column) => column);

  $$IntakesTableAnnotationComposer get intakeId {
    final $$IntakesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.intakeId,
      referencedTable: $db.intakes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakesTableAnnotationComposer(
            $db: $db,
            $table: $db.intakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugsTableAnnotationComposer get drugId {
    final $$DrugsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableAnnotationComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> intakeBoxesRefs<T extends Object>(
    Expression<T> Function($$IntakeBoxesTableAnnotationComposer a) f,
  ) {
    final $$IntakeBoxesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeBoxes,
      getReferencedColumn: (t) => t.intakeDrugId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeBoxesTableAnnotationComposer(
            $db: $db,
            $table: $db.intakeBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IntakeDrugsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IntakeDrugsTable,
          IntakeDrug,
          $$IntakeDrugsTableFilterComposer,
          $$IntakeDrugsTableOrderingComposer,
          $$IntakeDrugsTableAnnotationComposer,
          $$IntakeDrugsTableCreateCompanionBuilder,
          $$IntakeDrugsTableUpdateCompanionBuilder,
          (IntakeDrug, $$IntakeDrugsTableReferences),
          IntakeDrug,
          PrefetchHooks Function({
            bool intakeId,
            bool drugId,
            bool intakeBoxesRefs,
          })
        > {
  $$IntakeDrugsTableTableManager(_$AppDatabase db, $IntakeDrugsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IntakeDrugsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IntakeDrugsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IntakeDrugsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> intakeId = const Value.absent(),
                Value<int> drugId = const Value.absent(),
                Value<String> dose = const Value.absent(),
                Value<int> weekdays = const Value.absent(),
                Value<int?> everyDays = const Value.absent(),
                Value<int?> everyMonths = const Value.absent(),
                Value<int?> dayParity = const Value.absent(),
                Value<DateTime?> startOn = const Value.absent(),
                Value<DateTime?> endOn = const Value.absent(),
                Value<DateTime?> addedAt = const Value.absent(),
                Value<DateTime?> removedAt = const Value.absent(),
              }) => IntakeDrugsCompanion(
                id: id,
                intakeId: intakeId,
                drugId: drugId,
                dose: dose,
                weekdays: weekdays,
                everyDays: everyDays,
                everyMonths: everyMonths,
                dayParity: dayParity,
                startOn: startOn,
                endOn: endOn,
                addedAt: addedAt,
                removedAt: removedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int intakeId,
                required int drugId,
                required String dose,
                Value<int> weekdays = const Value.absent(),
                Value<int?> everyDays = const Value.absent(),
                Value<int?> everyMonths = const Value.absent(),
                Value<int?> dayParity = const Value.absent(),
                Value<DateTime?> startOn = const Value.absent(),
                Value<DateTime?> endOn = const Value.absent(),
                Value<DateTime?> addedAt = const Value.absent(),
                Value<DateTime?> removedAt = const Value.absent(),
              }) => IntakeDrugsCompanion.insert(
                id: id,
                intakeId: intakeId,
                drugId: drugId,
                dose: dose,
                weekdays: weekdays,
                everyDays: everyDays,
                everyMonths: everyMonths,
                dayParity: dayParity,
                startOn: startOn,
                endOn: endOn,
                addedAt: addedAt,
                removedAt: removedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IntakeDrugsTable, IntakeDrug>(table),
                  $$IntakeDrugsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({intakeId = false, drugId = false, intakeBoxesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (intakeBoxesRefs) db.intakeBoxes,
                  ],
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
                        if (intakeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.intakeId,
                            referencedTable: $$IntakeDrugsTableReferences
                                ._intakeIdTable(db),
                            referencedColumn: $$IntakeDrugsTableReferences
                                ._intakeIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (drugId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.drugId,
                            referencedTable: $$IntakeDrugsTableReferences
                                ._drugIdTable(db),
                            referencedColumn: $$IntakeDrugsTableReferences
                                ._drugIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (intakeBoxesRefs)
                        await $_getPrefetchedDataByColumns<
                          IntakeDrug,
                          $IntakeDrugsTable,
                          IntakeBox,
                          $IntakeBoxesTable
                        >(
                          currentTable: table,
                          referencedTable: $$IntakeDrugsTableReferences
                              ._intakeBoxesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IntakeDrugsTableReferences(
                                db,
                                table,
                                p0,
                              ).intakeBoxesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'intake_drug_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$IntakeDrugsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IntakeDrugsTable,
      IntakeDrug,
      $$IntakeDrugsTableFilterComposer,
      $$IntakeDrugsTableOrderingComposer,
      $$IntakeDrugsTableAnnotationComposer,
      $$IntakeDrugsTableCreateCompanionBuilder,
      $$IntakeDrugsTableUpdateCompanionBuilder,
      (IntakeDrug, $$IntakeDrugsTableReferences),
      IntakeDrug,
      PrefetchHooks Function({bool intakeId, bool drugId, bool intakeBoxesRefs})
    >;
typedef $$IntakeBoxesTableCreateCompanionBuilder =
    IntakeBoxesCompanion Function({
      Value<int> id,
      required int intakeDrugId,
      required int boxId,
      required double units,
    });
typedef $$IntakeBoxesTableUpdateCompanionBuilder =
    IntakeBoxesCompanion Function({
      Value<int> id,
      Value<int> intakeDrugId,
      Value<int> boxId,
      Value<double> units,
    });

final class $$IntakeBoxesTableReferences
    extends BaseReferences<_$AppDatabase, $IntakeBoxesTable, IntakeBox> {
  $$IntakeBoxesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $IntakeDrugsTable _intakeDrugIdTable(_$AppDatabase db) => db
      .intakeDrugs
      .createAlias('intake_boxes__intake_drug_id__intake_drugs__id');

  $$IntakeDrugsTableProcessedTableManager get intakeDrugId {
    final $_column = $_itemColumn<int>('intake_drug_id')!;

    final manager = $$IntakeDrugsTableTableManager(
      $_db,
      $_db.intakeDrugs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_intakeDrugIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DrugBoxesTable _boxIdTable(_$AppDatabase db) =>
      db.drugBoxes.createAlias('intake_boxes__box_id__drug_boxes__id');

  $$DrugBoxesTableProcessedTableManager get boxId {
    final $_column = $_itemColumn<int>('box_id')!;

    final manager = $$DrugBoxesTableTableManager(
      $_db,
      $_db.drugBoxes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_boxIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IntakeBoxesTableFilterComposer
    extends Composer<_$AppDatabase, $IntakeBoxesTable> {
  $$IntakeBoxesTableFilterComposer({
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

  ColumnFilters<double> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnFilters(column),
  );

  $$IntakeDrugsTableFilterComposer get intakeDrugId {
    final $$IntakeDrugsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.intakeDrugId,
      referencedTable: $db.intakeDrugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeDrugsTableFilterComposer(
            $db: $db,
            $table: $db.intakeDrugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugBoxesTableFilterComposer get boxId {
    final $$DrugBoxesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boxId,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableFilterComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntakeBoxesTableOrderingComposer
    extends Composer<_$AppDatabase, $IntakeBoxesTable> {
  $$IntakeBoxesTableOrderingComposer({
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

  ColumnOrderings<double> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnOrderings(column),
  );

  $$IntakeDrugsTableOrderingComposer get intakeDrugId {
    final $$IntakeDrugsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.intakeDrugId,
      referencedTable: $db.intakeDrugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeDrugsTableOrderingComposer(
            $db: $db,
            $table: $db.intakeDrugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugBoxesTableOrderingComposer get boxId {
    final $$DrugBoxesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boxId,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableOrderingComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntakeBoxesTableAnnotationComposer
    extends Composer<_$AppDatabase, $IntakeBoxesTable> {
  $$IntakeBoxesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  $$IntakeDrugsTableAnnotationComposer get intakeDrugId {
    final $$IntakeDrugsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.intakeDrugId,
      referencedTable: $db.intakeDrugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeDrugsTableAnnotationComposer(
            $db: $db,
            $table: $db.intakeDrugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugBoxesTableAnnotationComposer get boxId {
    final $$DrugBoxesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boxId,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableAnnotationComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntakeBoxesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IntakeBoxesTable,
          IntakeBox,
          $$IntakeBoxesTableFilterComposer,
          $$IntakeBoxesTableOrderingComposer,
          $$IntakeBoxesTableAnnotationComposer,
          $$IntakeBoxesTableCreateCompanionBuilder,
          $$IntakeBoxesTableUpdateCompanionBuilder,
          (IntakeBox, $$IntakeBoxesTableReferences),
          IntakeBox,
          PrefetchHooks Function({bool intakeDrugId, bool boxId})
        > {
  $$IntakeBoxesTableTableManager(_$AppDatabase db, $IntakeBoxesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IntakeBoxesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IntakeBoxesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IntakeBoxesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> intakeDrugId = const Value.absent(),
                Value<int> boxId = const Value.absent(),
                Value<double> units = const Value.absent(),
              }) => IntakeBoxesCompanion(
                id: id,
                intakeDrugId: intakeDrugId,
                boxId: boxId,
                units: units,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int intakeDrugId,
                required int boxId,
                required double units,
              }) => IntakeBoxesCompanion.insert(
                id: id,
                intakeDrugId: intakeDrugId,
                boxId: boxId,
                units: units,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IntakeBoxesTable, IntakeBox>(table),
                  $$IntakeBoxesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({intakeDrugId = false, boxId = false}) {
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
                    if (intakeDrugId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.intakeDrugId,
                        referencedTable: $$IntakeBoxesTableReferences
                            ._intakeDrugIdTable(db),
                        referencedColumn: $$IntakeBoxesTableReferences
                            ._intakeDrugIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (boxId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.boxId,
                        referencedTable: $$IntakeBoxesTableReferences
                            ._boxIdTable(db),
                        referencedColumn: $$IntakeBoxesTableReferences
                            ._boxIdTable(db)
                            .id,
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

typedef $$IntakeBoxesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IntakeBoxesTable,
      IntakeBox,
      $$IntakeBoxesTableFilterComposer,
      $$IntakeBoxesTableOrderingComposer,
      $$IntakeBoxesTableAnnotationComposer,
      $$IntakeBoxesTableCreateCompanionBuilder,
      $$IntakeBoxesTableUpdateCompanionBuilder,
      (IntakeBox, $$IntakeBoxesTableReferences),
      IntakeBox,
      PrefetchHooks Function({bool intakeDrugId, bool boxId})
    >;
typedef $$HistoryTableCreateCompanionBuilder = HistoryCompanion Function({
  Value<int> id,
  required int intakeId,
  required int drugId,
  required DateTime scheduledAt,
  required String dose,
  Value<String?> detail,
  required IntakeStatus status,
  Value<DateTime?> takenAt,
  Value<String?> note,
  required DateTime recordedAt,
});
typedef $$HistoryTableUpdateCompanionBuilder = HistoryCompanion Function({
  Value<int> id,
  Value<int> intakeId,
  Value<int> drugId,
  Value<DateTime> scheduledAt,
  Value<String> dose,
  Value<String?> detail,
  Value<IntakeStatus> status,
  Value<DateTime?> takenAt,
  Value<String?> note,
  Value<DateTime> recordedAt,
});

final class $$HistoryTableReferences
    extends BaseReferences<_$AppDatabase, $HistoryTable, HistoryEntry> {
  $$HistoryTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $IntakesTable _intakeIdTable(_$AppDatabase db) =>
      db.intakes.createAlias('history__intake_id__intakes__id');

  $$IntakesTableProcessedTableManager get intakeId {
    final $_column = $_itemColumn<int>('intake_id')!;

    final manager = $$IntakesTableTableManager(
      $_db,
      $_db.intakes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_intakeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DrugsTable _drugIdTable(_$AppDatabase db) =>
      db.drugs.createAlias('history__drug_id__drugs__id');

  $$DrugsTableProcessedTableManager get drugId {
    final $_column = $_itemColumn<int>('drug_id')!;

    final manager = $$DrugsTableTableManager(
      $_db,
      $_db.drugs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_drugIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HistoryTableFilterComposer
    extends Composer<_$AppDatabase, $HistoryTable> {
  $$HistoryTableFilterComposer({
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

  ColumnFilters<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<IntakeStatus, IntakeStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$IntakesTableFilterComposer get intakeId {
    final $$IntakesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.intakeId,
      referencedTable: $db.intakes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakesTableFilterComposer(
            $db: $db,
            $table: $db.intakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugsTableFilterComposer get drugId {
    final $$DrugsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableFilterComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $HistoryTable> {
  $$HistoryTableOrderingComposer({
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

  ColumnOrderings<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$IntakesTableOrderingComposer get intakeId {
    final $$IntakesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.intakeId,
      referencedTable: $db.intakes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakesTableOrderingComposer(
            $db: $db,
            $table: $db.intakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugsTableOrderingComposer get drugId {
    final $$DrugsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableOrderingComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistoryTable> {
  $$HistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dose =>
      $composableBuilder(column: $table.dose, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumnWithTypeConverter<IntakeStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $$IntakesTableAnnotationComposer get intakeId {
    final $$IntakesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.intakeId,
      referencedTable: $db.intakes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakesTableAnnotationComposer(
            $db: $db,
            $table: $db.intakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugsTableAnnotationComposer get drugId {
    final $$DrugsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableAnnotationComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HistoryTable,
          HistoryEntry,
          $$HistoryTableFilterComposer,
          $$HistoryTableOrderingComposer,
          $$HistoryTableAnnotationComposer,
          $$HistoryTableCreateCompanionBuilder,
          $$HistoryTableUpdateCompanionBuilder,
          (HistoryEntry, $$HistoryTableReferences),
          HistoryEntry,
          PrefetchHooks Function({bool intakeId, bool drugId})
        > {
  $$HistoryTableTableManager(_$AppDatabase db, $HistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> intakeId = const Value.absent(),
                Value<int> drugId = const Value.absent(),
                Value<DateTime> scheduledAt = const Value.absent(),
                Value<String> dose = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<IntakeStatus> status = const Value.absent(),
                Value<DateTime?> takenAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
              }) => HistoryCompanion(
                id: id,
                intakeId: intakeId,
                drugId: drugId,
                scheduledAt: scheduledAt,
                dose: dose,
                detail: detail,
                status: status,
                takenAt: takenAt,
                note: note,
                recordedAt: recordedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int intakeId,
                required int drugId,
                required DateTime scheduledAt,
                required String dose,
                Value<String?> detail = const Value.absent(),
                required IntakeStatus status,
                Value<DateTime?> takenAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime recordedAt,
              }) => HistoryCompanion.insert(
                id: id,
                intakeId: intakeId,
                drugId: drugId,
                scheduledAt: scheduledAt,
                dose: dose,
                detail: detail,
                status: status,
                takenAt: takenAt,
                note: note,
                recordedAt: recordedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HistoryTable, HistoryEntry>(table),
                  $$HistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({intakeId = false, drugId = false}) {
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
                    if (intakeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.intakeId,
                        referencedTable: $$HistoryTableReferences
                            ._intakeIdTable(db),
                        referencedColumn: $$HistoryTableReferences
                            ._intakeIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (drugId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.drugId,
                        referencedTable: $$HistoryTableReferences._drugIdTable(
                          db,
                        ),
                        referencedColumn: $$HistoryTableReferences
                            ._drugIdTable(db)
                            .id,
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

typedef $$HistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HistoryTable,
      HistoryEntry,
      $$HistoryTableFilterComposer,
      $$HistoryTableOrderingComposer,
      $$HistoryTableAnnotationComposer,
      $$HistoryTableCreateCompanionBuilder,
      $$HistoryTableUpdateCompanionBuilder,
      (HistoryEntry, $$HistoryTableReferences),
      HistoryEntry,
      PrefetchHooks Function({bool intakeId, bool drugId})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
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
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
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
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$MeasurementsTableCreateCompanionBuilder =
    MeasurementsCompanion Function({
      Value<int> id,
      required String parameter,
      required double value,
      Value<double?> value2,
      required DateTime measuredAt,
      Value<String?> note,
      required DateTime recordedAt,
    });
typedef $$MeasurementsTableUpdateCompanionBuilder =
    MeasurementsCompanion Function({
      Value<int> id,
      Value<String> parameter,
      Value<double> value,
      Value<double?> value2,
      Value<DateTime> measuredAt,
      Value<String?> note,
      Value<DateTime> recordedAt,
    });

class $$MeasurementsTableFilterComposer
    extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableFilterComposer({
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

  ColumnFilters<String> get parameter => $composableBuilder(
    column: $table.parameter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value2 => $composableBuilder(
    column: $table.value2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MeasurementsTableOrderingComposer
    extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableOrderingComposer({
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

  ColumnOrderings<String> get parameter => $composableBuilder(
    column: $table.parameter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value2 => $composableBuilder(
    column: $table.value2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MeasurementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get parameter =>
      $composableBuilder(column: $table.parameter, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<double> get value2 =>
      $composableBuilder(column: $table.value2, builder: (column) => column);

  GeneratedColumn<DateTime> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );
}

class $$MeasurementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MeasurementsTable,
          Measurement,
          $$MeasurementsTableFilterComposer,
          $$MeasurementsTableOrderingComposer,
          $$MeasurementsTableAnnotationComposer,
          $$MeasurementsTableCreateCompanionBuilder,
          $$MeasurementsTableUpdateCompanionBuilder,
          (
            Measurement,
            BaseReferences<_$AppDatabase, $MeasurementsTable, Measurement>,
          ),
          Measurement,
          PrefetchHooks Function()
        > {
  $$MeasurementsTableTableManager(_$AppDatabase db, $MeasurementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeasurementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> parameter = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<double?> value2 = const Value.absent(),
                Value<DateTime> measuredAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
              }) => MeasurementsCompanion(
                id: id,
                parameter: parameter,
                value: value,
                value2: value2,
                measuredAt: measuredAt,
                note: note,
                recordedAt: recordedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String parameter,
                required double value,
                Value<double?> value2 = const Value.absent(),
                required DateTime measuredAt,
                Value<String?> note = const Value.absent(),
                required DateTime recordedAt,
              }) => MeasurementsCompanion.insert(
                id: id,
                parameter: parameter,
                value: value,
                value2: value2,
                measuredAt: measuredAt,
                note: note,
                recordedAt: recordedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MeasurementsTable, Measurement>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MeasurementsTable,
                    Measurement
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MeasurementsTable,
      Measurement,
      $$MeasurementsTableFilterComposer,
      $$MeasurementsTableOrderingComposer,
      $$MeasurementsTableAnnotationComposer,
      $$MeasurementsTableCreateCompanionBuilder,
      $$MeasurementsTableUpdateCompanionBuilder,
      (
        Measurement,
        BaseReferences<_$AppDatabase, $MeasurementsTable, Measurement>,
      ),
      Measurement,
      PrefetchHooks Function()
    >;
typedef $$CustomParametersTableCreateCompanionBuilder =
    CustomParametersCompanion Function({
      Value<int> id,
      required String name,
      required String unit,
      required ParameterKind kind,
      Value<bool> twoValues,
    });
typedef $$CustomParametersTableUpdateCompanionBuilder =
    CustomParametersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> unit,
      Value<ParameterKind> kind,
      Value<bool> twoValues,
    });

class $$CustomParametersTableFilterComposer
    extends Composer<_$AppDatabase, $CustomParametersTable> {
  $$CustomParametersTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ParameterKind, ParameterKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get twoValues => $composableBuilder(
    column: $table.twoValues,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomParametersTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomParametersTable> {
  $$CustomParametersTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get twoValues => $composableBuilder(
    column: $table.twoValues,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomParametersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomParametersTable> {
  $$CustomParametersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ParameterKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get twoValues =>
      $composableBuilder(column: $table.twoValues, builder: (column) => column);
}

class $$CustomParametersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomParametersTable,
          CustomParameter,
          $$CustomParametersTableFilterComposer,
          $$CustomParametersTableOrderingComposer,
          $$CustomParametersTableAnnotationComposer,
          $$CustomParametersTableCreateCompanionBuilder,
          $$CustomParametersTableUpdateCompanionBuilder,
          (
            CustomParameter,
            BaseReferences<
              _$AppDatabase,
              $CustomParametersTable,
              CustomParameter
            >,
          ),
          CustomParameter,
          PrefetchHooks Function()
        > {
  $$CustomParametersTableTableManager(
    _$AppDatabase db,
    $CustomParametersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomParametersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomParametersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomParametersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<ParameterKind> kind = const Value.absent(),
                Value<bool> twoValues = const Value.absent(),
              }) => CustomParametersCompanion(
                id: id,
                name: name,
                unit: unit,
                kind: kind,
                twoValues: twoValues,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String unit,
                required ParameterKind kind,
                Value<bool> twoValues = const Value.absent(),
              }) => CustomParametersCompanion.insert(
                id: id,
                name: name,
                unit: unit,
                kind: kind,
                twoValues: twoValues,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomParametersTable, CustomParameter>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CustomParametersTable,
                    CustomParameter
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomParametersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomParametersTable,
      CustomParameter,
      $$CustomParametersTableFilterComposer,
      $$CustomParametersTableOrderingComposer,
      $$CustomParametersTableAnnotationComposer,
      $$CustomParametersTableCreateCompanionBuilder,
      $$CustomParametersTableUpdateCompanionBuilder,
      (
        CustomParameter,
        BaseReferences<_$AppDatabase, $CustomParametersTable, CustomParameter>,
      ),
      CustomParameter,
      PrefetchHooks Function()
    >;
typedef $$AppointmentsTableCreateCompanionBuilder =
    AppointmentsCompanion Function({
      Value<int> id,
      required AppointmentKind kind,
      Value<String?> title,
      required DateTime at,
      Value<String?> place,
      Value<String?> notes,
      required String reminders,
      Value<bool> beforeIntake,
      Value<bool> resultsHandled,
    });
typedef $$AppointmentsTableUpdateCompanionBuilder =
    AppointmentsCompanion Function({
      Value<int> id,
      Value<AppointmentKind> kind,
      Value<String?> title,
      Value<DateTime> at,
      Value<String?> place,
      Value<String?> notes,
      Value<String> reminders,
      Value<bool> beforeIntake,
      Value<bool> resultsHandled,
    });

class $$AppointmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AppointmentsTable> {
  $$AppointmentsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<AppointmentKind, AppointmentKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminders => $composableBuilder(
    column: $table.reminders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get beforeIntake => $composableBuilder(
    column: $table.beforeIntake,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get resultsHandled => $composableBuilder(
    column: $table.resultsHandled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppointmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppointmentsTable> {
  $$AppointmentsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminders => $composableBuilder(
    column: $table.reminders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get beforeIntake => $composableBuilder(
    column: $table.beforeIntake,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get resultsHandled => $composableBuilder(
    column: $table.resultsHandled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppointmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppointmentsTable> {
  $$AppointmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AppointmentKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get reminders =>
      $composableBuilder(column: $table.reminders, builder: (column) => column);

  GeneratedColumn<bool> get beforeIntake => $composableBuilder(
    column: $table.beforeIntake,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get resultsHandled => $composableBuilder(
    column: $table.resultsHandled,
    builder: (column) => column,
  );
}

class $$AppointmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppointmentsTable,
          Appointment,
          $$AppointmentsTableFilterComposer,
          $$AppointmentsTableOrderingComposer,
          $$AppointmentsTableAnnotationComposer,
          $$AppointmentsTableCreateCompanionBuilder,
          $$AppointmentsTableUpdateCompanionBuilder,
          (
            Appointment,
            BaseReferences<_$AppDatabase, $AppointmentsTable, Appointment>,
          ),
          Appointment,
          PrefetchHooks Function()
        > {
  $$AppointmentsTableTableManager(_$AppDatabase db, $AppointmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppointmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppointmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppointmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<AppointmentKind> kind = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> reminders = const Value.absent(),
                Value<bool> beforeIntake = const Value.absent(),
                Value<bool> resultsHandled = const Value.absent(),
              }) => AppointmentsCompanion(
                id: id,
                kind: kind,
                title: title,
                at: at,
                place: place,
                notes: notes,
                reminders: reminders,
                beforeIntake: beforeIntake,
                resultsHandled: resultsHandled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required AppointmentKind kind,
                Value<String?> title = const Value.absent(),
                required DateTime at,
                Value<String?> place = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required String reminders,
                Value<bool> beforeIntake = const Value.absent(),
                Value<bool> resultsHandled = const Value.absent(),
              }) => AppointmentsCompanion.insert(
                id: id,
                kind: kind,
                title: title,
                at: at,
                place: place,
                notes: notes,
                reminders: reminders,
                beforeIntake: beforeIntake,
                resultsHandled: resultsHandled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppointmentsTable, Appointment>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppointmentsTable,
                    Appointment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppointmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppointmentsTable,
      Appointment,
      $$AppointmentsTableFilterComposer,
      $$AppointmentsTableOrderingComposer,
      $$AppointmentsTableAnnotationComposer,
      $$AppointmentsTableCreateCompanionBuilder,
      $$AppointmentsTableUpdateCompanionBuilder,
      (
        Appointment,
        BaseReferences<_$AppDatabase, $AppointmentsTable, Appointment>,
      ),
      Appointment,
      PrefetchHooks Function()
    >;
typedef $$DoseStepsTableCreateCompanionBuilder = DoseStepsCompanion Function({
  Value<int> id,
  required int intakeId,
  required int drugId,
  required DateTime startOn,
  Value<String?> dose,
  Value<String?> parts,
});
typedef $$DoseStepsTableUpdateCompanionBuilder = DoseStepsCompanion Function({
  Value<int> id,
  Value<int> intakeId,
  Value<int> drugId,
  Value<DateTime> startOn,
  Value<String?> dose,
  Value<String?> parts,
});

final class $$DoseStepsTableReferences
    extends BaseReferences<_$AppDatabase, $DoseStepsTable, DoseStep> {
  $$DoseStepsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $IntakesTable _intakeIdTable(_$AppDatabase db) =>
      db.intakes.createAlias('dose_steps__intake_id__intakes__id');

  $$IntakesTableProcessedTableManager get intakeId {
    final $_column = $_itemColumn<int>('intake_id')!;

    final manager = $$IntakesTableTableManager(
      $_db,
      $_db.intakes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_intakeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DrugsTable _drugIdTable(_$AppDatabase db) =>
      db.drugs.createAlias('dose_steps__drug_id__drugs__id');

  $$DrugsTableProcessedTableManager get drugId {
    final $_column = $_itemColumn<int>('drug_id')!;

    final manager = $$DrugsTableTableManager(
      $_db,
      $_db.drugs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_drugIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DoseStepsTableFilterComposer
    extends Composer<_$AppDatabase, $DoseStepsTable> {
  $$DoseStepsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, DateTime> get startOn =>
      $composableBuilder(
        column: $table.startOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parts => $composableBuilder(
    column: $table.parts,
    builder: (column) => ColumnFilters(column),
  );

  $$IntakesTableFilterComposer get intakeId {
    final $$IntakesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.intakeId,
      referencedTable: $db.intakes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakesTableFilterComposer(
            $db: $db,
            $table: $db.intakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugsTableFilterComposer get drugId {
    final $$DrugsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableFilterComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoseStepsTableOrderingComposer
    extends Composer<_$AppDatabase, $DoseStepsTable> {
  $$DoseStepsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startOn => $composableBuilder(
    column: $table.startOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parts => $composableBuilder(
    column: $table.parts,
    builder: (column) => ColumnOrderings(column),
  );

  $$IntakesTableOrderingComposer get intakeId {
    final $$IntakesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.intakeId,
      referencedTable: $db.intakes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakesTableOrderingComposer(
            $db: $db,
            $table: $db.intakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugsTableOrderingComposer get drugId {
    final $$DrugsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableOrderingComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoseStepsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DoseStepsTable> {
  $$DoseStepsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, DateTime> get startOn =>
      $composableBuilder(column: $table.startOn, builder: (column) => column);

  GeneratedColumn<String> get dose =>
      $composableBuilder(column: $table.dose, builder: (column) => column);

  GeneratedColumn<String> get parts =>
      $composableBuilder(column: $table.parts, builder: (column) => column);

  $$IntakesTableAnnotationComposer get intakeId {
    final $$IntakesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.intakeId,
      referencedTable: $db.intakes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakesTableAnnotationComposer(
            $db: $db,
            $table: $db.intakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugsTableAnnotationComposer get drugId {
    final $$DrugsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableAnnotationComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoseStepsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DoseStepsTable,
          DoseStep,
          $$DoseStepsTableFilterComposer,
          $$DoseStepsTableOrderingComposer,
          $$DoseStepsTableAnnotationComposer,
          $$DoseStepsTableCreateCompanionBuilder,
          $$DoseStepsTableUpdateCompanionBuilder,
          (DoseStep, $$DoseStepsTableReferences),
          DoseStep,
          PrefetchHooks Function({bool intakeId, bool drugId})
        > {
  $$DoseStepsTableTableManager(_$AppDatabase db, $DoseStepsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DoseStepsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DoseStepsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DoseStepsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> intakeId = const Value.absent(),
                Value<int> drugId = const Value.absent(),
                Value<DateTime> startOn = const Value.absent(),
                Value<String?> dose = const Value.absent(),
                Value<String?> parts = const Value.absent(),
              }) => DoseStepsCompanion(
                id: id,
                intakeId: intakeId,
                drugId: drugId,
                startOn: startOn,
                dose: dose,
                parts: parts,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int intakeId,
                required int drugId,
                required DateTime startOn,
                Value<String?> dose = const Value.absent(),
                Value<String?> parts = const Value.absent(),
              }) => DoseStepsCompanion.insert(
                id: id,
                intakeId: intakeId,
                drugId: drugId,
                startOn: startOn,
                dose: dose,
                parts: parts,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DoseStepsTable, DoseStep>(table),
                  $$DoseStepsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({intakeId = false, drugId = false}) {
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
                    if (intakeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.intakeId,
                        referencedTable: $$DoseStepsTableReferences
                            ._intakeIdTable(db),
                        referencedColumn: $$DoseStepsTableReferences
                            ._intakeIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (drugId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.drugId,
                        referencedTable: $$DoseStepsTableReferences
                            ._drugIdTable(db),
                        referencedColumn: $$DoseStepsTableReferences
                            ._drugIdTable(db)
                            .id,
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

typedef $$DoseStepsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DoseStepsTable,
      DoseStep,
      $$DoseStepsTableFilterComposer,
      $$DoseStepsTableOrderingComposer,
      $$DoseStepsTableAnnotationComposer,
      $$DoseStepsTableCreateCompanionBuilder,
      $$DoseStepsTableUpdateCompanionBuilder,
      (DoseStep, $$DoseStepsTableReferences),
      DoseStep,
      PrefetchHooks Function({bool intakeId, bool drugId})
    >;
typedef $$PharmacyOrdersTableCreateCompanionBuilder =
    PharmacyOrdersCompanion Function({
      Value<int> id,
      required int drugId,
      required int boxId,
      required int count,
      Value<int?> size,
      required DateTime orderedOn,
    });
typedef $$PharmacyOrdersTableUpdateCompanionBuilder =
    PharmacyOrdersCompanion Function({
      Value<int> id,
      Value<int> drugId,
      Value<int> boxId,
      Value<int> count,
      Value<int?> size,
      Value<DateTime> orderedOn,
    });

final class $$PharmacyOrdersTableReferences
    extends BaseReferences<_$AppDatabase, $PharmacyOrdersTable, PharmacyOrder> {
  $$PharmacyOrdersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DrugsTable _drugIdTable(_$AppDatabase db) =>
      db.drugs.createAlias('pharmacy_orders__drug_id__drugs__id');

  $$DrugsTableProcessedTableManager get drugId {
    final $_column = $_itemColumn<int>('drug_id')!;

    final manager = $$DrugsTableTableManager(
      $_db,
      $_db.drugs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_drugIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DrugBoxesTable _boxIdTable(_$AppDatabase db) =>
      db.drugBoxes.createAlias('pharmacy_orders__box_id__drug_boxes__id');

  $$DrugBoxesTableProcessedTableManager get boxId {
    final $_column = $_itemColumn<int>('box_id')!;

    final manager = $$DrugBoxesTableTableManager(
      $_db,
      $_db.drugBoxes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_boxIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PharmacyOrdersTableFilterComposer
    extends Composer<_$AppDatabase, $PharmacyOrdersTable> {
  $$PharmacyOrdersTableFilterComposer({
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

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, DateTime> get orderedOn =>
      $composableBuilder(
        column: $table.orderedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$DrugsTableFilterComposer get drugId {
    final $$DrugsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableFilterComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugBoxesTableFilterComposer get boxId {
    final $$DrugBoxesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boxId,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableFilterComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PharmacyOrdersTableOrderingComposer
    extends Composer<_$AppDatabase, $PharmacyOrdersTable> {
  $$PharmacyOrdersTableOrderingComposer({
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

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get orderedOn => $composableBuilder(
    column: $table.orderedOn,
    builder: (column) => ColumnOrderings(column),
  );

  $$DrugsTableOrderingComposer get drugId {
    final $$DrugsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableOrderingComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugBoxesTableOrderingComposer get boxId {
    final $$DrugBoxesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boxId,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableOrderingComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PharmacyOrdersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PharmacyOrdersTable> {
  $$PharmacyOrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, DateTime> get orderedOn =>
      $composableBuilder(column: $table.orderedOn, builder: (column) => column);

  $$DrugsTableAnnotationComposer get drugId {
    final $$DrugsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableAnnotationComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugBoxesTableAnnotationComposer get boxId {
    final $$DrugBoxesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boxId,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableAnnotationComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PharmacyOrdersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PharmacyOrdersTable,
          PharmacyOrder,
          $$PharmacyOrdersTableFilterComposer,
          $$PharmacyOrdersTableOrderingComposer,
          $$PharmacyOrdersTableAnnotationComposer,
          $$PharmacyOrdersTableCreateCompanionBuilder,
          $$PharmacyOrdersTableUpdateCompanionBuilder,
          (PharmacyOrder, $$PharmacyOrdersTableReferences),
          PharmacyOrder,
          PrefetchHooks Function({bool drugId, bool boxId})
        > {
  $$PharmacyOrdersTableTableManager(
    _$AppDatabase db,
    $PharmacyOrdersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PharmacyOrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PharmacyOrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PharmacyOrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> drugId = const Value.absent(),
                Value<int> boxId = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int?> size = const Value.absent(),
                Value<DateTime> orderedOn = const Value.absent(),
              }) => PharmacyOrdersCompanion(
                id: id,
                drugId: drugId,
                boxId: boxId,
                count: count,
                size: size,
                orderedOn: orderedOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int drugId,
                required int boxId,
                required int count,
                Value<int?> size = const Value.absent(),
                required DateTime orderedOn,
              }) => PharmacyOrdersCompanion.insert(
                id: id,
                drugId: drugId,
                boxId: boxId,
                count: count,
                size: size,
                orderedOn: orderedOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PharmacyOrdersTable, PharmacyOrder>(table),
                  $$PharmacyOrdersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({drugId = false, boxId = false}) {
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
                    if (drugId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.drugId,
                        referencedTable: $$PharmacyOrdersTableReferences
                            ._drugIdTable(db),
                        referencedColumn: $$PharmacyOrdersTableReferences
                            ._drugIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (boxId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.boxId,
                        referencedTable: $$PharmacyOrdersTableReferences
                            ._boxIdTable(db),
                        referencedColumn: $$PharmacyOrdersTableReferences
                            ._boxIdTable(db)
                            .id,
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

typedef $$PharmacyOrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PharmacyOrdersTable,
      PharmacyOrder,
      $$PharmacyOrdersTableFilterComposer,
      $$PharmacyOrdersTableOrderingComposer,
      $$PharmacyOrdersTableAnnotationComposer,
      $$PharmacyOrdersTableCreateCompanionBuilder,
      $$PharmacyOrdersTableUpdateCompanionBuilder,
      (PharmacyOrder, $$PharmacyOrdersTableReferences),
      PharmacyOrder,
      PrefetchHooks Function({bool drugId, bool boxId})
    >;
typedef $$ScannedCodesTableCreateCompanionBuilder =
    ScannedCodesCompanion Function({
      required String code,
      required int drugId,
      Value<int?> boxId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ScannedCodesTableUpdateCompanionBuilder =
    ScannedCodesCompanion Function({
      Value<String> code,
      Value<int> drugId,
      Value<int?> boxId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ScannedCodesTableReferences
    extends BaseReferences<_$AppDatabase, $ScannedCodesTable, ScannedCode> {
  $$ScannedCodesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DrugsTable _drugIdTable(_$AppDatabase db) =>
      db.drugs.createAlias('scanned_codes__drug_id__drugs__id');

  $$DrugsTableProcessedTableManager get drugId {
    final $_column = $_itemColumn<int>('drug_id')!;

    final manager = $$DrugsTableTableManager(
      $_db,
      $_db.drugs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_drugIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DrugBoxesTable _boxIdTable(_$AppDatabase db) =>
      db.drugBoxes.createAlias('scanned_codes__box_id__drug_boxes__id');

  $$DrugBoxesTableProcessedTableManager? get boxId {
    final $_column = $_itemColumn<int>('box_id');
    if ($_column == null) return null;
    final manager = $$DrugBoxesTableTableManager(
      $_db,
      $_db.drugBoxes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_boxIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ScannedCodesTableFilterComposer
    extends Composer<_$AppDatabase, $ScannedCodesTable> {
  $$ScannedCodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DrugsTableFilterComposer get drugId {
    final $$DrugsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableFilterComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugBoxesTableFilterComposer get boxId {
    final $$DrugBoxesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boxId,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableFilterComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScannedCodesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScannedCodesTable> {
  $$ScannedCodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DrugsTableOrderingComposer get drugId {
    final $$DrugsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableOrderingComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugBoxesTableOrderingComposer get boxId {
    final $$DrugBoxesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boxId,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableOrderingComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScannedCodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScannedCodesTable> {
  $$ScannedCodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DrugsTableAnnotationComposer get drugId {
    final $$DrugsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableAnnotationComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugBoxesTableAnnotationComposer get boxId {
    final $$DrugBoxesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boxId,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableAnnotationComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScannedCodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScannedCodesTable,
          ScannedCode,
          $$ScannedCodesTableFilterComposer,
          $$ScannedCodesTableOrderingComposer,
          $$ScannedCodesTableAnnotationComposer,
          $$ScannedCodesTableCreateCompanionBuilder,
          $$ScannedCodesTableUpdateCompanionBuilder,
          (ScannedCode, $$ScannedCodesTableReferences),
          ScannedCode,
          PrefetchHooks Function({bool drugId, bool boxId})
        > {
  $$ScannedCodesTableTableManager(_$AppDatabase db, $ScannedCodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScannedCodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScannedCodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScannedCodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<int> drugId = const Value.absent(),
                Value<int?> boxId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScannedCodesCompanion(
                code: code,
                drugId: drugId,
                boxId: boxId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required int drugId,
                Value<int?> boxId = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ScannedCodesCompanion.insert(
                code: code,
                drugId: drugId,
                boxId: boxId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScannedCodesTable, ScannedCode>(table),
                  $$ScannedCodesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({drugId = false, boxId = false}) {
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
                    if (drugId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.drugId,
                        referencedTable: $$ScannedCodesTableReferences
                            ._drugIdTable(db),
                        referencedColumn: $$ScannedCodesTableReferences
                            ._drugIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (boxId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.boxId,
                        referencedTable: $$ScannedCodesTableReferences
                            ._boxIdTable(db),
                        referencedColumn: $$ScannedCodesTableReferences
                            ._boxIdTable(db)
                            .id,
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

typedef $$ScannedCodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScannedCodesTable,
      ScannedCode,
      $$ScannedCodesTableFilterComposer,
      $$ScannedCodesTableOrderingComposer,
      $$ScannedCodesTableAnnotationComposer,
      $$ScannedCodesTableCreateCompanionBuilder,
      $$ScannedCodesTableUpdateCompanionBuilder,
      (ScannedCode, $$ScannedCodesTableReferences),
      ScannedCode,
      PrefetchHooks Function({bool drugId, bool boxId})
    >;
typedef $$AsNeededDosesTableCreateCompanionBuilder =
    AsNeededDosesCompanion Function({
      Value<int> id,
      required int drugId,
      Value<int?> boxId,
      Value<double?> units,
      required String dose,
      required DateTime takenAt,
      Value<String?> note,
      required DateTime recordedAt,
    });
typedef $$AsNeededDosesTableUpdateCompanionBuilder =
    AsNeededDosesCompanion Function({
      Value<int> id,
      Value<int> drugId,
      Value<int?> boxId,
      Value<double?> units,
      Value<String> dose,
      Value<DateTime> takenAt,
      Value<String?> note,
      Value<DateTime> recordedAt,
    });

final class $$AsNeededDosesTableReferences
    extends BaseReferences<_$AppDatabase, $AsNeededDosesTable, AsNeededDose> {
  $$AsNeededDosesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DrugsTable _drugIdTable(_$AppDatabase db) =>
      db.drugs.createAlias('as_needed_doses__drug_id__drugs__id');

  $$DrugsTableProcessedTableManager get drugId {
    final $_column = $_itemColumn<int>('drug_id')!;

    final manager = $$DrugsTableTableManager(
      $_db,
      $_db.drugs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_drugIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DrugBoxesTable _boxIdTable(_$AppDatabase db) =>
      db.drugBoxes.createAlias('as_needed_doses__box_id__drug_boxes__id');

  $$DrugBoxesTableProcessedTableManager? get boxId {
    final $_column = $_itemColumn<int>('box_id');
    if ($_column == null) return null;
    final manager = $$DrugBoxesTableTableManager(
      $_db,
      $_db.drugBoxes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_boxIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AsNeededDosesTableFilterComposer
    extends Composer<_$AppDatabase, $AsNeededDosesTable> {
  $$AsNeededDosesTableFilterComposer({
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

  ColumnFilters<double> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DrugsTableFilterComposer get drugId {
    final $$DrugsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableFilterComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugBoxesTableFilterComposer get boxId {
    final $$DrugBoxesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boxId,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableFilterComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AsNeededDosesTableOrderingComposer
    extends Composer<_$AppDatabase, $AsNeededDosesTable> {
  $$AsNeededDosesTableOrderingComposer({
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

  ColumnOrderings<double> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DrugsTableOrderingComposer get drugId {
    final $$DrugsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableOrderingComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugBoxesTableOrderingComposer get boxId {
    final $$DrugBoxesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boxId,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableOrderingComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AsNeededDosesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AsNeededDosesTable> {
  $$AsNeededDosesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumn<String> get dose =>
      $composableBuilder(column: $table.dose, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $$DrugsTableAnnotationComposer get drugId {
    final $$DrugsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.drugId,
      referencedTable: $db.drugs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugsTableAnnotationComposer(
            $db: $db,
            $table: $db.drugs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DrugBoxesTableAnnotationComposer get boxId {
    final $$DrugBoxesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boxId,
      referencedTable: $db.drugBoxes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DrugBoxesTableAnnotationComposer(
            $db: $db,
            $table: $db.drugBoxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AsNeededDosesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AsNeededDosesTable,
          AsNeededDose,
          $$AsNeededDosesTableFilterComposer,
          $$AsNeededDosesTableOrderingComposer,
          $$AsNeededDosesTableAnnotationComposer,
          $$AsNeededDosesTableCreateCompanionBuilder,
          $$AsNeededDosesTableUpdateCompanionBuilder,
          (AsNeededDose, $$AsNeededDosesTableReferences),
          AsNeededDose,
          PrefetchHooks Function({bool drugId, bool boxId})
        > {
  $$AsNeededDosesTableTableManager(_$AppDatabase db, $AsNeededDosesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AsNeededDosesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AsNeededDosesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AsNeededDosesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> drugId = const Value.absent(),
                Value<int?> boxId = const Value.absent(),
                Value<double?> units = const Value.absent(),
                Value<String> dose = const Value.absent(),
                Value<DateTime> takenAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
              }) => AsNeededDosesCompanion(
                id: id,
                drugId: drugId,
                boxId: boxId,
                units: units,
                dose: dose,
                takenAt: takenAt,
                note: note,
                recordedAt: recordedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int drugId,
                Value<int?> boxId = const Value.absent(),
                Value<double?> units = const Value.absent(),
                required String dose,
                required DateTime takenAt,
                Value<String?> note = const Value.absent(),
                required DateTime recordedAt,
              }) => AsNeededDosesCompanion.insert(
                id: id,
                drugId: drugId,
                boxId: boxId,
                units: units,
                dose: dose,
                takenAt: takenAt,
                note: note,
                recordedAt: recordedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AsNeededDosesTable, AsNeededDose>(table),
                  $$AsNeededDosesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({drugId = false, boxId = false}) {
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
                    if (drugId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.drugId,
                        referencedTable: $$AsNeededDosesTableReferences
                            ._drugIdTable(db),
                        referencedColumn: $$AsNeededDosesTableReferences
                            ._drugIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (boxId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.boxId,
                        referencedTable: $$AsNeededDosesTableReferences
                            ._boxIdTable(db),
                        referencedColumn: $$AsNeededDosesTableReferences
                            ._boxIdTable(db)
                            .id,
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

typedef $$AsNeededDosesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AsNeededDosesTable,
      AsNeededDose,
      $$AsNeededDosesTableFilterComposer,
      $$AsNeededDosesTableOrderingComposer,
      $$AsNeededDosesTableAnnotationComposer,
      $$AsNeededDosesTableCreateCompanionBuilder,
      $$AsNeededDosesTableUpdateCompanionBuilder,
      (AsNeededDose, $$AsNeededDosesTableReferences),
      AsNeededDose,
      PrefetchHooks Function({bool drugId, bool boxId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DrugsTableTableManager get drugs =>
      $$DrugsTableTableManager(_db, _db.drugs);
  $$DrugBoxesTableTableManager get drugBoxes =>
      $$DrugBoxesTableTableManager(_db, _db.drugBoxes);
  $$IntakesTableTableManager get intakes =>
      $$IntakesTableTableManager(_db, _db.intakes);
  $$IntakeDrugsTableTableManager get intakeDrugs =>
      $$IntakeDrugsTableTableManager(_db, _db.intakeDrugs);
  $$IntakeBoxesTableTableManager get intakeBoxes =>
      $$IntakeBoxesTableTableManager(_db, _db.intakeBoxes);
  $$HistoryTableTableManager get history =>
      $$HistoryTableTableManager(_db, _db.history);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$MeasurementsTableTableManager get measurements =>
      $$MeasurementsTableTableManager(_db, _db.measurements);
  $$CustomParametersTableTableManager get customParameters =>
      $$CustomParametersTableTableManager(_db, _db.customParameters);
  $$AppointmentsTableTableManager get appointments =>
      $$AppointmentsTableTableManager(_db, _db.appointments);
  $$DoseStepsTableTableManager get doseSteps =>
      $$DoseStepsTableTableManager(_db, _db.doseSteps);
  $$PharmacyOrdersTableTableManager get pharmacyOrders =>
      $$PharmacyOrdersTableTableManager(_db, _db.pharmacyOrders);
  $$ScannedCodesTableTableManager get scannedCodes =>
      $$ScannedCodesTableTableManager(_db, _db.scannedCodes);
  $$AsNeededDosesTableTableManager get asNeededDoses =>
      $$AsNeededDosesTableTableManager(_db, _db.asNeededDoses);
}
