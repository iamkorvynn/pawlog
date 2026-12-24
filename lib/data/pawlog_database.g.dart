// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pawlog_database.dart';

// ignore_for_file: type=lint
class $PetsTable extends Pets with TableInfo<$PetsTable, Pet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PetsTable(this.attachedDatabase, [this._alias]);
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
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speciesMeta = const VerificationMeta(
    'species',
  );
  @override
  late final GeneratedColumn<String> species = GeneratedColumn<String>(
    'species',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _breedMeta = const VerificationMeta('breed');
  @override
  late final GeneratedColumn<String> breed = GeneratedColumn<String>(
    'breed',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _dateOfBirthMeta = const VerificationMeta(
    'dateOfBirth',
  );
  @override
  late final GeneratedColumn<DateTime> dateOfBirth = GeneratedColumn<DateTime>(
    'date_of_birth',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetWeightKgMeta = const VerificationMeta(
    'targetWeightKg',
  );
  @override
  late final GeneratedColumn<double> targetWeightKg = GeneratedColumn<double>(
    'target_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _microchipMeta = const VerificationMeta(
    'microchip',
  );
  @override
  late final GeneratedColumn<String> microchip = GeneratedColumn<String>(
    'microchip',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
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
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    species,
    breed,
    sex,
    dateOfBirth,
    weightKg,
    targetWeightKg,
    microchip,
    photoPath,
    notes,
    isArchived,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pet> instance, {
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
    if (data.containsKey('species')) {
      context.handle(
        _speciesMeta,
        species.isAcceptableOrUnknown(data['species']!, _speciesMeta),
      );
    } else if (isInserting) {
      context.missing(_speciesMeta);
    }
    if (data.containsKey('breed')) {
      context.handle(
        _breedMeta,
        breed.isAcceptableOrUnknown(data['breed']!, _breedMeta),
      );
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    }
    if (data.containsKey('date_of_birth')) {
      context.handle(
        _dateOfBirthMeta,
        dateOfBirth.isAcceptableOrUnknown(
          data['date_of_birth']!,
          _dateOfBirthMeta,
        ),
      );
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('target_weight_kg')) {
      context.handle(
        _targetWeightKgMeta,
        targetWeightKg.isAcceptableOrUnknown(
          data['target_weight_kg']!,
          _targetWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('microchip')) {
      context.handle(
        _microchipMeta,
        microchip.isAcceptableOrUnknown(data['microchip']!, _microchipMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      species: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species'],
      )!,
      breed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}breed'],
      ),
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      )!,
      dateOfBirth: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_of_birth'],
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      targetWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_weight_kg'],
      ),
      microchip: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}microchip'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PetsTable createAlias(String alias) {
    return $PetsTable(attachedDatabase, alias);
  }
}

class Pet extends DataClass implements Insertable<Pet> {
  final int id;
  final String name;
  final String species;
  final String? breed;
  final String sex;
  final DateTime? dateOfBirth;
  final double? weightKg;
  final double? targetWeightKg;
  final String? microchip;
  final String? photoPath;
  final String? notes;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Pet({
    required this.id,
    required this.name,
    required this.species,
    this.breed,
    required this.sex,
    this.dateOfBirth,
    this.weightKg,
    this.targetWeightKg,
    this.microchip,
    this.photoPath,
    this.notes,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['species'] = Variable<String>(species);
    if (!nullToAbsent || breed != null) {
      map['breed'] = Variable<String>(breed);
    }
    map['sex'] = Variable<String>(sex);
    if (!nullToAbsent || dateOfBirth != null) {
      map['date_of_birth'] = Variable<DateTime>(dateOfBirth);
    }
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || targetWeightKg != null) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg);
    }
    if (!nullToAbsent || microchip != null) {
      map['microchip'] = Variable<String>(microchip);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PetsCompanion toCompanion(bool nullToAbsent) {
    return PetsCompanion(
      id: Value(id),
      name: Value(name),
      species: Value(species),
      breed: breed == null && nullToAbsent
          ? const Value.absent()
          : Value(breed),
      sex: Value(sex),
      dateOfBirth: dateOfBirth == null && nullToAbsent
          ? const Value.absent()
          : Value(dateOfBirth),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      targetWeightKg: targetWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(targetWeightKg),
      microchip: microchip == null && nullToAbsent
          ? const Value.absent()
          : Value(microchip),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Pet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pet(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      species: serializer.fromJson<String>(json['species']),
      breed: serializer.fromJson<String?>(json['breed']),
      sex: serializer.fromJson<String>(json['sex']),
      dateOfBirth: serializer.fromJson<DateTime?>(json['dateOfBirth']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      targetWeightKg: serializer.fromJson<double?>(json['targetWeightKg']),
      microchip: serializer.fromJson<String?>(json['microchip']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      notes: serializer.fromJson<String?>(json['notes']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'species': serializer.toJson<String>(species),
      'breed': serializer.toJson<String?>(breed),
      'sex': serializer.toJson<String>(sex),
      'dateOfBirth': serializer.toJson<DateTime?>(dateOfBirth),
      'weightKg': serializer.toJson<double?>(weightKg),
      'targetWeightKg': serializer.toJson<double?>(targetWeightKg),
      'microchip': serializer.toJson<String?>(microchip),
      'photoPath': serializer.toJson<String?>(photoPath),
      'notes': serializer.toJson<String?>(notes),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Pet copyWith({
    int? id,
    String? name,
    String? species,
    Value<String?> breed = const Value.absent(),
    String? sex,
    Value<DateTime?> dateOfBirth = const Value.absent(),
    Value<double?> weightKg = const Value.absent(),
    Value<double?> targetWeightKg = const Value.absent(),
    Value<String?> microchip = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Pet(
    id: id ?? this.id,
    name: name ?? this.name,
    species: species ?? this.species,
    breed: breed.present ? breed.value : this.breed,
    sex: sex ?? this.sex,
    dateOfBirth: dateOfBirth.present ? dateOfBirth.value : this.dateOfBirth,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    targetWeightKg: targetWeightKg.present
        ? targetWeightKg.value
        : this.targetWeightKg,
    microchip: microchip.present ? microchip.value : this.microchip,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    notes: notes.present ? notes.value : this.notes,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Pet copyWithCompanion(PetsCompanion data) {
    return Pet(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      species: data.species.present ? data.species.value : this.species,
      breed: data.breed.present ? data.breed.value : this.breed,
      sex: data.sex.present ? data.sex.value : this.sex,
      dateOfBirth: data.dateOfBirth.present
          ? data.dateOfBirth.value
          : this.dateOfBirth,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      targetWeightKg: data.targetWeightKg.present
          ? data.targetWeightKg.value
          : this.targetWeightKg,
      microchip: data.microchip.present ? data.microchip.value : this.microchip,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      notes: data.notes.present ? data.notes.value : this.notes,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pet(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('species: $species, ')
          ..write('breed: $breed, ')
          ..write('sex: $sex, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('weightKg: $weightKg, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('microchip: $microchip, ')
          ..write('photoPath: $photoPath, ')
          ..write('notes: $notes, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    species,
    breed,
    sex,
    dateOfBirth,
    weightKg,
    targetWeightKg,
    microchip,
    photoPath,
    notes,
    isArchived,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pet &&
          other.id == this.id &&
          other.name == this.name &&
          other.species == this.species &&
          other.breed == this.breed &&
          other.sex == this.sex &&
          other.dateOfBirth == this.dateOfBirth &&
          other.weightKg == this.weightKg &&
          other.targetWeightKg == this.targetWeightKg &&
          other.microchip == this.microchip &&
          other.photoPath == this.photoPath &&
          other.notes == this.notes &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PetsCompanion extends UpdateCompanion<Pet> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> species;
  final Value<String?> breed;
  final Value<String> sex;
  final Value<DateTime?> dateOfBirth;
  final Value<double?> weightKg;
  final Value<double?> targetWeightKg;
  final Value<String?> microchip;
  final Value<String?> photoPath;
  final Value<String?> notes;
  final Value<bool> isArchived;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const PetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.species = const Value.absent(),
    this.breed = const Value.absent(),
    this.sex = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.microchip = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.notes = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PetsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String species,
    this.breed = const Value.absent(),
    this.sex = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.microchip = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.notes = const Value.absent(),
    this.isArchived = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       species = Value(species),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Pet> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? species,
    Expression<String>? breed,
    Expression<String>? sex,
    Expression<DateTime>? dateOfBirth,
    Expression<double>? weightKg,
    Expression<double>? targetWeightKg,
    Expression<String>? microchip,
    Expression<String>? photoPath,
    Expression<String>? notes,
    Expression<bool>? isArchived,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (species != null) 'species': species,
      if (breed != null) 'breed': breed,
      if (sex != null) 'sex': sex,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      if (weightKg != null) 'weight_kg': weightKg,
      if (targetWeightKg != null) 'target_weight_kg': targetWeightKg,
      if (microchip != null) 'microchip': microchip,
      if (photoPath != null) 'photo_path': photoPath,
      if (notes != null) 'notes': notes,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PetsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? species,
    Value<String?>? breed,
    Value<String>? sex,
    Value<DateTime?>? dateOfBirth,
    Value<double?>? weightKg,
    Value<double?>? targetWeightKg,
    Value<String?>? microchip,
    Value<String?>? photoPath,
    Value<String?>? notes,
    Value<bool>? isArchived,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return PetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      sex: sex ?? this.sex,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      weightKg: weightKg ?? this.weightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      microchip: microchip ?? this.microchip,
      photoPath: photoPath ?? this.photoPath,
      notes: notes ?? this.notes,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (species.present) {
      map['species'] = Variable<String>(species.value);
    }
    if (breed.present) {
      map['breed'] = Variable<String>(breed.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (dateOfBirth.present) {
      map['date_of_birth'] = Variable<DateTime>(dateOfBirth.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (targetWeightKg.present) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg.value);
    }
    if (microchip.present) {
      map['microchip'] = Variable<String>(microchip.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('species: $species, ')
          ..write('breed: $breed, ')
          ..write('sex: $sex, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('weightKg: $weightKg, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('microchip: $microchip, ')
          ..write('photoPath: $photoPath, ')
          ..write('notes: $notes, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CareSchedulesTable extends CareSchedules
    with TableInfo<$CareSchedulesTable, CareSchedule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CareSchedulesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _careTypeMeta = const VerificationMeta(
    'careType',
  );
  @override
  late final GeneratedColumn<String> careType = GeneratedColumn<String>(
    'care_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastCompletedAtMeta = const VerificationMeta(
    'lastCompletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastCompletedAt =
      GeneratedColumn<DateTime>(
        'last_completed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nextDueAtMeta = const VerificationMeta(
    'nextDueAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextDueAt = GeneratedColumn<DateTime>(
    'next_due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snoozedUntilMeta = const VerificationMeta(
    'snoozedUntil',
  );
  @override
  late final GeneratedColumn<DateTime> snoozedUntil = GeneratedColumn<DateTime>(
    'snoozed_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    careType,
    label,
    intervalDays,
    startDate,
    lastCompletedAt,
    nextDueAt,
    snoozedUntil,
    isEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'care_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<CareSchedule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('care_type')) {
      context.handle(
        _careTypeMeta,
        careType.isAcceptableOrUnknown(data['care_type']!, _careTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_careTypeMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_intervalDaysMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('last_completed_at')) {
      context.handle(
        _lastCompletedAtMeta,
        lastCompletedAt.isAcceptableOrUnknown(
          data['last_completed_at']!,
          _lastCompletedAtMeta,
        ),
      );
    }
    if (data.containsKey('next_due_at')) {
      context.handle(
        _nextDueAtMeta,
        nextDueAt.isAcceptableOrUnknown(data['next_due_at']!, _nextDueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_nextDueAtMeta);
    }
    if (data.containsKey('snoozed_until')) {
      context.handle(
        _snoozedUntilMeta,
        snoozedUntil.isAcceptableOrUnknown(
          data['snoozed_until']!,
          _snoozedUntilMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CareSchedule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CareSchedule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      careType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}care_type'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      lastCompletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_completed_at'],
      ),
      nextDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_due_at'],
      )!,
      snoozedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}snoozed_until'],
      ),
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
    );
  }

  @override
  $CareSchedulesTable createAlias(String alias) {
    return $CareSchedulesTable(attachedDatabase, alias);
  }
}

class CareSchedule extends DataClass implements Insertable<CareSchedule> {
  final int id;
  final int petId;
  final String careType;
  final String? label;
  final int intervalDays;
  final DateTime startDate;
  final DateTime? lastCompletedAt;
  final DateTime nextDueAt;
  final DateTime? snoozedUntil;
  final bool isEnabled;
  const CareSchedule({
    required this.id,
    required this.petId,
    required this.careType,
    this.label,
    required this.intervalDays,
    required this.startDate,
    this.lastCompletedAt,
    required this.nextDueAt,
    this.snoozedUntil,
    required this.isEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['care_type'] = Variable<String>(careType);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['interval_days'] = Variable<int>(intervalDays);
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || lastCompletedAt != null) {
      map['last_completed_at'] = Variable<DateTime>(lastCompletedAt);
    }
    map['next_due_at'] = Variable<DateTime>(nextDueAt);
    if (!nullToAbsent || snoozedUntil != null) {
      map['snoozed_until'] = Variable<DateTime>(snoozedUntil);
    }
    map['is_enabled'] = Variable<bool>(isEnabled);
    return map;
  }

  CareSchedulesCompanion toCompanion(bool nullToAbsent) {
    return CareSchedulesCompanion(
      id: Value(id),
      petId: Value(petId),
      careType: Value(careType),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      intervalDays: Value(intervalDays),
      startDate: Value(startDate),
      lastCompletedAt: lastCompletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCompletedAt),
      nextDueAt: Value(nextDueAt),
      snoozedUntil: snoozedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozedUntil),
      isEnabled: Value(isEnabled),
    );
  }

  factory CareSchedule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CareSchedule(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      careType: serializer.fromJson<String>(json['careType']),
      label: serializer.fromJson<String?>(json['label']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      lastCompletedAt: serializer.fromJson<DateTime?>(json['lastCompletedAt']),
      nextDueAt: serializer.fromJson<DateTime>(json['nextDueAt']),
      snoozedUntil: serializer.fromJson<DateTime?>(json['snoozedUntil']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'careType': serializer.toJson<String>(careType),
      'label': serializer.toJson<String?>(label),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'startDate': serializer.toJson<DateTime>(startDate),
      'lastCompletedAt': serializer.toJson<DateTime?>(lastCompletedAt),
      'nextDueAt': serializer.toJson<DateTime>(nextDueAt),
      'snoozedUntil': serializer.toJson<DateTime?>(snoozedUntil),
      'isEnabled': serializer.toJson<bool>(isEnabled),
    };
  }

  CareSchedule copyWith({
    int? id,
    int? petId,
    String? careType,
    Value<String?> label = const Value.absent(),
    int? intervalDays,
    DateTime? startDate,
    Value<DateTime?> lastCompletedAt = const Value.absent(),
    DateTime? nextDueAt,
    Value<DateTime?> snoozedUntil = const Value.absent(),
    bool? isEnabled,
  }) => CareSchedule(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    careType: careType ?? this.careType,
    label: label.present ? label.value : this.label,
    intervalDays: intervalDays ?? this.intervalDays,
    startDate: startDate ?? this.startDate,
    lastCompletedAt: lastCompletedAt.present
        ? lastCompletedAt.value
        : this.lastCompletedAt,
    nextDueAt: nextDueAt ?? this.nextDueAt,
    snoozedUntil: snoozedUntil.present ? snoozedUntil.value : this.snoozedUntil,
    isEnabled: isEnabled ?? this.isEnabled,
  );
  CareSchedule copyWithCompanion(CareSchedulesCompanion data) {
    return CareSchedule(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      careType: data.careType.present ? data.careType.value : this.careType,
      label: data.label.present ? data.label.value : this.label,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      lastCompletedAt: data.lastCompletedAt.present
          ? data.lastCompletedAt.value
          : this.lastCompletedAt,
      nextDueAt: data.nextDueAt.present ? data.nextDueAt.value : this.nextDueAt,
      snoozedUntil: data.snoozedUntil.present
          ? data.snoozedUntil.value
          : this.snoozedUntil,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CareSchedule(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('careType: $careType, ')
          ..write('label: $label, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('startDate: $startDate, ')
          ..write('lastCompletedAt: $lastCompletedAt, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('isEnabled: $isEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    careType,
    label,
    intervalDays,
    startDate,
    lastCompletedAt,
    nextDueAt,
    snoozedUntil,
    isEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CareSchedule &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.careType == this.careType &&
          other.label == this.label &&
          other.intervalDays == this.intervalDays &&
          other.startDate == this.startDate &&
          other.lastCompletedAt == this.lastCompletedAt &&
          other.nextDueAt == this.nextDueAt &&
          other.snoozedUntil == this.snoozedUntil &&
          other.isEnabled == this.isEnabled);
}

class CareSchedulesCompanion extends UpdateCompanion<CareSchedule> {
  final Value<int> id;
  final Value<int> petId;
  final Value<String> careType;
  final Value<String?> label;
  final Value<int> intervalDays;
  final Value<DateTime> startDate;
  final Value<DateTime?> lastCompletedAt;
  final Value<DateTime> nextDueAt;
  final Value<DateTime?> snoozedUntil;
  final Value<bool> isEnabled;
  const CareSchedulesCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.careType = const Value.absent(),
    this.label = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.startDate = const Value.absent(),
    this.lastCompletedAt = const Value.absent(),
    this.nextDueAt = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
    this.isEnabled = const Value.absent(),
  });
  CareSchedulesCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required String careType,
    this.label = const Value.absent(),
    required int intervalDays,
    required DateTime startDate,
    this.lastCompletedAt = const Value.absent(),
    required DateTime nextDueAt,
    this.snoozedUntil = const Value.absent(),
    this.isEnabled = const Value.absent(),
  }) : petId = Value(petId),
       careType = Value(careType),
       intervalDays = Value(intervalDays),
       startDate = Value(startDate),
       nextDueAt = Value(nextDueAt);
  static Insertable<CareSchedule> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<String>? careType,
    Expression<String>? label,
    Expression<int>? intervalDays,
    Expression<DateTime>? startDate,
    Expression<DateTime>? lastCompletedAt,
    Expression<DateTime>? nextDueAt,
    Expression<DateTime>? snoozedUntil,
    Expression<bool>? isEnabled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (careType != null) 'care_type': careType,
      if (label != null) 'label': label,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (startDate != null) 'start_date': startDate,
      if (lastCompletedAt != null) 'last_completed_at': lastCompletedAt,
      if (nextDueAt != null) 'next_due_at': nextDueAt,
      if (snoozedUntil != null) 'snoozed_until': snoozedUntil,
      if (isEnabled != null) 'is_enabled': isEnabled,
    });
  }

  CareSchedulesCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<String>? careType,
    Value<String?>? label,
    Value<int>? intervalDays,
    Value<DateTime>? startDate,
    Value<DateTime?>? lastCompletedAt,
    Value<DateTime>? nextDueAt,
    Value<DateTime?>? snoozedUntil,
    Value<bool>? isEnabled,
  }) {
    return CareSchedulesCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      careType: careType ?? this.careType,
      label: label ?? this.label,
      intervalDays: intervalDays ?? this.intervalDays,
      startDate: startDate ?? this.startDate,
      lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
      nextDueAt: nextDueAt ?? this.nextDueAt,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (careType.present) {
      map['care_type'] = Variable<String>(careType.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (lastCompletedAt.present) {
      map['last_completed_at'] = Variable<DateTime>(lastCompletedAt.value);
    }
    if (nextDueAt.present) {
      map['next_due_at'] = Variable<DateTime>(nextDueAt.value);
    }
    if (snoozedUntil.present) {
      map['snoozed_until'] = Variable<DateTime>(snoozedUntil.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CareSchedulesCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('careType: $careType, ')
          ..write('label: $label, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('startDate: $startDate, ')
          ..write('lastCompletedAt: $lastCompletedAt, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('isEnabled: $isEnabled')
          ..write(')'))
        .toString();
  }
}

class $CareLogsTable extends CareLogs with TableInfo<$CareLogsTable, CareLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CareLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _scheduleIdMeta = const VerificationMeta(
    'scheduleId',
  );
  @override
  late final GeneratedColumn<int> scheduleId = GeneratedColumn<int>(
    'schedule_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES care_schedules (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _careTypeMeta = const VerificationMeta(
    'careType',
  );
  @override
  late final GeneratedColumn<String> careType = GeneratedColumn<String>(
    'care_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _performedAtMeta = const VerificationMeta(
    'performedAt',
  );
  @override
  late final GeneratedColumn<DateTime> performedAt = GeneratedColumn<DateTime>(
    'performed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _wasSkippedMeta = const VerificationMeta(
    'wasSkipped',
  );
  @override
  late final GeneratedColumn<bool> wasSkipped = GeneratedColumn<bool>(
    'was_skipped',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("was_skipped" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _previousDueAtMeta = const VerificationMeta(
    'previousDueAt',
  );
  @override
  late final GeneratedColumn<DateTime> previousDueAt =
      GeneratedColumn<DateTime>(
        'previous_due_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _previousLastCompletedAtMeta =
      const VerificationMeta('previousLastCompletedAt');
  @override
  late final GeneratedColumn<DateTime> previousLastCompletedAt =
      GeneratedColumn<DateTime>(
        'previous_last_completed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _previousSnoozedUntilMeta =
      const VerificationMeta('previousSnoozedUntil');
  @override
  late final GeneratedColumn<DateTime> previousSnoozedUntil =
      GeneratedColumn<DateTime>(
        'previous_snoozed_until',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    scheduleId,
    careType,
    label,
    performedAt,
    notes,
    wasSkipped,
    previousDueAt,
    previousLastCompletedAt,
    previousSnoozedUntil,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'care_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<CareLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
        _scheduleIdMeta,
        scheduleId.isAcceptableOrUnknown(data['schedule_id']!, _scheduleIdMeta),
      );
    }
    if (data.containsKey('care_type')) {
      context.handle(
        _careTypeMeta,
        careType.isAcceptableOrUnknown(data['care_type']!, _careTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_careTypeMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('performed_at')) {
      context.handle(
        _performedAtMeta,
        performedAt.isAcceptableOrUnknown(
          data['performed_at']!,
          _performedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_performedAtMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('was_skipped')) {
      context.handle(
        _wasSkippedMeta,
        wasSkipped.isAcceptableOrUnknown(data['was_skipped']!, _wasSkippedMeta),
      );
    }
    if (data.containsKey('previous_due_at')) {
      context.handle(
        _previousDueAtMeta,
        previousDueAt.isAcceptableOrUnknown(
          data['previous_due_at']!,
          _previousDueAtMeta,
        ),
      );
    }
    if (data.containsKey('previous_last_completed_at')) {
      context.handle(
        _previousLastCompletedAtMeta,
        previousLastCompletedAt.isAcceptableOrUnknown(
          data['previous_last_completed_at']!,
          _previousLastCompletedAtMeta,
        ),
      );
    }
    if (data.containsKey('previous_snoozed_until')) {
      context.handle(
        _previousSnoozedUntilMeta,
        previousSnoozedUntil.isAcceptableOrUnknown(
          data['previous_snoozed_until']!,
          _previousSnoozedUntilMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CareLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CareLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schedule_id'],
      ),
      careType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}care_type'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      performedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}performed_at'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      wasSkipped: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}was_skipped'],
      )!,
      previousDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}previous_due_at'],
      ),
      previousLastCompletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}previous_last_completed_at'],
      ),
      previousSnoozedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}previous_snoozed_until'],
      ),
    );
  }

  @override
  $CareLogsTable createAlias(String alias) {
    return $CareLogsTable(attachedDatabase, alias);
  }
}

class CareLog extends DataClass implements Insertable<CareLog> {
  final int id;
  final int petId;
  final int? scheduleId;
  final String careType;
  final String? label;
  final DateTime performedAt;
  final String? notes;
  final bool wasSkipped;
  final DateTime? previousDueAt;
  final DateTime? previousLastCompletedAt;
  final DateTime? previousSnoozedUntil;
  const CareLog({
    required this.id,
    required this.petId,
    this.scheduleId,
    required this.careType,
    this.label,
    required this.performedAt,
    this.notes,
    required this.wasSkipped,
    this.previousDueAt,
    this.previousLastCompletedAt,
    this.previousSnoozedUntil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    if (!nullToAbsent || scheduleId != null) {
      map['schedule_id'] = Variable<int>(scheduleId);
    }
    map['care_type'] = Variable<String>(careType);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['performed_at'] = Variable<DateTime>(performedAt);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['was_skipped'] = Variable<bool>(wasSkipped);
    if (!nullToAbsent || previousDueAt != null) {
      map['previous_due_at'] = Variable<DateTime>(previousDueAt);
    }
    if (!nullToAbsent || previousLastCompletedAt != null) {
      map['previous_last_completed_at'] = Variable<DateTime>(
        previousLastCompletedAt,
      );
    }
    if (!nullToAbsent || previousSnoozedUntil != null) {
      map['previous_snoozed_until'] = Variable<DateTime>(previousSnoozedUntil);
    }
    return map;
  }

  CareLogsCompanion toCompanion(bool nullToAbsent) {
    return CareLogsCompanion(
      id: Value(id),
      petId: Value(petId),
      scheduleId: scheduleId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduleId),
      careType: Value(careType),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      performedAt: Value(performedAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      wasSkipped: Value(wasSkipped),
      previousDueAt: previousDueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(previousDueAt),
      previousLastCompletedAt: previousLastCompletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(previousLastCompletedAt),
      previousSnoozedUntil: previousSnoozedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(previousSnoozedUntil),
    );
  }

  factory CareLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CareLog(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      scheduleId: serializer.fromJson<int?>(json['scheduleId']),
      careType: serializer.fromJson<String>(json['careType']),
      label: serializer.fromJson<String?>(json['label']),
      performedAt: serializer.fromJson<DateTime>(json['performedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      wasSkipped: serializer.fromJson<bool>(json['wasSkipped']),
      previousDueAt: serializer.fromJson<DateTime?>(json['previousDueAt']),
      previousLastCompletedAt: serializer.fromJson<DateTime?>(
        json['previousLastCompletedAt'],
      ),
      previousSnoozedUntil: serializer.fromJson<DateTime?>(
        json['previousSnoozedUntil'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'scheduleId': serializer.toJson<int?>(scheduleId),
      'careType': serializer.toJson<String>(careType),
      'label': serializer.toJson<String?>(label),
      'performedAt': serializer.toJson<DateTime>(performedAt),
      'notes': serializer.toJson<String?>(notes),
      'wasSkipped': serializer.toJson<bool>(wasSkipped),
      'previousDueAt': serializer.toJson<DateTime?>(previousDueAt),
      'previousLastCompletedAt': serializer.toJson<DateTime?>(
        previousLastCompletedAt,
      ),
      'previousSnoozedUntil': serializer.toJson<DateTime?>(
        previousSnoozedUntil,
      ),
    };
  }

  CareLog copyWith({
    int? id,
    int? petId,
    Value<int?> scheduleId = const Value.absent(),
    String? careType,
    Value<String?> label = const Value.absent(),
    DateTime? performedAt,
    Value<String?> notes = const Value.absent(),
    bool? wasSkipped,
    Value<DateTime?> previousDueAt = const Value.absent(),
    Value<DateTime?> previousLastCompletedAt = const Value.absent(),
    Value<DateTime?> previousSnoozedUntil = const Value.absent(),
  }) => CareLog(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    scheduleId: scheduleId.present ? scheduleId.value : this.scheduleId,
    careType: careType ?? this.careType,
    label: label.present ? label.value : this.label,
    performedAt: performedAt ?? this.performedAt,
    notes: notes.present ? notes.value : this.notes,
    wasSkipped: wasSkipped ?? this.wasSkipped,
    previousDueAt: previousDueAt.present
        ? previousDueAt.value
        : this.previousDueAt,
    previousLastCompletedAt: previousLastCompletedAt.present
        ? previousLastCompletedAt.value
        : this.previousLastCompletedAt,
    previousSnoozedUntil: previousSnoozedUntil.present
        ? previousSnoozedUntil.value
        : this.previousSnoozedUntil,
  );
  CareLog copyWithCompanion(CareLogsCompanion data) {
    return CareLog(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      careType: data.careType.present ? data.careType.value : this.careType,
      label: data.label.present ? data.label.value : this.label,
      performedAt: data.performedAt.present
          ? data.performedAt.value
          : this.performedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      wasSkipped: data.wasSkipped.present
          ? data.wasSkipped.value
          : this.wasSkipped,
      previousDueAt: data.previousDueAt.present
          ? data.previousDueAt.value
          : this.previousDueAt,
      previousLastCompletedAt: data.previousLastCompletedAt.present
          ? data.previousLastCompletedAt.value
          : this.previousLastCompletedAt,
      previousSnoozedUntil: data.previousSnoozedUntil.present
          ? data.previousSnoozedUntil.value
          : this.previousSnoozedUntil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CareLog(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('careType: $careType, ')
          ..write('label: $label, ')
          ..write('performedAt: $performedAt, ')
          ..write('notes: $notes, ')
          ..write('wasSkipped: $wasSkipped, ')
          ..write('previousDueAt: $previousDueAt, ')
          ..write('previousLastCompletedAt: $previousLastCompletedAt, ')
          ..write('previousSnoozedUntil: $previousSnoozedUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    scheduleId,
    careType,
    label,
    performedAt,
    notes,
    wasSkipped,
    previousDueAt,
    previousLastCompletedAt,
    previousSnoozedUntil,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CareLog &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.scheduleId == this.scheduleId &&
          other.careType == this.careType &&
          other.label == this.label &&
          other.performedAt == this.performedAt &&
          other.notes == this.notes &&
          other.wasSkipped == this.wasSkipped &&
          other.previousDueAt == this.previousDueAt &&
          other.previousLastCompletedAt == this.previousLastCompletedAt &&
          other.previousSnoozedUntil == this.previousSnoozedUntil);
}

class CareLogsCompanion extends UpdateCompanion<CareLog> {
  final Value<int> id;
  final Value<int> petId;
  final Value<int?> scheduleId;
  final Value<String> careType;
  final Value<String?> label;
  final Value<DateTime> performedAt;
  final Value<String?> notes;
  final Value<bool> wasSkipped;
  final Value<DateTime?> previousDueAt;
  final Value<DateTime?> previousLastCompletedAt;
  final Value<DateTime?> previousSnoozedUntil;
  const CareLogsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.careType = const Value.absent(),
    this.label = const Value.absent(),
    this.performedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.wasSkipped = const Value.absent(),
    this.previousDueAt = const Value.absent(),
    this.previousLastCompletedAt = const Value.absent(),
    this.previousSnoozedUntil = const Value.absent(),
  });
  CareLogsCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    this.scheduleId = const Value.absent(),
    required String careType,
    this.label = const Value.absent(),
    required DateTime performedAt,
    this.notes = const Value.absent(),
    this.wasSkipped = const Value.absent(),
    this.previousDueAt = const Value.absent(),
    this.previousLastCompletedAt = const Value.absent(),
    this.previousSnoozedUntil = const Value.absent(),
  }) : petId = Value(petId),
       careType = Value(careType),
       performedAt = Value(performedAt);
  static Insertable<CareLog> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<int>? scheduleId,
    Expression<String>? careType,
    Expression<String>? label,
    Expression<DateTime>? performedAt,
    Expression<String>? notes,
    Expression<bool>? wasSkipped,
    Expression<DateTime>? previousDueAt,
    Expression<DateTime>? previousLastCompletedAt,
    Expression<DateTime>? previousSnoozedUntil,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (careType != null) 'care_type': careType,
      if (label != null) 'label': label,
      if (performedAt != null) 'performed_at': performedAt,
      if (notes != null) 'notes': notes,
      if (wasSkipped != null) 'was_skipped': wasSkipped,
      if (previousDueAt != null) 'previous_due_at': previousDueAt,
      if (previousLastCompletedAt != null)
        'previous_last_completed_at': previousLastCompletedAt,
      if (previousSnoozedUntil != null)
        'previous_snoozed_until': previousSnoozedUntil,
    });
  }

  CareLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<int?>? scheduleId,
    Value<String>? careType,
    Value<String?>? label,
    Value<DateTime>? performedAt,
    Value<String?>? notes,
    Value<bool>? wasSkipped,
    Value<DateTime?>? previousDueAt,
    Value<DateTime?>? previousLastCompletedAt,
    Value<DateTime?>? previousSnoozedUntil,
  }) {
    return CareLogsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      scheduleId: scheduleId ?? this.scheduleId,
      careType: careType ?? this.careType,
      label: label ?? this.label,
      performedAt: performedAt ?? this.performedAt,
      notes: notes ?? this.notes,
      wasSkipped: wasSkipped ?? this.wasSkipped,
      previousDueAt: previousDueAt ?? this.previousDueAt,
      previousLastCompletedAt:
          previousLastCompletedAt ?? this.previousLastCompletedAt,
      previousSnoozedUntil: previousSnoozedUntil ?? this.previousSnoozedUntil,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<int>(scheduleId.value);
    }
    if (careType.present) {
      map['care_type'] = Variable<String>(careType.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (performedAt.present) {
      map['performed_at'] = Variable<DateTime>(performedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (wasSkipped.present) {
      map['was_skipped'] = Variable<bool>(wasSkipped.value);
    }
    if (previousDueAt.present) {
      map['previous_due_at'] = Variable<DateTime>(previousDueAt.value);
    }
    if (previousLastCompletedAt.present) {
      map['previous_last_completed_at'] = Variable<DateTime>(
        previousLastCompletedAt.value,
      );
    }
    if (previousSnoozedUntil.present) {
      map['previous_snoozed_until'] = Variable<DateTime>(
        previousSnoozedUntil.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CareLogsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('careType: $careType, ')
          ..write('label: $label, ')
          ..write('performedAt: $performedAt, ')
          ..write('notes: $notes, ')
          ..write('wasSkipped: $wasSkipped, ')
          ..write('previousDueAt: $previousDueAt, ')
          ..write('previousLastCompletedAt: $previousLastCompletedAt, ')
          ..write('previousSnoozedUntil: $previousSnoozedUntil')
          ..write(')'))
        .toString();
  }
}

class $WeightEntriesTable extends WeightEntries
    with TableInfo<$WeightEntriesTable, WeightEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyConditionScoreMeta =
      const VerificationMeta('bodyConditionScore');
  @override
  late final GeneratedColumn<int> bodyConditionScore = GeneratedColumn<int>(
    'body_condition_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    recordedAt,
    weightKg,
    bodyConditionScore,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeightEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('body_condition_score')) {
      context.handle(
        _bodyConditionScoreMeta,
        bodyConditionScore.isAcceptableOrUnknown(
          data['body_condition_score']!,
          _bodyConditionScoreMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      bodyConditionScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}body_condition_score'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $WeightEntriesTable createAlias(String alias) {
    return $WeightEntriesTable(attachedDatabase, alias);
  }
}

class WeightEntry extends DataClass implements Insertable<WeightEntry> {
  final int id;
  final int petId;
  final DateTime recordedAt;
  final double weightKg;
  final int? bodyConditionScore;
  final String? notes;
  const WeightEntry({
    required this.id,
    required this.petId,
    required this.recordedAt,
    required this.weightKg,
    this.bodyConditionScore,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['weight_kg'] = Variable<double>(weightKg);
    if (!nullToAbsent || bodyConditionScore != null) {
      map['body_condition_score'] = Variable<int>(bodyConditionScore);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WeightEntriesCompanion toCompanion(bool nullToAbsent) {
    return WeightEntriesCompanion(
      id: Value(id),
      petId: Value(petId),
      recordedAt: Value(recordedAt),
      weightKg: Value(weightKg),
      bodyConditionScore: bodyConditionScore == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyConditionScore),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory WeightEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightEntry(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      bodyConditionScore: serializer.fromJson<int?>(json['bodyConditionScore']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'weightKg': serializer.toJson<double>(weightKg),
      'bodyConditionScore': serializer.toJson<int?>(bodyConditionScore),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WeightEntry copyWith({
    int? id,
    int? petId,
    DateTime? recordedAt,
    double? weightKg,
    Value<int?> bodyConditionScore = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => WeightEntry(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    recordedAt: recordedAt ?? this.recordedAt,
    weightKg: weightKg ?? this.weightKg,
    bodyConditionScore: bodyConditionScore.present
        ? bodyConditionScore.value
        : this.bodyConditionScore,
    notes: notes.present ? notes.value : this.notes,
  );
  WeightEntry copyWithCompanion(WeightEntriesCompanion data) {
    return WeightEntry(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      bodyConditionScore: data.bodyConditionScore.present
          ? data.bodyConditionScore.value
          : this.bodyConditionScore,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightEntry(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('weightKg: $weightKg, ')
          ..write('bodyConditionScore: $bodyConditionScore, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, petId, recordedAt, weightKg, bodyConditionScore, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightEntry &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.recordedAt == this.recordedAt &&
          other.weightKg == this.weightKg &&
          other.bodyConditionScore == this.bodyConditionScore &&
          other.notes == this.notes);
}

class WeightEntriesCompanion extends UpdateCompanion<WeightEntry> {
  final Value<int> id;
  final Value<int> petId;
  final Value<DateTime> recordedAt;
  final Value<double> weightKg;
  final Value<int?> bodyConditionScore;
  final Value<String?> notes;
  const WeightEntriesCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.bodyConditionScore = const Value.absent(),
    this.notes = const Value.absent(),
  });
  WeightEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required DateTime recordedAt,
    required double weightKg,
    this.bodyConditionScore = const Value.absent(),
    this.notes = const Value.absent(),
  }) : petId = Value(petId),
       recordedAt = Value(recordedAt),
       weightKg = Value(weightKg);
  static Insertable<WeightEntry> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<DateTime>? recordedAt,
    Expression<double>? weightKg,
    Expression<int>? bodyConditionScore,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (weightKg != null) 'weight_kg': weightKg,
      if (bodyConditionScore != null)
        'body_condition_score': bodyConditionScore,
      if (notes != null) 'notes': notes,
    });
  }

  WeightEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<DateTime>? recordedAt,
    Value<double>? weightKg,
    Value<int?>? bodyConditionScore,
    Value<String?>? notes,
  }) {
    return WeightEntriesCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      recordedAt: recordedAt ?? this.recordedAt,
      weightKg: weightKg ?? this.weightKg,
      bodyConditionScore: bodyConditionScore ?? this.bodyConditionScore,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (bodyConditionScore.present) {
      map['body_condition_score'] = Variable<int>(bodyConditionScore.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightEntriesCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('weightKg: $weightKg, ')
          ..write('bodyConditionScore: $bodyConditionScore, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $VetRecordsTable extends VetRecords
    with TableInfo<$VetRecordsTable, VetRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VetRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextDueDateMeta = const VerificationMeta(
    'nextDueDate',
  );
  @override
  late final GeneratedColumn<DateTime> nextDueDate = GeneratedColumn<DateTime>(
    'next_due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clinicMeta = const VerificationMeta('clinic');
  @override
  late final GeneratedColumn<String> clinic = GeneratedColumn<String>(
    'clinic',
    aliasedName,
    true,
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
  static const VerificationMeta _isVaccineMeta = const VerificationMeta(
    'isVaccine',
  );
  @override
  late final GeneratedColumn<bool> isVaccine = GeneratedColumn<bool>(
    'is_vaccine',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_vaccine" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<double> cost = GeneratedColumn<double>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _batchNumberMeta = const VerificationMeta(
    'batchNumber',
  );
  @override
  late final GeneratedColumn<String> batchNumber = GeneratedColumn<String>(
    'batch_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _manufacturerMeta = const VerificationMeta(
    'manufacturer',
  );
  @override
  late final GeneratedColumn<String> manufacturer = GeneratedColumn<String>(
    'manufacturer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    title,
    date,
    nextDueDate,
    clinic,
    notes,
    isVaccine,
    cost,
    batchNumber,
    manufacturer,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vet_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<VetRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('next_due_date')) {
      context.handle(
        _nextDueDateMeta,
        nextDueDate.isAcceptableOrUnknown(
          data['next_due_date']!,
          _nextDueDateMeta,
        ),
      );
    }
    if (data.containsKey('clinic')) {
      context.handle(
        _clinicMeta,
        clinic.isAcceptableOrUnknown(data['clinic']!, _clinicMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_vaccine')) {
      context.handle(
        _isVaccineMeta,
        isVaccine.isAcceptableOrUnknown(data['is_vaccine']!, _isVaccineMeta),
      );
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('batch_number')) {
      context.handle(
        _batchNumberMeta,
        batchNumber.isAcceptableOrUnknown(
          data['batch_number']!,
          _batchNumberMeta,
        ),
      );
    }
    if (data.containsKey('manufacturer')) {
      context.handle(
        _manufacturerMeta,
        manufacturer.isAcceptableOrUnknown(
          data['manufacturer']!,
          _manufacturerMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VetRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VetRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      nextDueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_due_date'],
      ),
      clinic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clinic'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      isVaccine: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_vaccine'],
      )!,
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost'],
      ),
      batchNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_number'],
      ),
      manufacturer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manufacturer'],
      ),
    );
  }

  @override
  $VetRecordsTable createAlias(String alias) {
    return $VetRecordsTable(attachedDatabase, alias);
  }
}

class VetRecord extends DataClass implements Insertable<VetRecord> {
  final int id;
  final int petId;
  final String title;
  final DateTime date;
  final DateTime? nextDueDate;
  final String? clinic;
  final String? notes;
  final bool isVaccine;
  final double? cost;
  final String? batchNumber;
  final String? manufacturer;
  const VetRecord({
    required this.id,
    required this.petId,
    required this.title,
    required this.date,
    this.nextDueDate,
    this.clinic,
    this.notes,
    required this.isVaccine,
    this.cost,
    this.batchNumber,
    this.manufacturer,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['title'] = Variable<String>(title);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || nextDueDate != null) {
      map['next_due_date'] = Variable<DateTime>(nextDueDate);
    }
    if (!nullToAbsent || clinic != null) {
      map['clinic'] = Variable<String>(clinic);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_vaccine'] = Variable<bool>(isVaccine);
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<double>(cost);
    }
    if (!nullToAbsent || batchNumber != null) {
      map['batch_number'] = Variable<String>(batchNumber);
    }
    if (!nullToAbsent || manufacturer != null) {
      map['manufacturer'] = Variable<String>(manufacturer);
    }
    return map;
  }

  VetRecordsCompanion toCompanion(bool nullToAbsent) {
    return VetRecordsCompanion(
      id: Value(id),
      petId: Value(petId),
      title: Value(title),
      date: Value(date),
      nextDueDate: nextDueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDueDate),
      clinic: clinic == null && nullToAbsent
          ? const Value.absent()
          : Value(clinic),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      isVaccine: Value(isVaccine),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      batchNumber: batchNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(batchNumber),
      manufacturer: manufacturer == null && nullToAbsent
          ? const Value.absent()
          : Value(manufacturer),
    );
  }

  factory VetRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VetRecord(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      title: serializer.fromJson<String>(json['title']),
      date: serializer.fromJson<DateTime>(json['date']),
      nextDueDate: serializer.fromJson<DateTime?>(json['nextDueDate']),
      clinic: serializer.fromJson<String?>(json['clinic']),
      notes: serializer.fromJson<String?>(json['notes']),
      isVaccine: serializer.fromJson<bool>(json['isVaccine']),
      cost: serializer.fromJson<double?>(json['cost']),
      batchNumber: serializer.fromJson<String?>(json['batchNumber']),
      manufacturer: serializer.fromJson<String?>(json['manufacturer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'title': serializer.toJson<String>(title),
      'date': serializer.toJson<DateTime>(date),
      'nextDueDate': serializer.toJson<DateTime?>(nextDueDate),
      'clinic': serializer.toJson<String?>(clinic),
      'notes': serializer.toJson<String?>(notes),
      'isVaccine': serializer.toJson<bool>(isVaccine),
      'cost': serializer.toJson<double?>(cost),
      'batchNumber': serializer.toJson<String?>(batchNumber),
      'manufacturer': serializer.toJson<String?>(manufacturer),
    };
  }

  VetRecord copyWith({
    int? id,
    int? petId,
    String? title,
    DateTime? date,
    Value<DateTime?> nextDueDate = const Value.absent(),
    Value<String?> clinic = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? isVaccine,
    Value<double?> cost = const Value.absent(),
    Value<String?> batchNumber = const Value.absent(),
    Value<String?> manufacturer = const Value.absent(),
  }) => VetRecord(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    title: title ?? this.title,
    date: date ?? this.date,
    nextDueDate: nextDueDate.present ? nextDueDate.value : this.nextDueDate,
    clinic: clinic.present ? clinic.value : this.clinic,
    notes: notes.present ? notes.value : this.notes,
    isVaccine: isVaccine ?? this.isVaccine,
    cost: cost.present ? cost.value : this.cost,
    batchNumber: batchNumber.present ? batchNumber.value : this.batchNumber,
    manufacturer: manufacturer.present ? manufacturer.value : this.manufacturer,
  );
  VetRecord copyWithCompanion(VetRecordsCompanion data) {
    return VetRecord(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      title: data.title.present ? data.title.value : this.title,
      date: data.date.present ? data.date.value : this.date,
      nextDueDate: data.nextDueDate.present
          ? data.nextDueDate.value
          : this.nextDueDate,
      clinic: data.clinic.present ? data.clinic.value : this.clinic,
      notes: data.notes.present ? data.notes.value : this.notes,
      isVaccine: data.isVaccine.present ? data.isVaccine.value : this.isVaccine,
      cost: data.cost.present ? data.cost.value : this.cost,
      batchNumber: data.batchNumber.present
          ? data.batchNumber.value
          : this.batchNumber,
      manufacturer: data.manufacturer.present
          ? data.manufacturer.value
          : this.manufacturer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VetRecord(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('nextDueDate: $nextDueDate, ')
          ..write('clinic: $clinic, ')
          ..write('notes: $notes, ')
          ..write('isVaccine: $isVaccine, ')
          ..write('cost: $cost, ')
          ..write('batchNumber: $batchNumber, ')
          ..write('manufacturer: $manufacturer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    title,
    date,
    nextDueDate,
    clinic,
    notes,
    isVaccine,
    cost,
    batchNumber,
    manufacturer,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VetRecord &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.title == this.title &&
          other.date == this.date &&
          other.nextDueDate == this.nextDueDate &&
          other.clinic == this.clinic &&
          other.notes == this.notes &&
          other.isVaccine == this.isVaccine &&
          other.cost == this.cost &&
          other.batchNumber == this.batchNumber &&
          other.manufacturer == this.manufacturer);
}

class VetRecordsCompanion extends UpdateCompanion<VetRecord> {
  final Value<int> id;
  final Value<int> petId;
  final Value<String> title;
  final Value<DateTime> date;
  final Value<DateTime?> nextDueDate;
  final Value<String?> clinic;
  final Value<String?> notes;
  final Value<bool> isVaccine;
  final Value<double?> cost;
  final Value<String?> batchNumber;
  final Value<String?> manufacturer;
  const VetRecordsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.title = const Value.absent(),
    this.date = const Value.absent(),
    this.nextDueDate = const Value.absent(),
    this.clinic = const Value.absent(),
    this.notes = const Value.absent(),
    this.isVaccine = const Value.absent(),
    this.cost = const Value.absent(),
    this.batchNumber = const Value.absent(),
    this.manufacturer = const Value.absent(),
  });
  VetRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required String title,
    required DateTime date,
    this.nextDueDate = const Value.absent(),
    this.clinic = const Value.absent(),
    this.notes = const Value.absent(),
    this.isVaccine = const Value.absent(),
    this.cost = const Value.absent(),
    this.batchNumber = const Value.absent(),
    this.manufacturer = const Value.absent(),
  }) : petId = Value(petId),
       title = Value(title),
       date = Value(date);
  static Insertable<VetRecord> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<String>? title,
    Expression<DateTime>? date,
    Expression<DateTime>? nextDueDate,
    Expression<String>? clinic,
    Expression<String>? notes,
    Expression<bool>? isVaccine,
    Expression<double>? cost,
    Expression<String>? batchNumber,
    Expression<String>? manufacturer,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (title != null) 'title': title,
      if (date != null) 'date': date,
      if (nextDueDate != null) 'next_due_date': nextDueDate,
      if (clinic != null) 'clinic': clinic,
      if (notes != null) 'notes': notes,
      if (isVaccine != null) 'is_vaccine': isVaccine,
      if (cost != null) 'cost': cost,
      if (batchNumber != null) 'batch_number': batchNumber,
      if (manufacturer != null) 'manufacturer': manufacturer,
    });
  }

  VetRecordsCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<String>? title,
    Value<DateTime>? date,
    Value<DateTime?>? nextDueDate,
    Value<String?>? clinic,
    Value<String?>? notes,
    Value<bool>? isVaccine,
    Value<double?>? cost,
    Value<String?>? batchNumber,
    Value<String?>? manufacturer,
  }) {
    return VetRecordsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      date: date ?? this.date,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      clinic: clinic ?? this.clinic,
      notes: notes ?? this.notes,
      isVaccine: isVaccine ?? this.isVaccine,
      cost: cost ?? this.cost,
      batchNumber: batchNumber ?? this.batchNumber,
      manufacturer: manufacturer ?? this.manufacturer,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (nextDueDate.present) {
      map['next_due_date'] = Variable<DateTime>(nextDueDate.value);
    }
    if (clinic.present) {
      map['clinic'] = Variable<String>(clinic.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isVaccine.present) {
      map['is_vaccine'] = Variable<bool>(isVaccine.value);
    }
    if (cost.present) {
      map['cost'] = Variable<double>(cost.value);
    }
    if (batchNumber.present) {
      map['batch_number'] = Variable<String>(batchNumber.value);
    }
    if (manufacturer.present) {
      map['manufacturer'] = Variable<String>(manufacturer.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VetRecordsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('nextDueDate: $nextDueDate, ')
          ..write('clinic: $clinic, ')
          ..write('notes: $notes, ')
          ..write('isVaccine: $isVaccine, ')
          ..write('cost: $cost, ')
          ..write('batchNumber: $batchNumber, ')
          ..write('manufacturer: $manufacturer')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _weightUnitMeta = const VerificationMeta(
    'weightUnit',
  );
  @override
  late final GeneratedColumn<String> weightUnit = GeneratedColumn<String>(
    'weight_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kg'),
  );
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
    'notifications_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _digestEnabledMeta = const VerificationMeta(
    'digestEnabled',
  );
  @override
  late final GeneratedColumn<bool> digestEnabled = GeneratedColumn<bool>(
    'digest_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("digest_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _digestHourMeta = const VerificationMeta(
    'digestHour',
  );
  @override
  late final GeneratedColumn<int> digestHour = GeneratedColumn<int>(
    'digest_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(8),
  );
  static const VerificationMeta _digestMinuteMeta = const VerificationMeta(
    'digestMinute',
  );
  @override
  late final GeneratedColumn<int> digestMinute = GeneratedColumn<int>(
    'digest_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _quietHoursEnabledMeta = const VerificationMeta(
    'quietHoursEnabled',
  );
  @override
  late final GeneratedColumn<bool> quietHoursEnabled = GeneratedColumn<bool>(
    'quiet_hours_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("quiet_hours_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _quietStartHourMeta = const VerificationMeta(
    'quietStartHour',
  );
  @override
  late final GeneratedColumn<int> quietStartHour = GeneratedColumn<int>(
    'quiet_start_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(22),
  );
  static const VerificationMeta _quietEndHourMeta = const VerificationMeta(
    'quietEndHour',
  );
  @override
  late final GeneratedColumn<int> quietEndHour = GeneratedColumn<int>(
    'quiet_end_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  static const VerificationMeta _overdueAlertsEnabledMeta =
      const VerificationMeta('overdueAlertsEnabled');
  @override
  late final GeneratedColumn<bool> overdueAlertsEnabled = GeneratedColumn<bool>(
    'overdue_alerts_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("overdue_alerts_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _vaccineAlertsEnabledMeta =
      const VerificationMeta('vaccineAlertsEnabled');
  @override
  late final GeneratedColumn<bool> vaccineAlertsEnabled = GeneratedColumn<bool>(
    'vaccine_alerts_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("vaccine_alerts_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _documentAlertsEnabledMeta =
      const VerificationMeta('documentAlertsEnabled');
  @override
  late final GeneratedColumn<bool> documentAlertsEnabled =
      GeneratedColumn<bool>(
        'document_alerts_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("document_alerts_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  static const VerificationMeta _monthlyBudgetMeta = const VerificationMeta(
    'monthlyBudget',
  );
  @override
  late final GeneratedColumn<double> monthlyBudget = GeneratedColumn<double>(
    'monthly_budget',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reduceMotionMeta = const VerificationMeta(
    'reduceMotion',
  );
  @override
  late final GeneratedColumn<bool> reduceMotion = GeneratedColumn<bool>(
    'reduce_motion',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reduce_motion" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _largeTextMeta = const VerificationMeta(
    'largeText',
  );
  @override
  late final GeneratedColumn<bool> largeText = GeneratedColumn<bool>(
    'large_text',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("large_text" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    themeMode,
    weightUnit,
    notificationsEnabled,
    onboardingCompleted,
    digestEnabled,
    digestHour,
    digestMinute,
    quietHoursEnabled,
    quietStartHour,
    quietEndHour,
    overdueAlertsEnabled,
    vaccineAlertsEnabled,
    documentAlertsEnabled,
    currencyCode,
    monthlyBudget,
    reduceMotion,
    largeText,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('weight_unit')) {
      context.handle(
        _weightUnitMeta,
        weightUnit.isAcceptableOrUnknown(data['weight_unit']!, _weightUnitMeta),
      );
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
        _notificationsEnabledMeta,
        notificationsEnabled.isAcceptableOrUnknown(
          data['notifications_enabled']!,
          _notificationsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    if (data.containsKey('digest_enabled')) {
      context.handle(
        _digestEnabledMeta,
        digestEnabled.isAcceptableOrUnknown(
          data['digest_enabled']!,
          _digestEnabledMeta,
        ),
      );
    }
    if (data.containsKey('digest_hour')) {
      context.handle(
        _digestHourMeta,
        digestHour.isAcceptableOrUnknown(data['digest_hour']!, _digestHourMeta),
      );
    }
    if (data.containsKey('digest_minute')) {
      context.handle(
        _digestMinuteMeta,
        digestMinute.isAcceptableOrUnknown(
          data['digest_minute']!,
          _digestMinuteMeta,
        ),
      );
    }
    if (data.containsKey('quiet_hours_enabled')) {
      context.handle(
        _quietHoursEnabledMeta,
        quietHoursEnabled.isAcceptableOrUnknown(
          data['quiet_hours_enabled']!,
          _quietHoursEnabledMeta,
        ),
      );
    }
    if (data.containsKey('quiet_start_hour')) {
      context.handle(
        _quietStartHourMeta,
        quietStartHour.isAcceptableOrUnknown(
          data['quiet_start_hour']!,
          _quietStartHourMeta,
        ),
      );
    }
    if (data.containsKey('quiet_end_hour')) {
      context.handle(
        _quietEndHourMeta,
        quietEndHour.isAcceptableOrUnknown(
          data['quiet_end_hour']!,
          _quietEndHourMeta,
        ),
      );
    }
    if (data.containsKey('overdue_alerts_enabled')) {
      context.handle(
        _overdueAlertsEnabledMeta,
        overdueAlertsEnabled.isAcceptableOrUnknown(
          data['overdue_alerts_enabled']!,
          _overdueAlertsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('vaccine_alerts_enabled')) {
      context.handle(
        _vaccineAlertsEnabledMeta,
        vaccineAlertsEnabled.isAcceptableOrUnknown(
          data['vaccine_alerts_enabled']!,
          _vaccineAlertsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('document_alerts_enabled')) {
      context.handle(
        _documentAlertsEnabledMeta,
        documentAlertsEnabled.isAcceptableOrUnknown(
          data['document_alerts_enabled']!,
          _documentAlertsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    }
    if (data.containsKey('monthly_budget')) {
      context.handle(
        _monthlyBudgetMeta,
        monthlyBudget.isAcceptableOrUnknown(
          data['monthly_budget']!,
          _monthlyBudgetMeta,
        ),
      );
    }
    if (data.containsKey('reduce_motion')) {
      context.handle(
        _reduceMotionMeta,
        reduceMotion.isAcceptableOrUnknown(
          data['reduce_motion']!,
          _reduceMotionMeta,
        ),
      );
    }
    if (data.containsKey('large_text')) {
      context.handle(
        _largeTextMeta,
        largeText.isAcceptableOrUnknown(data['large_text']!, _largeTextMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      weightUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weight_unit'],
      )!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_enabled'],
      )!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
      digestEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}digest_enabled'],
      )!,
      digestHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}digest_hour'],
      )!,
      digestMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}digest_minute'],
      )!,
      quietHoursEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}quiet_hours_enabled'],
      )!,
      quietStartHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quiet_start_hour'],
      )!,
      quietEndHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quiet_end_hour'],
      )!,
      overdueAlertsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}overdue_alerts_enabled'],
      )!,
      vaccineAlertsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}vaccine_alerts_enabled'],
      )!,
      documentAlertsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}document_alerts_enabled'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      monthlyBudget: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monthly_budget'],
      ),
      reduceMotion: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reduce_motion'],
      )!,
      largeText: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}large_text'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;
  final String themeMode;
  final String weightUnit;
  final bool notificationsEnabled;
  final bool onboardingCompleted;
  final bool digestEnabled;
  final int digestHour;
  final int digestMinute;
  final bool quietHoursEnabled;
  final int quietStartHour;
  final int quietEndHour;
  final bool overdueAlertsEnabled;
  final bool vaccineAlertsEnabled;
  final bool documentAlertsEnabled;
  final String currencyCode;
  final double? monthlyBudget;
  final bool reduceMotion;
  final bool largeText;
  const AppSetting({
    required this.id,
    required this.themeMode,
    required this.weightUnit,
    required this.notificationsEnabled,
    required this.onboardingCompleted,
    required this.digestEnabled,
    required this.digestHour,
    required this.digestMinute,
    required this.quietHoursEnabled,
    required this.quietStartHour,
    required this.quietEndHour,
    required this.overdueAlertsEnabled,
    required this.vaccineAlertsEnabled,
    required this.documentAlertsEnabled,
    required this.currencyCode,
    this.monthlyBudget,
    required this.reduceMotion,
    required this.largeText,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['theme_mode'] = Variable<String>(themeMode);
    map['weight_unit'] = Variable<String>(weightUnit);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    map['digest_enabled'] = Variable<bool>(digestEnabled);
    map['digest_hour'] = Variable<int>(digestHour);
    map['digest_minute'] = Variable<int>(digestMinute);
    map['quiet_hours_enabled'] = Variable<bool>(quietHoursEnabled);
    map['quiet_start_hour'] = Variable<int>(quietStartHour);
    map['quiet_end_hour'] = Variable<int>(quietEndHour);
    map['overdue_alerts_enabled'] = Variable<bool>(overdueAlertsEnabled);
    map['vaccine_alerts_enabled'] = Variable<bool>(vaccineAlertsEnabled);
    map['document_alerts_enabled'] = Variable<bool>(documentAlertsEnabled);
    map['currency_code'] = Variable<String>(currencyCode);
    if (!nullToAbsent || monthlyBudget != null) {
      map['monthly_budget'] = Variable<double>(monthlyBudget);
    }
    map['reduce_motion'] = Variable<bool>(reduceMotion);
    map['large_text'] = Variable<bool>(largeText);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      themeMode: Value(themeMode),
      weightUnit: Value(weightUnit),
      notificationsEnabled: Value(notificationsEnabled),
      onboardingCompleted: Value(onboardingCompleted),
      digestEnabled: Value(digestEnabled),
      digestHour: Value(digestHour),
      digestMinute: Value(digestMinute),
      quietHoursEnabled: Value(quietHoursEnabled),
      quietStartHour: Value(quietStartHour),
      quietEndHour: Value(quietEndHour),
      overdueAlertsEnabled: Value(overdueAlertsEnabled),
      vaccineAlertsEnabled: Value(vaccineAlertsEnabled),
      documentAlertsEnabled: Value(documentAlertsEnabled),
      currencyCode: Value(currencyCode),
      monthlyBudget: monthlyBudget == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyBudget),
      reduceMotion: Value(reduceMotion),
      largeText: Value(largeText),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      weightUnit: serializer.fromJson<String>(json['weightUnit']),
      notificationsEnabled: serializer.fromJson<bool>(
        json['notificationsEnabled'],
      ),
      onboardingCompleted: serializer.fromJson<bool>(
        json['onboardingCompleted'],
      ),
      digestEnabled: serializer.fromJson<bool>(json['digestEnabled']),
      digestHour: serializer.fromJson<int>(json['digestHour']),
      digestMinute: serializer.fromJson<int>(json['digestMinute']),
      quietHoursEnabled: serializer.fromJson<bool>(json['quietHoursEnabled']),
      quietStartHour: serializer.fromJson<int>(json['quietStartHour']),
      quietEndHour: serializer.fromJson<int>(json['quietEndHour']),
      overdueAlertsEnabled: serializer.fromJson<bool>(
        json['overdueAlertsEnabled'],
      ),
      vaccineAlertsEnabled: serializer.fromJson<bool>(
        json['vaccineAlertsEnabled'],
      ),
      documentAlertsEnabled: serializer.fromJson<bool>(
        json['documentAlertsEnabled'],
      ),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      monthlyBudget: serializer.fromJson<double?>(json['monthlyBudget']),
      reduceMotion: serializer.fromJson<bool>(json['reduceMotion']),
      largeText: serializer.fromJson<bool>(json['largeText']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'themeMode': serializer.toJson<String>(themeMode),
      'weightUnit': serializer.toJson<String>(weightUnit),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'digestEnabled': serializer.toJson<bool>(digestEnabled),
      'digestHour': serializer.toJson<int>(digestHour),
      'digestMinute': serializer.toJson<int>(digestMinute),
      'quietHoursEnabled': serializer.toJson<bool>(quietHoursEnabled),
      'quietStartHour': serializer.toJson<int>(quietStartHour),
      'quietEndHour': serializer.toJson<int>(quietEndHour),
      'overdueAlertsEnabled': serializer.toJson<bool>(overdueAlertsEnabled),
      'vaccineAlertsEnabled': serializer.toJson<bool>(vaccineAlertsEnabled),
      'documentAlertsEnabled': serializer.toJson<bool>(documentAlertsEnabled),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'monthlyBudget': serializer.toJson<double?>(monthlyBudget),
      'reduceMotion': serializer.toJson<bool>(reduceMotion),
      'largeText': serializer.toJson<bool>(largeText),
    };
  }

  AppSetting copyWith({
    int? id,
    String? themeMode,
    String? weightUnit,
    bool? notificationsEnabled,
    bool? onboardingCompleted,
    bool? digestEnabled,
    int? digestHour,
    int? digestMinute,
    bool? quietHoursEnabled,
    int? quietStartHour,
    int? quietEndHour,
    bool? overdueAlertsEnabled,
    bool? vaccineAlertsEnabled,
    bool? documentAlertsEnabled,
    String? currencyCode,
    Value<double?> monthlyBudget = const Value.absent(),
    bool? reduceMotion,
    bool? largeText,
  }) => AppSetting(
    id: id ?? this.id,
    themeMode: themeMode ?? this.themeMode,
    weightUnit: weightUnit ?? this.weightUnit,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    digestEnabled: digestEnabled ?? this.digestEnabled,
    digestHour: digestHour ?? this.digestHour,
    digestMinute: digestMinute ?? this.digestMinute,
    quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
    quietStartHour: quietStartHour ?? this.quietStartHour,
    quietEndHour: quietEndHour ?? this.quietEndHour,
    overdueAlertsEnabled: overdueAlertsEnabled ?? this.overdueAlertsEnabled,
    vaccineAlertsEnabled: vaccineAlertsEnabled ?? this.vaccineAlertsEnabled,
    documentAlertsEnabled: documentAlertsEnabled ?? this.documentAlertsEnabled,
    currencyCode: currencyCode ?? this.currencyCode,
    monthlyBudget: monthlyBudget.present
        ? monthlyBudget.value
        : this.monthlyBudget,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    largeText: largeText ?? this.largeText,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      weightUnit: data.weightUnit.present
          ? data.weightUnit.value
          : this.weightUnit,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      digestEnabled: data.digestEnabled.present
          ? data.digestEnabled.value
          : this.digestEnabled,
      digestHour: data.digestHour.present
          ? data.digestHour.value
          : this.digestHour,
      digestMinute: data.digestMinute.present
          ? data.digestMinute.value
          : this.digestMinute,
      quietHoursEnabled: data.quietHoursEnabled.present
          ? data.quietHoursEnabled.value
          : this.quietHoursEnabled,
      quietStartHour: data.quietStartHour.present
          ? data.quietStartHour.value
          : this.quietStartHour,
      quietEndHour: data.quietEndHour.present
          ? data.quietEndHour.value
          : this.quietEndHour,
      overdueAlertsEnabled: data.overdueAlertsEnabled.present
          ? data.overdueAlertsEnabled.value
          : this.overdueAlertsEnabled,
      vaccineAlertsEnabled: data.vaccineAlertsEnabled.present
          ? data.vaccineAlertsEnabled.value
          : this.vaccineAlertsEnabled,
      documentAlertsEnabled: data.documentAlertsEnabled.present
          ? data.documentAlertsEnabled.value
          : this.documentAlertsEnabled,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      monthlyBudget: data.monthlyBudget.present
          ? data.monthlyBudget.value
          : this.monthlyBudget,
      reduceMotion: data.reduceMotion.present
          ? data.reduceMotion.value
          : this.reduceMotion,
      largeText: data.largeText.present ? data.largeText.value : this.largeText,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('digestEnabled: $digestEnabled, ')
          ..write('digestHour: $digestHour, ')
          ..write('digestMinute: $digestMinute, ')
          ..write('quietHoursEnabled: $quietHoursEnabled, ')
          ..write('quietStartHour: $quietStartHour, ')
          ..write('quietEndHour: $quietEndHour, ')
          ..write('overdueAlertsEnabled: $overdueAlertsEnabled, ')
          ..write('vaccineAlertsEnabled: $vaccineAlertsEnabled, ')
          ..write('documentAlertsEnabled: $documentAlertsEnabled, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('monthlyBudget: $monthlyBudget, ')
          ..write('reduceMotion: $reduceMotion, ')
          ..write('largeText: $largeText')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    themeMode,
    weightUnit,
    notificationsEnabled,
    onboardingCompleted,
    digestEnabled,
    digestHour,
    digestMinute,
    quietHoursEnabled,
    quietStartHour,
    quietEndHour,
    overdueAlertsEnabled,
    vaccineAlertsEnabled,
    documentAlertsEnabled,
    currencyCode,
    monthlyBudget,
    reduceMotion,
    largeText,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.themeMode == this.themeMode &&
          other.weightUnit == this.weightUnit &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.digestEnabled == this.digestEnabled &&
          other.digestHour == this.digestHour &&
          other.digestMinute == this.digestMinute &&
          other.quietHoursEnabled == this.quietHoursEnabled &&
          other.quietStartHour == this.quietStartHour &&
          other.quietEndHour == this.quietEndHour &&
          other.overdueAlertsEnabled == this.overdueAlertsEnabled &&
          other.vaccineAlertsEnabled == this.vaccineAlertsEnabled &&
          other.documentAlertsEnabled == this.documentAlertsEnabled &&
          other.currencyCode == this.currencyCode &&
          other.monthlyBudget == this.monthlyBudget &&
          other.reduceMotion == this.reduceMotion &&
          other.largeText == this.largeText);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<String> themeMode;
  final Value<String> weightUnit;
  final Value<bool> notificationsEnabled;
  final Value<bool> onboardingCompleted;
  final Value<bool> digestEnabled;
  final Value<int> digestHour;
  final Value<int> digestMinute;
  final Value<bool> quietHoursEnabled;
  final Value<int> quietStartHour;
  final Value<int> quietEndHour;
  final Value<bool> overdueAlertsEnabled;
  final Value<bool> vaccineAlertsEnabled;
  final Value<bool> documentAlertsEnabled;
  final Value<String> currencyCode;
  final Value<double?> monthlyBudget;
  final Value<bool> reduceMotion;
  final Value<bool> largeText;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.digestEnabled = const Value.absent(),
    this.digestHour = const Value.absent(),
    this.digestMinute = const Value.absent(),
    this.quietHoursEnabled = const Value.absent(),
    this.quietStartHour = const Value.absent(),
    this.quietEndHour = const Value.absent(),
    this.overdueAlertsEnabled = const Value.absent(),
    this.vaccineAlertsEnabled = const Value.absent(),
    this.documentAlertsEnabled = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.monthlyBudget = const Value.absent(),
    this.reduceMotion = const Value.absent(),
    this.largeText = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.digestEnabled = const Value.absent(),
    this.digestHour = const Value.absent(),
    this.digestMinute = const Value.absent(),
    this.quietHoursEnabled = const Value.absent(),
    this.quietStartHour = const Value.absent(),
    this.quietEndHour = const Value.absent(),
    this.overdueAlertsEnabled = const Value.absent(),
    this.vaccineAlertsEnabled = const Value.absent(),
    this.documentAlertsEnabled = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.monthlyBudget = const Value.absent(),
    this.reduceMotion = const Value.absent(),
    this.largeText = const Value.absent(),
  });
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<String>? themeMode,
    Expression<String>? weightUnit,
    Expression<bool>? notificationsEnabled,
    Expression<bool>? onboardingCompleted,
    Expression<bool>? digestEnabled,
    Expression<int>? digestHour,
    Expression<int>? digestMinute,
    Expression<bool>? quietHoursEnabled,
    Expression<int>? quietStartHour,
    Expression<int>? quietEndHour,
    Expression<bool>? overdueAlertsEnabled,
    Expression<bool>? vaccineAlertsEnabled,
    Expression<bool>? documentAlertsEnabled,
    Expression<String>? currencyCode,
    Expression<double>? monthlyBudget,
    Expression<bool>? reduceMotion,
    Expression<bool>? largeText,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (themeMode != null) 'theme_mode': themeMode,
      if (weightUnit != null) 'weight_unit': weightUnit,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (digestEnabled != null) 'digest_enabled': digestEnabled,
      if (digestHour != null) 'digest_hour': digestHour,
      if (digestMinute != null) 'digest_minute': digestMinute,
      if (quietHoursEnabled != null) 'quiet_hours_enabled': quietHoursEnabled,
      if (quietStartHour != null) 'quiet_start_hour': quietStartHour,
      if (quietEndHour != null) 'quiet_end_hour': quietEndHour,
      if (overdueAlertsEnabled != null)
        'overdue_alerts_enabled': overdueAlertsEnabled,
      if (vaccineAlertsEnabled != null)
        'vaccine_alerts_enabled': vaccineAlertsEnabled,
      if (documentAlertsEnabled != null)
        'document_alerts_enabled': documentAlertsEnabled,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (monthlyBudget != null) 'monthly_budget': monthlyBudget,
      if (reduceMotion != null) 'reduce_motion': reduceMotion,
      if (largeText != null) 'large_text': largeText,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? themeMode,
    Value<String>? weightUnit,
    Value<bool>? notificationsEnabled,
    Value<bool>? onboardingCompleted,
    Value<bool>? digestEnabled,
    Value<int>? digestHour,
    Value<int>? digestMinute,
    Value<bool>? quietHoursEnabled,
    Value<int>? quietStartHour,
    Value<int>? quietEndHour,
    Value<bool>? overdueAlertsEnabled,
    Value<bool>? vaccineAlertsEnabled,
    Value<bool>? documentAlertsEnabled,
    Value<String>? currencyCode,
    Value<double?>? monthlyBudget,
    Value<bool>? reduceMotion,
    Value<bool>? largeText,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      themeMode: themeMode ?? this.themeMode,
      weightUnit: weightUnit ?? this.weightUnit,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      digestEnabled: digestEnabled ?? this.digestEnabled,
      digestHour: digestHour ?? this.digestHour,
      digestMinute: digestMinute ?? this.digestMinute,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietStartHour: quietStartHour ?? this.quietStartHour,
      quietEndHour: quietEndHour ?? this.quietEndHour,
      overdueAlertsEnabled: overdueAlertsEnabled ?? this.overdueAlertsEnabled,
      vaccineAlertsEnabled: vaccineAlertsEnabled ?? this.vaccineAlertsEnabled,
      documentAlertsEnabled:
          documentAlertsEnabled ?? this.documentAlertsEnabled,
      currencyCode: currencyCode ?? this.currencyCode,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      largeText: largeText ?? this.largeText,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (weightUnit.present) {
      map['weight_unit'] = Variable<String>(weightUnit.value);
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (digestEnabled.present) {
      map['digest_enabled'] = Variable<bool>(digestEnabled.value);
    }
    if (digestHour.present) {
      map['digest_hour'] = Variable<int>(digestHour.value);
    }
    if (digestMinute.present) {
      map['digest_minute'] = Variable<int>(digestMinute.value);
    }
    if (quietHoursEnabled.present) {
      map['quiet_hours_enabled'] = Variable<bool>(quietHoursEnabled.value);
    }
    if (quietStartHour.present) {
      map['quiet_start_hour'] = Variable<int>(quietStartHour.value);
    }
    if (quietEndHour.present) {
      map['quiet_end_hour'] = Variable<int>(quietEndHour.value);
    }
    if (overdueAlertsEnabled.present) {
      map['overdue_alerts_enabled'] = Variable<bool>(
        overdueAlertsEnabled.value,
      );
    }
    if (vaccineAlertsEnabled.present) {
      map['vaccine_alerts_enabled'] = Variable<bool>(
        vaccineAlertsEnabled.value,
      );
    }
    if (documentAlertsEnabled.present) {
      map['document_alerts_enabled'] = Variable<bool>(
        documentAlertsEnabled.value,
      );
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (monthlyBudget.present) {
      map['monthly_budget'] = Variable<double>(monthlyBudget.value);
    }
    if (reduceMotion.present) {
      map['reduce_motion'] = Variable<bool>(reduceMotion.value);
    }
    if (largeText.present) {
      map['large_text'] = Variable<bool>(largeText.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('digestEnabled: $digestEnabled, ')
          ..write('digestHour: $digestHour, ')
          ..write('digestMinute: $digestMinute, ')
          ..write('quietHoursEnabled: $quietHoursEnabled, ')
          ..write('quietStartHour: $quietStartHour, ')
          ..write('quietEndHour: $quietEndHour, ')
          ..write('overdueAlertsEnabled: $overdueAlertsEnabled, ')
          ..write('vaccineAlertsEnabled: $vaccineAlertsEnabled, ')
          ..write('documentAlertsEnabled: $documentAlertsEnabled, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('monthlyBudget: $monthlyBudget, ')
          ..write('reduceMotion: $reduceMotion, ')
          ..write('largeText: $largeText')
          ..write(')'))
        .toString();
  }
}

class $MedicationPlansTable extends MedicationPlans
    with TableInfo<$MedicationPlansTable, MedicationPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationPlansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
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
  static const VerificationMeta _doseMgPerKgMeta = const VerificationMeta(
    'doseMgPerKg',
  );
  @override
  late final GeneratedColumn<double> doseMgPerKg = GeneratedColumn<double>(
    'dose_mg_per_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _concentrationMgPerMlMeta =
      const VerificationMeta('concentrationMgPerMl');
  @override
  late final GeneratedColumn<double> concentrationMgPerMl =
      GeneratedColumn<double>(
        'concentration_mg_per_ml',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _tabletStrengthMgMeta = const VerificationMeta(
    'tabletStrengthMg',
  );
  @override
  late final GeneratedColumn<double> tabletStrengthMg = GeneratedColumn<double>(
    'tablet_strength_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _frequencyHoursMeta = const VerificationMeta(
    'frequencyHours',
  );
  @override
  late final GeneratedColumn<int> frequencyHours = GeneratedColumn<int>(
    'frequency_hours',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _instructionsMeta = const VerificationMeta(
    'instructions',
  );
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    name,
    doseMgPerKg,
    concentrationMgPerMl,
    tabletStrengthMg,
    frequencyHours,
    startDate,
    endDate,
    instructions,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medication_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicationPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('dose_mg_per_kg')) {
      context.handle(
        _doseMgPerKgMeta,
        doseMgPerKg.isAcceptableOrUnknown(
          data['dose_mg_per_kg']!,
          _doseMgPerKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_doseMgPerKgMeta);
    }
    if (data.containsKey('concentration_mg_per_ml')) {
      context.handle(
        _concentrationMgPerMlMeta,
        concentrationMgPerMl.isAcceptableOrUnknown(
          data['concentration_mg_per_ml']!,
          _concentrationMgPerMlMeta,
        ),
      );
    }
    if (data.containsKey('tablet_strength_mg')) {
      context.handle(
        _tabletStrengthMgMeta,
        tabletStrengthMg.isAcceptableOrUnknown(
          data['tablet_strength_mg']!,
          _tabletStrengthMgMeta,
        ),
      );
    }
    if (data.containsKey('frequency_hours')) {
      context.handle(
        _frequencyHoursMeta,
        frequencyHours.isAcceptableOrUnknown(
          data['frequency_hours']!,
          _frequencyHoursMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_frequencyHoursMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('instructions')) {
      context.handle(
        _instructionsMeta,
        instructions.isAcceptableOrUnknown(
          data['instructions']!,
          _instructionsMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicationPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicationPlan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      doseMgPerKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dose_mg_per_kg'],
      )!,
      concentrationMgPerMl: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}concentration_mg_per_ml'],
      ),
      tabletStrengthMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tablet_strength_mg'],
      ),
      frequencyHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}frequency_hours'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
      instructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MedicationPlansTable createAlias(String alias) {
    return $MedicationPlansTable(attachedDatabase, alias);
  }
}

class MedicationPlan extends DataClass implements Insertable<MedicationPlan> {
  final int id;
  final int petId;
  final String name;
  final double doseMgPerKg;
  final double? concentrationMgPerMl;
  final double? tabletStrengthMg;
  final int frequencyHours;
  final DateTime startDate;
  final DateTime? endDate;
  final String? instructions;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  const MedicationPlan({
    required this.id,
    required this.petId,
    required this.name,
    required this.doseMgPerKg,
    this.concentrationMgPerMl,
    this.tabletStrengthMg,
    required this.frequencyHours,
    required this.startDate,
    this.endDate,
    this.instructions,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['name'] = Variable<String>(name);
    map['dose_mg_per_kg'] = Variable<double>(doseMgPerKg);
    if (!nullToAbsent || concentrationMgPerMl != null) {
      map['concentration_mg_per_ml'] = Variable<double>(concentrationMgPerMl);
    }
    if (!nullToAbsent || tabletStrengthMg != null) {
      map['tablet_strength_mg'] = Variable<double>(tabletStrengthMg);
    }
    map['frequency_hours'] = Variable<int>(frequencyHours);
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    if (!nullToAbsent || instructions != null) {
      map['instructions'] = Variable<String>(instructions);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MedicationPlansCompanion toCompanion(bool nullToAbsent) {
    return MedicationPlansCompanion(
      id: Value(id),
      petId: Value(petId),
      name: Value(name),
      doseMgPerKg: Value(doseMgPerKg),
      concentrationMgPerMl: concentrationMgPerMl == null && nullToAbsent
          ? const Value.absent()
          : Value(concentrationMgPerMl),
      tabletStrengthMg: tabletStrengthMg == null && nullToAbsent
          ? const Value.absent()
          : Value(tabletStrengthMg),
      frequencyHours: Value(frequencyHours),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      instructions: instructions == null && nullToAbsent
          ? const Value.absent()
          : Value(instructions),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MedicationPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicationPlan(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      name: serializer.fromJson<String>(json['name']),
      doseMgPerKg: serializer.fromJson<double>(json['doseMgPerKg']),
      concentrationMgPerMl: serializer.fromJson<double?>(
        json['concentrationMgPerMl'],
      ),
      tabletStrengthMg: serializer.fromJson<double?>(json['tabletStrengthMg']),
      frequencyHours: serializer.fromJson<int>(json['frequencyHours']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      instructions: serializer.fromJson<String?>(json['instructions']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'name': serializer.toJson<String>(name),
      'doseMgPerKg': serializer.toJson<double>(doseMgPerKg),
      'concentrationMgPerMl': serializer.toJson<double?>(concentrationMgPerMl),
      'tabletStrengthMg': serializer.toJson<double?>(tabletStrengthMg),
      'frequencyHours': serializer.toJson<int>(frequencyHours),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'instructions': serializer.toJson<String?>(instructions),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MedicationPlan copyWith({
    int? id,
    int? petId,
    String? name,
    double? doseMgPerKg,
    Value<double?> concentrationMgPerMl = const Value.absent(),
    Value<double?> tabletStrengthMg = const Value.absent(),
    int? frequencyHours,
    DateTime? startDate,
    Value<DateTime?> endDate = const Value.absent(),
    Value<String?> instructions = const Value.absent(),
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MedicationPlan(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    name: name ?? this.name,
    doseMgPerKg: doseMgPerKg ?? this.doseMgPerKg,
    concentrationMgPerMl: concentrationMgPerMl.present
        ? concentrationMgPerMl.value
        : this.concentrationMgPerMl,
    tabletStrengthMg: tabletStrengthMg.present
        ? tabletStrengthMg.value
        : this.tabletStrengthMg,
    frequencyHours: frequencyHours ?? this.frequencyHours,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    instructions: instructions.present ? instructions.value : this.instructions,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MedicationPlan copyWithCompanion(MedicationPlansCompanion data) {
    return MedicationPlan(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      name: data.name.present ? data.name.value : this.name,
      doseMgPerKg: data.doseMgPerKg.present
          ? data.doseMgPerKg.value
          : this.doseMgPerKg,
      concentrationMgPerMl: data.concentrationMgPerMl.present
          ? data.concentrationMgPerMl.value
          : this.concentrationMgPerMl,
      tabletStrengthMg: data.tabletStrengthMg.present
          ? data.tabletStrengthMg.value
          : this.tabletStrengthMg,
      frequencyHours: data.frequencyHours.present
          ? data.frequencyHours.value
          : this.frequencyHours,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicationPlan(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('name: $name, ')
          ..write('doseMgPerKg: $doseMgPerKg, ')
          ..write('concentrationMgPerMl: $concentrationMgPerMl, ')
          ..write('tabletStrengthMg: $tabletStrengthMg, ')
          ..write('frequencyHours: $frequencyHours, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('instructions: $instructions, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    name,
    doseMgPerKg,
    concentrationMgPerMl,
    tabletStrengthMg,
    frequencyHours,
    startDate,
    endDate,
    instructions,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicationPlan &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.name == this.name &&
          other.doseMgPerKg == this.doseMgPerKg &&
          other.concentrationMgPerMl == this.concentrationMgPerMl &&
          other.tabletStrengthMg == this.tabletStrengthMg &&
          other.frequencyHours == this.frequencyHours &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.instructions == this.instructions &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MedicationPlansCompanion extends UpdateCompanion<MedicationPlan> {
  final Value<int> id;
  final Value<int> petId;
  final Value<String> name;
  final Value<double> doseMgPerKg;
  final Value<double?> concentrationMgPerMl;
  final Value<double?> tabletStrengthMg;
  final Value<int> frequencyHours;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  final Value<String?> instructions;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const MedicationPlansCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.name = const Value.absent(),
    this.doseMgPerKg = const Value.absent(),
    this.concentrationMgPerMl = const Value.absent(),
    this.tabletStrengthMg = const Value.absent(),
    this.frequencyHours = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.instructions = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MedicationPlansCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required String name,
    required double doseMgPerKg,
    this.concentrationMgPerMl = const Value.absent(),
    this.tabletStrengthMg = const Value.absent(),
    required int frequencyHours,
    required DateTime startDate,
    this.endDate = const Value.absent(),
    this.instructions = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : petId = Value(petId),
       name = Value(name),
       doseMgPerKg = Value(doseMgPerKg),
       frequencyHours = Value(frequencyHours),
       startDate = Value(startDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MedicationPlan> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<String>? name,
    Expression<double>? doseMgPerKg,
    Expression<double>? concentrationMgPerMl,
    Expression<double>? tabletStrengthMg,
    Expression<int>? frequencyHours,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<String>? instructions,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (name != null) 'name': name,
      if (doseMgPerKg != null) 'dose_mg_per_kg': doseMgPerKg,
      if (concentrationMgPerMl != null)
        'concentration_mg_per_ml': concentrationMgPerMl,
      if (tabletStrengthMg != null) 'tablet_strength_mg': tabletStrengthMg,
      if (frequencyHours != null) 'frequency_hours': frequencyHours,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (instructions != null) 'instructions': instructions,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MedicationPlansCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<String>? name,
    Value<double>? doseMgPerKg,
    Value<double?>? concentrationMgPerMl,
    Value<double?>? tabletStrengthMg,
    Value<int>? frequencyHours,
    Value<DateTime>? startDate,
    Value<DateTime?>? endDate,
    Value<String?>? instructions,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return MedicationPlansCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      name: name ?? this.name,
      doseMgPerKg: doseMgPerKg ?? this.doseMgPerKg,
      concentrationMgPerMl: concentrationMgPerMl ?? this.concentrationMgPerMl,
      tabletStrengthMg: tabletStrengthMg ?? this.tabletStrengthMg,
      frequencyHours: frequencyHours ?? this.frequencyHours,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      instructions: instructions ?? this.instructions,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (doseMgPerKg.present) {
      map['dose_mg_per_kg'] = Variable<double>(doseMgPerKg.value);
    }
    if (concentrationMgPerMl.present) {
      map['concentration_mg_per_ml'] = Variable<double>(
        concentrationMgPerMl.value,
      );
    }
    if (tabletStrengthMg.present) {
      map['tablet_strength_mg'] = Variable<double>(tabletStrengthMg.value);
    }
    if (frequencyHours.present) {
      map['frequency_hours'] = Variable<int>(frequencyHours.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationPlansCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('name: $name, ')
          ..write('doseMgPerKg: $doseMgPerKg, ')
          ..write('concentrationMgPerMl: $concentrationMgPerMl, ')
          ..write('tabletStrengthMg: $tabletStrengthMg, ')
          ..write('frequencyHours: $frequencyHours, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('instructions: $instructions, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MedicationDosesTable extends MedicationDoses
    with TableInfo<$MedicationDosesTable, MedicationDose> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationDosesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<int> planId = GeneratedColumn<int>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medication_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _givenAtMeta = const VerificationMeta(
    'givenAt',
  );
  @override
  late final GeneratedColumn<DateTime> givenAt = GeneratedColumn<DateTime>(
    'given_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doseMgMeta = const VerificationMeta('doseMg');
  @override
  late final GeneratedColumn<double> doseMg = GeneratedColumn<double>(
    'dose_mg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _volumeMlMeta = const VerificationMeta(
    'volumeMl',
  );
  @override
  late final GeneratedColumn<double> volumeMl = GeneratedColumn<double>(
    'volume_ml',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('given'),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    planId,
    petId,
    givenAt,
    doseMg,
    volumeMl,
    status,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medication_doses';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicationDose> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('given_at')) {
      context.handle(
        _givenAtMeta,
        givenAt.isAcceptableOrUnknown(data['given_at']!, _givenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_givenAtMeta);
    }
    if (data.containsKey('dose_mg')) {
      context.handle(
        _doseMgMeta,
        doseMg.isAcceptableOrUnknown(data['dose_mg']!, _doseMgMeta),
      );
    } else if (isInserting) {
      context.missing(_doseMgMeta);
    }
    if (data.containsKey('volume_ml')) {
      context.handle(
        _volumeMlMeta,
        volumeMl.isAcceptableOrUnknown(data['volume_ml']!, _volumeMlMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicationDose map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicationDose(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      givenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}given_at'],
      )!,
      doseMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dose_mg'],
      )!,
      volumeMl: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volume_ml'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $MedicationDosesTable createAlias(String alias) {
    return $MedicationDosesTable(attachedDatabase, alias);
  }
}

class MedicationDose extends DataClass implements Insertable<MedicationDose> {
  final int id;
  final int planId;
  final int petId;
  final DateTime givenAt;
  final double doseMg;
  final double? volumeMl;
  final String status;
  final String? notes;
  const MedicationDose({
    required this.id,
    required this.planId,
    required this.petId,
    required this.givenAt,
    required this.doseMg,
    this.volumeMl,
    required this.status,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['plan_id'] = Variable<int>(planId);
    map['pet_id'] = Variable<int>(petId);
    map['given_at'] = Variable<DateTime>(givenAt);
    map['dose_mg'] = Variable<double>(doseMg);
    if (!nullToAbsent || volumeMl != null) {
      map['volume_ml'] = Variable<double>(volumeMl);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  MedicationDosesCompanion toCompanion(bool nullToAbsent) {
    return MedicationDosesCompanion(
      id: Value(id),
      planId: Value(planId),
      petId: Value(petId),
      givenAt: Value(givenAt),
      doseMg: Value(doseMg),
      volumeMl: volumeMl == null && nullToAbsent
          ? const Value.absent()
          : Value(volumeMl),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory MedicationDose.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicationDose(
      id: serializer.fromJson<int>(json['id']),
      planId: serializer.fromJson<int>(json['planId']),
      petId: serializer.fromJson<int>(json['petId']),
      givenAt: serializer.fromJson<DateTime>(json['givenAt']),
      doseMg: serializer.fromJson<double>(json['doseMg']),
      volumeMl: serializer.fromJson<double?>(json['volumeMl']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'planId': serializer.toJson<int>(planId),
      'petId': serializer.toJson<int>(petId),
      'givenAt': serializer.toJson<DateTime>(givenAt),
      'doseMg': serializer.toJson<double>(doseMg),
      'volumeMl': serializer.toJson<double?>(volumeMl),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  MedicationDose copyWith({
    int? id,
    int? planId,
    int? petId,
    DateTime? givenAt,
    double? doseMg,
    Value<double?> volumeMl = const Value.absent(),
    String? status,
    Value<String?> notes = const Value.absent(),
  }) => MedicationDose(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    petId: petId ?? this.petId,
    givenAt: givenAt ?? this.givenAt,
    doseMg: doseMg ?? this.doseMg,
    volumeMl: volumeMl.present ? volumeMl.value : this.volumeMl,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
  );
  MedicationDose copyWithCompanion(MedicationDosesCompanion data) {
    return MedicationDose(
      id: data.id.present ? data.id.value : this.id,
      planId: data.planId.present ? data.planId.value : this.planId,
      petId: data.petId.present ? data.petId.value : this.petId,
      givenAt: data.givenAt.present ? data.givenAt.value : this.givenAt,
      doseMg: data.doseMg.present ? data.doseMg.value : this.doseMg,
      volumeMl: data.volumeMl.present ? data.volumeMl.value : this.volumeMl,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicationDose(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('petId: $petId, ')
          ..write('givenAt: $givenAt, ')
          ..write('doseMg: $doseMg, ')
          ..write('volumeMl: $volumeMl, ')
          ..write('status: $status, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, planId, petId, givenAt, doseMg, volumeMl, status, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicationDose &&
          other.id == this.id &&
          other.planId == this.planId &&
          other.petId == this.petId &&
          other.givenAt == this.givenAt &&
          other.doseMg == this.doseMg &&
          other.volumeMl == this.volumeMl &&
          other.status == this.status &&
          other.notes == this.notes);
}

class MedicationDosesCompanion extends UpdateCompanion<MedicationDose> {
  final Value<int> id;
  final Value<int> planId;
  final Value<int> petId;
  final Value<DateTime> givenAt;
  final Value<double> doseMg;
  final Value<double?> volumeMl;
  final Value<String> status;
  final Value<String?> notes;
  const MedicationDosesCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.petId = const Value.absent(),
    this.givenAt = const Value.absent(),
    this.doseMg = const Value.absent(),
    this.volumeMl = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
  });
  MedicationDosesCompanion.insert({
    this.id = const Value.absent(),
    required int planId,
    required int petId,
    required DateTime givenAt,
    required double doseMg,
    this.volumeMl = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
  }) : planId = Value(planId),
       petId = Value(petId),
       givenAt = Value(givenAt),
       doseMg = Value(doseMg);
  static Insertable<MedicationDose> custom({
    Expression<int>? id,
    Expression<int>? planId,
    Expression<int>? petId,
    Expression<DateTime>? givenAt,
    Expression<double>? doseMg,
    Expression<double>? volumeMl,
    Expression<String>? status,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (petId != null) 'pet_id': petId,
      if (givenAt != null) 'given_at': givenAt,
      if (doseMg != null) 'dose_mg': doseMg,
      if (volumeMl != null) 'volume_ml': volumeMl,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
    });
  }

  MedicationDosesCompanion copyWith({
    Value<int>? id,
    Value<int>? planId,
    Value<int>? petId,
    Value<DateTime>? givenAt,
    Value<double>? doseMg,
    Value<double?>? volumeMl,
    Value<String>? status,
    Value<String?>? notes,
  }) {
    return MedicationDosesCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      petId: petId ?? this.petId,
      givenAt: givenAt ?? this.givenAt,
      doseMg: doseMg ?? this.doseMg,
      volumeMl: volumeMl ?? this.volumeMl,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<int>(planId.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (givenAt.present) {
      map['given_at'] = Variable<DateTime>(givenAt.value);
    }
    if (doseMg.present) {
      map['dose_mg'] = Variable<double>(doseMg.value);
    }
    if (volumeMl.present) {
      map['volume_ml'] = Variable<double>(volumeMl.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationDosesCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('petId: $petId, ')
          ..write('givenAt: $givenAt, ')
          ..write('doseMg: $doseMg, ')
          ..write('volumeMl: $volumeMl, ')
          ..write('status: $status, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $FeedingPlansTable extends FeedingPlans
    with TableInfo<$FeedingPlansTable, FeedingPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedingPlansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _mealsPerDayMeta = const VerificationMeta(
    'mealsPerDay',
  );
  @override
  late final GeneratedColumn<int> mealsPerDay = GeneratedColumn<int>(
    'meals_per_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _foodNameMeta = const VerificationMeta(
    'foodName',
  );
  @override
  late final GeneratedColumn<String> foodName = GeneratedColumn<String>(
    'food_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kcalPer100gMeta = const VerificationMeta(
    'kcalPer100g',
  );
  @override
  late final GeneratedColumn<double> kcalPer100g = GeneratedColumn<double>(
    'kcal_per100g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activityLevelMeta = const VerificationMeta(
    'activityLevel',
  );
  @override
  late final GeneratedColumn<String> activityLevel = GeneratedColumn<String>(
    'activity_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('moderate'),
  );
  static const VerificationMeta _lifeStageMeta = const VerificationMeta(
    'lifeStage',
  );
  @override
  late final GeneratedColumn<String> lifeStage = GeneratedColumn<String>(
    'life_stage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('adult'),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    mealsPerDay,
    foodName,
    kcalPer100g,
    activityLevel,
    lifeStage,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feeding_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeedingPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('meals_per_day')) {
      context.handle(
        _mealsPerDayMeta,
        mealsPerDay.isAcceptableOrUnknown(
          data['meals_per_day']!,
          _mealsPerDayMeta,
        ),
      );
    }
    if (data.containsKey('food_name')) {
      context.handle(
        _foodNameMeta,
        foodName.isAcceptableOrUnknown(data['food_name']!, _foodNameMeta),
      );
    }
    if (data.containsKey('kcal_per100g')) {
      context.handle(
        _kcalPer100gMeta,
        kcalPer100g.isAcceptableOrUnknown(
          data['kcal_per100g']!,
          _kcalPer100gMeta,
        ),
      );
    }
    if (data.containsKey('activity_level')) {
      context.handle(
        _activityLevelMeta,
        activityLevel.isAcceptableOrUnknown(
          data['activity_level']!,
          _activityLevelMeta,
        ),
      );
    }
    if (data.containsKey('life_stage')) {
      context.handle(
        _lifeStageMeta,
        lifeStage.isAcceptableOrUnknown(data['life_stage']!, _lifeStageMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FeedingPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedingPlan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      mealsPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}meals_per_day'],
      )!,
      foodName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_name'],
      ),
      kcalPer100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kcal_per100g'],
      ),
      activityLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_level'],
      )!,
      lifeStage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}life_stage'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $FeedingPlansTable createAlias(String alias) {
    return $FeedingPlansTable(attachedDatabase, alias);
  }
}

class FeedingPlan extends DataClass implements Insertable<FeedingPlan> {
  final int id;
  final int petId;
  final int mealsPerDay;
  final String? foodName;
  final double? kcalPer100g;
  final String activityLevel;
  final String lifeStage;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  const FeedingPlan({
    required this.id,
    required this.petId,
    required this.mealsPerDay,
    this.foodName,
    this.kcalPer100g,
    required this.activityLevel,
    required this.lifeStage,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['meals_per_day'] = Variable<int>(mealsPerDay);
    if (!nullToAbsent || foodName != null) {
      map['food_name'] = Variable<String>(foodName);
    }
    if (!nullToAbsent || kcalPer100g != null) {
      map['kcal_per100g'] = Variable<double>(kcalPer100g);
    }
    map['activity_level'] = Variable<String>(activityLevel);
    map['life_stage'] = Variable<String>(lifeStage);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FeedingPlansCompanion toCompanion(bool nullToAbsent) {
    return FeedingPlansCompanion(
      id: Value(id),
      petId: Value(petId),
      mealsPerDay: Value(mealsPerDay),
      foodName: foodName == null && nullToAbsent
          ? const Value.absent()
          : Value(foodName),
      kcalPer100g: kcalPer100g == null && nullToAbsent
          ? const Value.absent()
          : Value(kcalPer100g),
      activityLevel: Value(activityLevel),
      lifeStage: Value(lifeStage),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory FeedingPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedingPlan(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      mealsPerDay: serializer.fromJson<int>(json['mealsPerDay']),
      foodName: serializer.fromJson<String?>(json['foodName']),
      kcalPer100g: serializer.fromJson<double?>(json['kcalPer100g']),
      activityLevel: serializer.fromJson<String>(json['activityLevel']),
      lifeStage: serializer.fromJson<String>(json['lifeStage']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'mealsPerDay': serializer.toJson<int>(mealsPerDay),
      'foodName': serializer.toJson<String?>(foodName),
      'kcalPer100g': serializer.toJson<double?>(kcalPer100g),
      'activityLevel': serializer.toJson<String>(activityLevel),
      'lifeStage': serializer.toJson<String>(lifeStage),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  FeedingPlan copyWith({
    int? id,
    int? petId,
    int? mealsPerDay,
    Value<String?> foodName = const Value.absent(),
    Value<double?> kcalPer100g = const Value.absent(),
    String? activityLevel,
    String? lifeStage,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => FeedingPlan(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    mealsPerDay: mealsPerDay ?? this.mealsPerDay,
    foodName: foodName.present ? foodName.value : this.foodName,
    kcalPer100g: kcalPer100g.present ? kcalPer100g.value : this.kcalPer100g,
    activityLevel: activityLevel ?? this.activityLevel,
    lifeStage: lifeStage ?? this.lifeStage,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  FeedingPlan copyWithCompanion(FeedingPlansCompanion data) {
    return FeedingPlan(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      mealsPerDay: data.mealsPerDay.present
          ? data.mealsPerDay.value
          : this.mealsPerDay,
      foodName: data.foodName.present ? data.foodName.value : this.foodName,
      kcalPer100g: data.kcalPer100g.present
          ? data.kcalPer100g.value
          : this.kcalPer100g,
      activityLevel: data.activityLevel.present
          ? data.activityLevel.value
          : this.activityLevel,
      lifeStage: data.lifeStage.present ? data.lifeStage.value : this.lifeStage,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedingPlan(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('mealsPerDay: $mealsPerDay, ')
          ..write('foodName: $foodName, ')
          ..write('kcalPer100g: $kcalPer100g, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('lifeStage: $lifeStage, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    mealsPerDay,
    foodName,
    kcalPer100g,
    activityLevel,
    lifeStage,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedingPlan &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.mealsPerDay == this.mealsPerDay &&
          other.foodName == this.foodName &&
          other.kcalPer100g == this.kcalPer100g &&
          other.activityLevel == this.activityLevel &&
          other.lifeStage == this.lifeStage &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class FeedingPlansCompanion extends UpdateCompanion<FeedingPlan> {
  final Value<int> id;
  final Value<int> petId;
  final Value<int> mealsPerDay;
  final Value<String?> foodName;
  final Value<double?> kcalPer100g;
  final Value<String> activityLevel;
  final Value<String> lifeStage;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const FeedingPlansCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.mealsPerDay = const Value.absent(),
    this.foodName = const Value.absent(),
    this.kcalPer100g = const Value.absent(),
    this.activityLevel = const Value.absent(),
    this.lifeStage = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  FeedingPlansCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    this.mealsPerDay = const Value.absent(),
    this.foodName = const Value.absent(),
    this.kcalPer100g = const Value.absent(),
    this.activityLevel = const Value.absent(),
    this.lifeStage = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : petId = Value(petId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<FeedingPlan> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<int>? mealsPerDay,
    Expression<String>? foodName,
    Expression<double>? kcalPer100g,
    Expression<String>? activityLevel,
    Expression<String>? lifeStage,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (mealsPerDay != null) 'meals_per_day': mealsPerDay,
      if (foodName != null) 'food_name': foodName,
      if (kcalPer100g != null) 'kcal_per100g': kcalPer100g,
      if (activityLevel != null) 'activity_level': activityLevel,
      if (lifeStage != null) 'life_stage': lifeStage,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  FeedingPlansCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<int>? mealsPerDay,
    Value<String?>? foodName,
    Value<double?>? kcalPer100g,
    Value<String>? activityLevel,
    Value<String>? lifeStage,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return FeedingPlansCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      mealsPerDay: mealsPerDay ?? this.mealsPerDay,
      foodName: foodName ?? this.foodName,
      kcalPer100g: kcalPer100g ?? this.kcalPer100g,
      activityLevel: activityLevel ?? this.activityLevel,
      lifeStage: lifeStage ?? this.lifeStage,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (mealsPerDay.present) {
      map['meals_per_day'] = Variable<int>(mealsPerDay.value);
    }
    if (foodName.present) {
      map['food_name'] = Variable<String>(foodName.value);
    }
    if (kcalPer100g.present) {
      map['kcal_per100g'] = Variable<double>(kcalPer100g.value);
    }
    if (activityLevel.present) {
      map['activity_level'] = Variable<String>(activityLevel.value);
    }
    if (lifeStage.present) {
      map['life_stage'] = Variable<String>(lifeStage.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedingPlansCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('mealsPerDay: $mealsPerDay, ')
          ..write('foodName: $foodName, ')
          ..write('kcalPer100g: $kcalPer100g, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('lifeStage: $lifeStage, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MealLogsTable extends MealLogs with TableInfo<$MealLogsTable, MealLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fedAtMeta = const VerificationMeta('fedAt');
  @override
  late final GeneratedColumn<DateTime> fedAt = GeneratedColumn<DateTime>(
    'fed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foodNameMeta = const VerificationMeta(
    'foodName',
  );
  @override
  late final GeneratedColumn<String> foodName = GeneratedColumn<String>(
    'food_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalPer100gMeta = const VerificationMeta(
    'kcalPer100g',
  );
  @override
  late final GeneratedColumn<double> kcalPer100g = GeneratedColumn<double>(
    'kcal_per100g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mealTypeMeta = const VerificationMeta(
    'mealType',
  );
  @override
  late final GeneratedColumn<String> mealType = GeneratedColumn<String>(
    'meal_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    fedAt,
    foodName,
    grams,
    kcalPer100g,
    mealType,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('fed_at')) {
      context.handle(
        _fedAtMeta,
        fedAt.isAcceptableOrUnknown(data['fed_at']!, _fedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fedAtMeta);
    }
    if (data.containsKey('food_name')) {
      context.handle(
        _foodNameMeta,
        foodName.isAcceptableOrUnknown(data['food_name']!, _foodNameMeta),
      );
    } else if (isInserting) {
      context.missing(_foodNameMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    if (data.containsKey('kcal_per100g')) {
      context.handle(
        _kcalPer100gMeta,
        kcalPer100g.isAcceptableOrUnknown(
          data['kcal_per100g']!,
          _kcalPer100gMeta,
        ),
      );
    }
    if (data.containsKey('meal_type')) {
      context.handle(
        _mealTypeMeta,
        mealType.isAcceptableOrUnknown(data['meal_type']!, _mealTypeMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      fedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fed_at'],
      )!,
      foodName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_name'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
      kcalPer100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kcal_per100g'],
      ),
      mealType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_type'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $MealLogsTable createAlias(String alias) {
    return $MealLogsTable(attachedDatabase, alias);
  }
}

class MealLog extends DataClass implements Insertable<MealLog> {
  final int id;
  final int petId;
  final DateTime fedAt;
  final String foodName;
  final double grams;
  final double? kcalPer100g;
  final String mealType;
  final String? notes;
  const MealLog({
    required this.id,
    required this.petId,
    required this.fedAt,
    required this.foodName,
    required this.grams,
    this.kcalPer100g,
    required this.mealType,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['fed_at'] = Variable<DateTime>(fedAt);
    map['food_name'] = Variable<String>(foodName);
    map['grams'] = Variable<double>(grams);
    if (!nullToAbsent || kcalPer100g != null) {
      map['kcal_per100g'] = Variable<double>(kcalPer100g);
    }
    map['meal_type'] = Variable<String>(mealType);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  MealLogsCompanion toCompanion(bool nullToAbsent) {
    return MealLogsCompanion(
      id: Value(id),
      petId: Value(petId),
      fedAt: Value(fedAt),
      foodName: Value(foodName),
      grams: Value(grams),
      kcalPer100g: kcalPer100g == null && nullToAbsent
          ? const Value.absent()
          : Value(kcalPer100g),
      mealType: Value(mealType),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory MealLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealLog(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      fedAt: serializer.fromJson<DateTime>(json['fedAt']),
      foodName: serializer.fromJson<String>(json['foodName']),
      grams: serializer.fromJson<double>(json['grams']),
      kcalPer100g: serializer.fromJson<double?>(json['kcalPer100g']),
      mealType: serializer.fromJson<String>(json['mealType']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'fedAt': serializer.toJson<DateTime>(fedAt),
      'foodName': serializer.toJson<String>(foodName),
      'grams': serializer.toJson<double>(grams),
      'kcalPer100g': serializer.toJson<double?>(kcalPer100g),
      'mealType': serializer.toJson<String>(mealType),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  MealLog copyWith({
    int? id,
    int? petId,
    DateTime? fedAt,
    String? foodName,
    double? grams,
    Value<double?> kcalPer100g = const Value.absent(),
    String? mealType,
    Value<String?> notes = const Value.absent(),
  }) => MealLog(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    fedAt: fedAt ?? this.fedAt,
    foodName: foodName ?? this.foodName,
    grams: grams ?? this.grams,
    kcalPer100g: kcalPer100g.present ? kcalPer100g.value : this.kcalPer100g,
    mealType: mealType ?? this.mealType,
    notes: notes.present ? notes.value : this.notes,
  );
  MealLog copyWithCompanion(MealLogsCompanion data) {
    return MealLog(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      fedAt: data.fedAt.present ? data.fedAt.value : this.fedAt,
      foodName: data.foodName.present ? data.foodName.value : this.foodName,
      grams: data.grams.present ? data.grams.value : this.grams,
      kcalPer100g: data.kcalPer100g.present
          ? data.kcalPer100g.value
          : this.kcalPer100g,
      mealType: data.mealType.present ? data.mealType.value : this.mealType,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealLog(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('fedAt: $fedAt, ')
          ..write('foodName: $foodName, ')
          ..write('grams: $grams, ')
          ..write('kcalPer100g: $kcalPer100g, ')
          ..write('mealType: $mealType, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    fedAt,
    foodName,
    grams,
    kcalPer100g,
    mealType,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealLog &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.fedAt == this.fedAt &&
          other.foodName == this.foodName &&
          other.grams == this.grams &&
          other.kcalPer100g == this.kcalPer100g &&
          other.mealType == this.mealType &&
          other.notes == this.notes);
}

class MealLogsCompanion extends UpdateCompanion<MealLog> {
  final Value<int> id;
  final Value<int> petId;
  final Value<DateTime> fedAt;
  final Value<String> foodName;
  final Value<double> grams;
  final Value<double?> kcalPer100g;
  final Value<String> mealType;
  final Value<String?> notes;
  const MealLogsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.fedAt = const Value.absent(),
    this.foodName = const Value.absent(),
    this.grams = const Value.absent(),
    this.kcalPer100g = const Value.absent(),
    this.mealType = const Value.absent(),
    this.notes = const Value.absent(),
  });
  MealLogsCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required DateTime fedAt,
    required String foodName,
    required double grams,
    this.kcalPer100g = const Value.absent(),
    this.mealType = const Value.absent(),
    this.notes = const Value.absent(),
  }) : petId = Value(petId),
       fedAt = Value(fedAt),
       foodName = Value(foodName),
       grams = Value(grams);
  static Insertable<MealLog> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<DateTime>? fedAt,
    Expression<String>? foodName,
    Expression<double>? grams,
    Expression<double>? kcalPer100g,
    Expression<String>? mealType,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (fedAt != null) 'fed_at': fedAt,
      if (foodName != null) 'food_name': foodName,
      if (grams != null) 'grams': grams,
      if (kcalPer100g != null) 'kcal_per100g': kcalPer100g,
      if (mealType != null) 'meal_type': mealType,
      if (notes != null) 'notes': notes,
    });
  }

  MealLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<DateTime>? fedAt,
    Value<String>? foodName,
    Value<double>? grams,
    Value<double?>? kcalPer100g,
    Value<String>? mealType,
    Value<String?>? notes,
  }) {
    return MealLogsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      fedAt: fedAt ?? this.fedAt,
      foodName: foodName ?? this.foodName,
      grams: grams ?? this.grams,
      kcalPer100g: kcalPer100g ?? this.kcalPer100g,
      mealType: mealType ?? this.mealType,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (fedAt.present) {
      map['fed_at'] = Variable<DateTime>(fedAt.value);
    }
    if (foodName.present) {
      map['food_name'] = Variable<String>(foodName.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (kcalPer100g.present) {
      map['kcal_per100g'] = Variable<double>(kcalPer100g.value);
    }
    if (mealType.present) {
      map['meal_type'] = Variable<String>(mealType.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealLogsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('fedAt: $fedAt, ')
          ..write('foodName: $foodName, ')
          ..write('grams: $grams, ')
          ..write('kcalPer100g: $kcalPer100g, ')
          ..write('mealType: $mealType, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $WalkGoalsTable extends WalkGoals
    with TableInfo<$WalkGoalsTable, WalkGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WalkGoalsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _weeklyDistanceKmMeta = const VerificationMeta(
    'weeklyDistanceKm',
  );
  @override
  late final GeneratedColumn<double> weeklyDistanceKm = GeneratedColumn<double>(
    'weekly_distance_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weeklyMinutesMeta = const VerificationMeta(
    'weeklyMinutes',
  );
  @override
  late final GeneratedColumn<int> weeklyMinutes = GeneratedColumn<int>(
    'weekly_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyWalksMeta = const VerificationMeta(
    'dailyWalks',
  );
  @override
  late final GeneratedColumn<int> dailyWalks = GeneratedColumn<int>(
    'daily_walks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    weeklyDistanceKm,
    weeklyMinutes,
    dailyWalks,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'walk_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<WalkGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('weekly_distance_km')) {
      context.handle(
        _weeklyDistanceKmMeta,
        weeklyDistanceKm.isAcceptableOrUnknown(
          data['weekly_distance_km']!,
          _weeklyDistanceKmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weeklyDistanceKmMeta);
    }
    if (data.containsKey('weekly_minutes')) {
      context.handle(
        _weeklyMinutesMeta,
        weeklyMinutes.isAcceptableOrUnknown(
          data['weekly_minutes']!,
          _weeklyMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weeklyMinutesMeta);
    }
    if (data.containsKey('daily_walks')) {
      context.handle(
        _dailyWalksMeta,
        dailyWalks.isAcceptableOrUnknown(data['daily_walks']!, _dailyWalksMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WalkGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalkGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      weeklyDistanceKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weekly_distance_km'],
      )!,
      weeklyMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_minutes'],
      )!,
      dailyWalks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_walks'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WalkGoalsTable createAlias(String alias) {
    return $WalkGoalsTable(attachedDatabase, alias);
  }
}

class WalkGoal extends DataClass implements Insertable<WalkGoal> {
  final int id;
  final int petId;
  final double weeklyDistanceKm;
  final int weeklyMinutes;
  final int dailyWalks;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WalkGoal({
    required this.id,
    required this.petId,
    required this.weeklyDistanceKm,
    required this.weeklyMinutes,
    required this.dailyWalks,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['weekly_distance_km'] = Variable<double>(weeklyDistanceKm);
    map['weekly_minutes'] = Variable<int>(weeklyMinutes);
    map['daily_walks'] = Variable<int>(dailyWalks);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WalkGoalsCompanion toCompanion(bool nullToAbsent) {
    return WalkGoalsCompanion(
      id: Value(id),
      petId: Value(petId),
      weeklyDistanceKm: Value(weeklyDistanceKm),
      weeklyMinutes: Value(weeklyMinutes),
      dailyWalks: Value(dailyWalks),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WalkGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalkGoal(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      weeklyDistanceKm: serializer.fromJson<double>(json['weeklyDistanceKm']),
      weeklyMinutes: serializer.fromJson<int>(json['weeklyMinutes']),
      dailyWalks: serializer.fromJson<int>(json['dailyWalks']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'weeklyDistanceKm': serializer.toJson<double>(weeklyDistanceKm),
      'weeklyMinutes': serializer.toJson<int>(weeklyMinutes),
      'dailyWalks': serializer.toJson<int>(dailyWalks),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WalkGoal copyWith({
    int? id,
    int? petId,
    double? weeklyDistanceKm,
    int? weeklyMinutes,
    int? dailyWalks,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => WalkGoal(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    weeklyDistanceKm: weeklyDistanceKm ?? this.weeklyDistanceKm,
    weeklyMinutes: weeklyMinutes ?? this.weeklyMinutes,
    dailyWalks: dailyWalks ?? this.dailyWalks,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WalkGoal copyWithCompanion(WalkGoalsCompanion data) {
    return WalkGoal(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      weeklyDistanceKm: data.weeklyDistanceKm.present
          ? data.weeklyDistanceKm.value
          : this.weeklyDistanceKm,
      weeklyMinutes: data.weeklyMinutes.present
          ? data.weeklyMinutes.value
          : this.weeklyMinutes,
      dailyWalks: data.dailyWalks.present
          ? data.dailyWalks.value
          : this.dailyWalks,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalkGoal(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('weeklyDistanceKm: $weeklyDistanceKm, ')
          ..write('weeklyMinutes: $weeklyMinutes, ')
          ..write('dailyWalks: $dailyWalks, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    weeklyDistanceKm,
    weeklyMinutes,
    dailyWalks,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalkGoal &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.weeklyDistanceKm == this.weeklyDistanceKm &&
          other.weeklyMinutes == this.weeklyMinutes &&
          other.dailyWalks == this.dailyWalks &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WalkGoalsCompanion extends UpdateCompanion<WalkGoal> {
  final Value<int> id;
  final Value<int> petId;
  final Value<double> weeklyDistanceKm;
  final Value<int> weeklyMinutes;
  final Value<int> dailyWalks;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const WalkGoalsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.weeklyDistanceKm = const Value.absent(),
    this.weeklyMinutes = const Value.absent(),
    this.dailyWalks = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  WalkGoalsCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required double weeklyDistanceKm,
    required int weeklyMinutes,
    this.dailyWalks = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : petId = Value(petId),
       weeklyDistanceKm = Value(weeklyDistanceKm),
       weeklyMinutes = Value(weeklyMinutes),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WalkGoal> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<double>? weeklyDistanceKm,
    Expression<int>? weeklyMinutes,
    Expression<int>? dailyWalks,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (weeklyDistanceKm != null) 'weekly_distance_km': weeklyDistanceKm,
      if (weeklyMinutes != null) 'weekly_minutes': weeklyMinutes,
      if (dailyWalks != null) 'daily_walks': dailyWalks,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  WalkGoalsCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<double>? weeklyDistanceKm,
    Value<int>? weeklyMinutes,
    Value<int>? dailyWalks,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return WalkGoalsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      weeklyDistanceKm: weeklyDistanceKm ?? this.weeklyDistanceKm,
      weeklyMinutes: weeklyMinutes ?? this.weeklyMinutes,
      dailyWalks: dailyWalks ?? this.dailyWalks,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (weeklyDistanceKm.present) {
      map['weekly_distance_km'] = Variable<double>(weeklyDistanceKm.value);
    }
    if (weeklyMinutes.present) {
      map['weekly_minutes'] = Variable<int>(weeklyMinutes.value);
    }
    if (dailyWalks.present) {
      map['daily_walks'] = Variable<int>(dailyWalks.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalkGoalsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('weeklyDistanceKm: $weeklyDistanceKm, ')
          ..write('weeklyMinutes: $weeklyMinutes, ')
          ..write('dailyWalks: $dailyWalks, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $WalkLogsTable extends WalkLogs with TableInfo<$WalkLogsTable, WalkLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WalkLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceKmMeta = const VerificationMeta(
    'distanceKm',
  );
  @override
  late final GeneratedColumn<double> distanceKm = GeneratedColumn<double>(
    'distance_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intensityMeta = const VerificationMeta(
    'intensity',
  );
  @override
  late final GeneratedColumn<String> intensity = GeneratedColumn<String>(
    'intensity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('moderate'),
  );
  static const VerificationMeta _routeNotesMeta = const VerificationMeta(
    'routeNotes',
  );
  @override
  late final GeneratedColumn<String> routeNotes = GeneratedColumn<String>(
    'route_notes',
    aliasedName,
    true,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    startedAt,
    durationMinutes,
    distanceKm,
    intensity,
    routeNotes,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'walk_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WalkLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinutesMeta);
    }
    if (data.containsKey('distance_km')) {
      context.handle(
        _distanceKmMeta,
        distanceKm.isAcceptableOrUnknown(data['distance_km']!, _distanceKmMeta),
      );
    } else if (isInserting) {
      context.missing(_distanceKmMeta);
    }
    if (data.containsKey('intensity')) {
      context.handle(
        _intensityMeta,
        intensity.isAcceptableOrUnknown(data['intensity']!, _intensityMeta),
      );
    }
    if (data.containsKey('route_notes')) {
      context.handle(
        _routeNotesMeta,
        routeNotes.isAcceptableOrUnknown(data['route_notes']!, _routeNotesMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WalkLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalkLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      distanceKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_km'],
      )!,
      intensity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intensity'],
      )!,
      routeNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_notes'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $WalkLogsTable createAlias(String alias) {
    return $WalkLogsTable(attachedDatabase, alias);
  }
}

class WalkLog extends DataClass implements Insertable<WalkLog> {
  final int id;
  final int petId;
  final DateTime startedAt;
  final int durationMinutes;
  final double distanceKm;
  final String intensity;
  final String? routeNotes;
  final String? notes;
  const WalkLog({
    required this.id,
    required this.petId,
    required this.startedAt,
    required this.durationMinutes,
    required this.distanceKm,
    required this.intensity,
    this.routeNotes,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['duration_minutes'] = Variable<int>(durationMinutes);
    map['distance_km'] = Variable<double>(distanceKm);
    map['intensity'] = Variable<String>(intensity);
    if (!nullToAbsent || routeNotes != null) {
      map['route_notes'] = Variable<String>(routeNotes);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WalkLogsCompanion toCompanion(bool nullToAbsent) {
    return WalkLogsCompanion(
      id: Value(id),
      petId: Value(petId),
      startedAt: Value(startedAt),
      durationMinutes: Value(durationMinutes),
      distanceKm: Value(distanceKm),
      intensity: Value(intensity),
      routeNotes: routeNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(routeNotes),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory WalkLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalkLog(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      distanceKm: serializer.fromJson<double>(json['distanceKm']),
      intensity: serializer.fromJson<String>(json['intensity']),
      routeNotes: serializer.fromJson<String?>(json['routeNotes']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'distanceKm': serializer.toJson<double>(distanceKm),
      'intensity': serializer.toJson<String>(intensity),
      'routeNotes': serializer.toJson<String?>(routeNotes),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WalkLog copyWith({
    int? id,
    int? petId,
    DateTime? startedAt,
    int? durationMinutes,
    double? distanceKm,
    String? intensity,
    Value<String?> routeNotes = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => WalkLog(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    startedAt: startedAt ?? this.startedAt,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    distanceKm: distanceKm ?? this.distanceKm,
    intensity: intensity ?? this.intensity,
    routeNotes: routeNotes.present ? routeNotes.value : this.routeNotes,
    notes: notes.present ? notes.value : this.notes,
  );
  WalkLog copyWithCompanion(WalkLogsCompanion data) {
    return WalkLog(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      distanceKm: data.distanceKm.present
          ? data.distanceKm.value
          : this.distanceKm,
      intensity: data.intensity.present ? data.intensity.value : this.intensity,
      routeNotes: data.routeNotes.present
          ? data.routeNotes.value
          : this.routeNotes,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalkLog(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('intensity: $intensity, ')
          ..write('routeNotes: $routeNotes, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    startedAt,
    durationMinutes,
    distanceKm,
    intensity,
    routeNotes,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalkLog &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.startedAt == this.startedAt &&
          other.durationMinutes == this.durationMinutes &&
          other.distanceKm == this.distanceKm &&
          other.intensity == this.intensity &&
          other.routeNotes == this.routeNotes &&
          other.notes == this.notes);
}

class WalkLogsCompanion extends UpdateCompanion<WalkLog> {
  final Value<int> id;
  final Value<int> petId;
  final Value<DateTime> startedAt;
  final Value<int> durationMinutes;
  final Value<double> distanceKm;
  final Value<String> intensity;
  final Value<String?> routeNotes;
  final Value<String?> notes;
  const WalkLogsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.intensity = const Value.absent(),
    this.routeNotes = const Value.absent(),
    this.notes = const Value.absent(),
  });
  WalkLogsCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required DateTime startedAt,
    required int durationMinutes,
    required double distanceKm,
    this.intensity = const Value.absent(),
    this.routeNotes = const Value.absent(),
    this.notes = const Value.absent(),
  }) : petId = Value(petId),
       startedAt = Value(startedAt),
       durationMinutes = Value(durationMinutes),
       distanceKm = Value(distanceKm);
  static Insertable<WalkLog> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<DateTime>? startedAt,
    Expression<int>? durationMinutes,
    Expression<double>? distanceKm,
    Expression<String>? intensity,
    Expression<String>? routeNotes,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (startedAt != null) 'started_at': startedAt,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (distanceKm != null) 'distance_km': distanceKm,
      if (intensity != null) 'intensity': intensity,
      if (routeNotes != null) 'route_notes': routeNotes,
      if (notes != null) 'notes': notes,
    });
  }

  WalkLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<DateTime>? startedAt,
    Value<int>? durationMinutes,
    Value<double>? distanceKm,
    Value<String>? intensity,
    Value<String?>? routeNotes,
    Value<String?>? notes,
  }) {
    return WalkLogsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      startedAt: startedAt ?? this.startedAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      distanceKm: distanceKm ?? this.distanceKm,
      intensity: intensity ?? this.intensity,
      routeNotes: routeNotes ?? this.routeNotes,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (distanceKm.present) {
      map['distance_km'] = Variable<double>(distanceKm.value);
    }
    if (intensity.present) {
      map['intensity'] = Variable<String>(intensity.value);
    }
    if (routeNotes.present) {
      map['route_notes'] = Variable<String>(routeNotes.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalkLogsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('intensity: $intensity, ')
          ..write('routeNotes: $routeNotes, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $GroomingPlansTable extends GroomingPlans
    with TableInfo<$GroomingPlansTable, GroomingPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GroomingPlansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _serviceMeta = const VerificationMeta(
    'service',
  );
  @override
  late final GeneratedColumn<String> service = GeneratedColumn<String>(
    'service',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coatTypeMeta = const VerificationMeta(
    'coatType',
  );
  @override
  late final GeneratedColumn<String> coatType = GeneratedColumn<String>(
    'coat_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('medium'),
  );
  static const VerificationMeta _lastGroomedAtMeta = const VerificationMeta(
    'lastGroomedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastGroomedAt =
      GeneratedColumn<DateTime>(
        'last_groomed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nextDueAtMeta = const VerificationMeta(
    'nextDueAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextDueAt = GeneratedColumn<DateTime>(
    'next_due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    service,
    intervalDays,
    coatType,
    lastGroomedAt,
    nextDueAt,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grooming_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<GroomingPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('service')) {
      context.handle(
        _serviceMeta,
        service.isAcceptableOrUnknown(data['service']!, _serviceMeta),
      );
    } else if (isInserting) {
      context.missing(_serviceMeta);
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_intervalDaysMeta);
    }
    if (data.containsKey('coat_type')) {
      context.handle(
        _coatTypeMeta,
        coatType.isAcceptableOrUnknown(data['coat_type']!, _coatTypeMeta),
      );
    }
    if (data.containsKey('last_groomed_at')) {
      context.handle(
        _lastGroomedAtMeta,
        lastGroomedAt.isAcceptableOrUnknown(
          data['last_groomed_at']!,
          _lastGroomedAtMeta,
        ),
      );
    }
    if (data.containsKey('next_due_at')) {
      context.handle(
        _nextDueAtMeta,
        nextDueAt.isAcceptableOrUnknown(data['next_due_at']!, _nextDueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_nextDueAtMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GroomingPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GroomingPlan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      service: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service'],
      )!,
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      )!,
      coatType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coat_type'],
      )!,
      lastGroomedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_groomed_at'],
      ),
      nextDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_due_at'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $GroomingPlansTable createAlias(String alias) {
    return $GroomingPlansTable(attachedDatabase, alias);
  }
}

class GroomingPlan extends DataClass implements Insertable<GroomingPlan> {
  final int id;
  final int petId;
  final String service;
  final int intervalDays;
  final String coatType;
  final DateTime? lastGroomedAt;
  final DateTime nextDueAt;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  const GroomingPlan({
    required this.id,
    required this.petId,
    required this.service,
    required this.intervalDays,
    required this.coatType,
    this.lastGroomedAt,
    required this.nextDueAt,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['service'] = Variable<String>(service);
    map['interval_days'] = Variable<int>(intervalDays);
    map['coat_type'] = Variable<String>(coatType);
    if (!nullToAbsent || lastGroomedAt != null) {
      map['last_groomed_at'] = Variable<DateTime>(lastGroomedAt);
    }
    map['next_due_at'] = Variable<DateTime>(nextDueAt);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  GroomingPlansCompanion toCompanion(bool nullToAbsent) {
    return GroomingPlansCompanion(
      id: Value(id),
      petId: Value(petId),
      service: Value(service),
      intervalDays: Value(intervalDays),
      coatType: Value(coatType),
      lastGroomedAt: lastGroomedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastGroomedAt),
      nextDueAt: Value(nextDueAt),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory GroomingPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GroomingPlan(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      service: serializer.fromJson<String>(json['service']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      coatType: serializer.fromJson<String>(json['coatType']),
      lastGroomedAt: serializer.fromJson<DateTime?>(json['lastGroomedAt']),
      nextDueAt: serializer.fromJson<DateTime>(json['nextDueAt']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'service': serializer.toJson<String>(service),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'coatType': serializer.toJson<String>(coatType),
      'lastGroomedAt': serializer.toJson<DateTime?>(lastGroomedAt),
      'nextDueAt': serializer.toJson<DateTime>(nextDueAt),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  GroomingPlan copyWith({
    int? id,
    int? petId,
    String? service,
    int? intervalDays,
    String? coatType,
    Value<DateTime?> lastGroomedAt = const Value.absent(),
    DateTime? nextDueAt,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => GroomingPlan(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    service: service ?? this.service,
    intervalDays: intervalDays ?? this.intervalDays,
    coatType: coatType ?? this.coatType,
    lastGroomedAt: lastGroomedAt.present
        ? lastGroomedAt.value
        : this.lastGroomedAt,
    nextDueAt: nextDueAt ?? this.nextDueAt,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  GroomingPlan copyWithCompanion(GroomingPlansCompanion data) {
    return GroomingPlan(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      service: data.service.present ? data.service.value : this.service,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      coatType: data.coatType.present ? data.coatType.value : this.coatType,
      lastGroomedAt: data.lastGroomedAt.present
          ? data.lastGroomedAt.value
          : this.lastGroomedAt,
      nextDueAt: data.nextDueAt.present ? data.nextDueAt.value : this.nextDueAt,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GroomingPlan(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('service: $service, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('coatType: $coatType, ')
          ..write('lastGroomedAt: $lastGroomedAt, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    service,
    intervalDays,
    coatType,
    lastGroomedAt,
    nextDueAt,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GroomingPlan &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.service == this.service &&
          other.intervalDays == this.intervalDays &&
          other.coatType == this.coatType &&
          other.lastGroomedAt == this.lastGroomedAt &&
          other.nextDueAt == this.nextDueAt &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class GroomingPlansCompanion extends UpdateCompanion<GroomingPlan> {
  final Value<int> id;
  final Value<int> petId;
  final Value<String> service;
  final Value<int> intervalDays;
  final Value<String> coatType;
  final Value<DateTime?> lastGroomedAt;
  final Value<DateTime> nextDueAt;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const GroomingPlansCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.service = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.coatType = const Value.absent(),
    this.lastGroomedAt = const Value.absent(),
    this.nextDueAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  GroomingPlansCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required String service,
    required int intervalDays,
    this.coatType = const Value.absent(),
    this.lastGroomedAt = const Value.absent(),
    required DateTime nextDueAt,
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : petId = Value(petId),
       service = Value(service),
       intervalDays = Value(intervalDays),
       nextDueAt = Value(nextDueAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<GroomingPlan> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<String>? service,
    Expression<int>? intervalDays,
    Expression<String>? coatType,
    Expression<DateTime>? lastGroomedAt,
    Expression<DateTime>? nextDueAt,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (service != null) 'service': service,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (coatType != null) 'coat_type': coatType,
      if (lastGroomedAt != null) 'last_groomed_at': lastGroomedAt,
      if (nextDueAt != null) 'next_due_at': nextDueAt,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  GroomingPlansCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<String>? service,
    Value<int>? intervalDays,
    Value<String>? coatType,
    Value<DateTime?>? lastGroomedAt,
    Value<DateTime>? nextDueAt,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return GroomingPlansCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      service: service ?? this.service,
      intervalDays: intervalDays ?? this.intervalDays,
      coatType: coatType ?? this.coatType,
      lastGroomedAt: lastGroomedAt ?? this.lastGroomedAt,
      nextDueAt: nextDueAt ?? this.nextDueAt,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (service.present) {
      map['service'] = Variable<String>(service.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (coatType.present) {
      map['coat_type'] = Variable<String>(coatType.value);
    }
    if (lastGroomedAt.present) {
      map['last_groomed_at'] = Variable<DateTime>(lastGroomedAt.value);
    }
    if (nextDueAt.present) {
      map['next_due_at'] = Variable<DateTime>(nextDueAt.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroomingPlansCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('service: $service, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('coatType: $coatType, ')
          ..write('lastGroomedAt: $lastGroomedAt, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $GroomingLogsTable extends GroomingLogs
    with TableInfo<$GroomingLogsTable, GroomingLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GroomingLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _groomedAtMeta = const VerificationMeta(
    'groomedAt',
  );
  @override
  late final GeneratedColumn<DateTime> groomedAt = GeneratedColumn<DateTime>(
    'groomed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serviceMeta = const VerificationMeta(
    'service',
  );
  @override
  late final GeneratedColumn<String> service = GeneratedColumn<String>(
    'service',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<double> cost = GeneratedColumn<double>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groomerNameMeta = const VerificationMeta(
    'groomerName',
  );
  @override
  late final GeneratedColumn<String> groomerName = GeneratedColumn<String>(
    'groomer_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextDueAtMeta = const VerificationMeta(
    'nextDueAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextDueAt = GeneratedColumn<DateTime>(
    'next_due_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    groomedAt,
    service,
    cost,
    groomerName,
    nextDueAt,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grooming_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<GroomingLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('groomed_at')) {
      context.handle(
        _groomedAtMeta,
        groomedAt.isAcceptableOrUnknown(data['groomed_at']!, _groomedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_groomedAtMeta);
    }
    if (data.containsKey('service')) {
      context.handle(
        _serviceMeta,
        service.isAcceptableOrUnknown(data['service']!, _serviceMeta),
      );
    } else if (isInserting) {
      context.missing(_serviceMeta);
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('groomer_name')) {
      context.handle(
        _groomerNameMeta,
        groomerName.isAcceptableOrUnknown(
          data['groomer_name']!,
          _groomerNameMeta,
        ),
      );
    }
    if (data.containsKey('next_due_at')) {
      context.handle(
        _nextDueAtMeta,
        nextDueAt.isAcceptableOrUnknown(data['next_due_at']!, _nextDueAtMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GroomingLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GroomingLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      groomedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}groomed_at'],
      )!,
      service: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service'],
      )!,
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost'],
      ),
      groomerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}groomer_name'],
      ),
      nextDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_due_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $GroomingLogsTable createAlias(String alias) {
    return $GroomingLogsTable(attachedDatabase, alias);
  }
}

class GroomingLog extends DataClass implements Insertable<GroomingLog> {
  final int id;
  final int petId;
  final DateTime groomedAt;
  final String service;
  final double? cost;
  final String? groomerName;
  final DateTime? nextDueAt;
  final String? notes;
  const GroomingLog({
    required this.id,
    required this.petId,
    required this.groomedAt,
    required this.service,
    this.cost,
    this.groomerName,
    this.nextDueAt,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['groomed_at'] = Variable<DateTime>(groomedAt);
    map['service'] = Variable<String>(service);
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<double>(cost);
    }
    if (!nullToAbsent || groomerName != null) {
      map['groomer_name'] = Variable<String>(groomerName);
    }
    if (!nullToAbsent || nextDueAt != null) {
      map['next_due_at'] = Variable<DateTime>(nextDueAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  GroomingLogsCompanion toCompanion(bool nullToAbsent) {
    return GroomingLogsCompanion(
      id: Value(id),
      petId: Value(petId),
      groomedAt: Value(groomedAt),
      service: Value(service),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      groomerName: groomerName == null && nullToAbsent
          ? const Value.absent()
          : Value(groomerName),
      nextDueAt: nextDueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDueAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory GroomingLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GroomingLog(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      groomedAt: serializer.fromJson<DateTime>(json['groomedAt']),
      service: serializer.fromJson<String>(json['service']),
      cost: serializer.fromJson<double?>(json['cost']),
      groomerName: serializer.fromJson<String?>(json['groomerName']),
      nextDueAt: serializer.fromJson<DateTime?>(json['nextDueAt']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'groomedAt': serializer.toJson<DateTime>(groomedAt),
      'service': serializer.toJson<String>(service),
      'cost': serializer.toJson<double?>(cost),
      'groomerName': serializer.toJson<String?>(groomerName),
      'nextDueAt': serializer.toJson<DateTime?>(nextDueAt),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  GroomingLog copyWith({
    int? id,
    int? petId,
    DateTime? groomedAt,
    String? service,
    Value<double?> cost = const Value.absent(),
    Value<String?> groomerName = const Value.absent(),
    Value<DateTime?> nextDueAt = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => GroomingLog(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    groomedAt: groomedAt ?? this.groomedAt,
    service: service ?? this.service,
    cost: cost.present ? cost.value : this.cost,
    groomerName: groomerName.present ? groomerName.value : this.groomerName,
    nextDueAt: nextDueAt.present ? nextDueAt.value : this.nextDueAt,
    notes: notes.present ? notes.value : this.notes,
  );
  GroomingLog copyWithCompanion(GroomingLogsCompanion data) {
    return GroomingLog(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      groomedAt: data.groomedAt.present ? data.groomedAt.value : this.groomedAt,
      service: data.service.present ? data.service.value : this.service,
      cost: data.cost.present ? data.cost.value : this.cost,
      groomerName: data.groomerName.present
          ? data.groomerName.value
          : this.groomerName,
      nextDueAt: data.nextDueAt.present ? data.nextDueAt.value : this.nextDueAt,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GroomingLog(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('groomedAt: $groomedAt, ')
          ..write('service: $service, ')
          ..write('cost: $cost, ')
          ..write('groomerName: $groomerName, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    groomedAt,
    service,
    cost,
    groomerName,
    nextDueAt,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GroomingLog &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.groomedAt == this.groomedAt &&
          other.service == this.service &&
          other.cost == this.cost &&
          other.groomerName == this.groomerName &&
          other.nextDueAt == this.nextDueAt &&
          other.notes == this.notes);
}

class GroomingLogsCompanion extends UpdateCompanion<GroomingLog> {
  final Value<int> id;
  final Value<int> petId;
  final Value<DateTime> groomedAt;
  final Value<String> service;
  final Value<double?> cost;
  final Value<String?> groomerName;
  final Value<DateTime?> nextDueAt;
  final Value<String?> notes;
  const GroomingLogsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.groomedAt = const Value.absent(),
    this.service = const Value.absent(),
    this.cost = const Value.absent(),
    this.groomerName = const Value.absent(),
    this.nextDueAt = const Value.absent(),
    this.notes = const Value.absent(),
  });
  GroomingLogsCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required DateTime groomedAt,
    required String service,
    this.cost = const Value.absent(),
    this.groomerName = const Value.absent(),
    this.nextDueAt = const Value.absent(),
    this.notes = const Value.absent(),
  }) : petId = Value(petId),
       groomedAt = Value(groomedAt),
       service = Value(service);
  static Insertable<GroomingLog> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<DateTime>? groomedAt,
    Expression<String>? service,
    Expression<double>? cost,
    Expression<String>? groomerName,
    Expression<DateTime>? nextDueAt,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (groomedAt != null) 'groomed_at': groomedAt,
      if (service != null) 'service': service,
      if (cost != null) 'cost': cost,
      if (groomerName != null) 'groomer_name': groomerName,
      if (nextDueAt != null) 'next_due_at': nextDueAt,
      if (notes != null) 'notes': notes,
    });
  }

  GroomingLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<DateTime>? groomedAt,
    Value<String>? service,
    Value<double?>? cost,
    Value<String?>? groomerName,
    Value<DateTime?>? nextDueAt,
    Value<String?>? notes,
  }) {
    return GroomingLogsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      groomedAt: groomedAt ?? this.groomedAt,
      service: service ?? this.service,
      cost: cost ?? this.cost,
      groomerName: groomerName ?? this.groomerName,
      nextDueAt: nextDueAt ?? this.nextDueAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (groomedAt.present) {
      map['groomed_at'] = Variable<DateTime>(groomedAt.value);
    }
    if (service.present) {
      map['service'] = Variable<String>(service.value);
    }
    if (cost.present) {
      map['cost'] = Variable<double>(cost.value);
    }
    if (groomerName.present) {
      map['groomer_name'] = Variable<String>(groomerName.value);
    }
    if (nextDueAt.present) {
      map['next_due_at'] = Variable<DateTime>(nextDueAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroomingLogsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('groomedAt: $groomedAt, ')
          ..write('service: $service, ')
          ..write('cost: $cost, ')
          ..write('groomerName: $groomerName, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $VetAppointmentsTable extends VetAppointments
    with TableInfo<$VetAppointmentsTable, VetAppointment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VetAppointmentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visitTypeMeta = const VerificationMeta(
    'visitType',
  );
  @override
  late final GeneratedColumn<String> visitType = GeneratedColumn<String>(
    'visit_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('checkup'),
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
  static const VerificationMeta _clinicMeta = const VerificationMeta('clinic');
  @override
  late final GeneratedColumn<String> clinic = GeneratedColumn<String>(
    'clinic',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vetNameMeta = const VerificationMeta(
    'vetName',
  );
  @override
  late final GeneratedColumn<String> vetName = GeneratedColumn<String>(
    'vet_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estimatedCostMeta = const VerificationMeta(
    'estimatedCost',
  );
  @override
  late final GeneratedColumn<double> estimatedCost = GeneratedColumn<double>(
    'estimated_cost',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualCostMeta = const VerificationMeta(
    'actualCost',
  );
  @override
  late final GeneratedColumn<double> actualCost = GeneratedColumn<double>(
    'actual_cost',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('scheduled'),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    title,
    visitType,
    scheduledAt,
    clinic,
    vetName,
    estimatedCost,
    actualCost,
    status,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vet_appointments';
  @override
  VerificationContext validateIntegrity(
    Insertable<VetAppointment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('visit_type')) {
      context.handle(
        _visitTypeMeta,
        visitType.isAcceptableOrUnknown(data['visit_type']!, _visitTypeMeta),
      );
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
    if (data.containsKey('clinic')) {
      context.handle(
        _clinicMeta,
        clinic.isAcceptableOrUnknown(data['clinic']!, _clinicMeta),
      );
    }
    if (data.containsKey('vet_name')) {
      context.handle(
        _vetNameMeta,
        vetName.isAcceptableOrUnknown(data['vet_name']!, _vetNameMeta),
      );
    }
    if (data.containsKey('estimated_cost')) {
      context.handle(
        _estimatedCostMeta,
        estimatedCost.isAcceptableOrUnknown(
          data['estimated_cost']!,
          _estimatedCostMeta,
        ),
      );
    }
    if (data.containsKey('actual_cost')) {
      context.handle(
        _actualCostMeta,
        actualCost.isAcceptableOrUnknown(data['actual_cost']!, _actualCostMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VetAppointment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VetAppointment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      visitType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_type'],
      )!,
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_at'],
      )!,
      clinic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clinic'],
      ),
      vetName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vet_name'],
      ),
      estimatedCost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}estimated_cost'],
      ),
      actualCost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}actual_cost'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $VetAppointmentsTable createAlias(String alias) {
    return $VetAppointmentsTable(attachedDatabase, alias);
  }
}

class VetAppointment extends DataClass implements Insertable<VetAppointment> {
  final int id;
  final int petId;
  final String title;
  final String visitType;
  final DateTime scheduledAt;
  final String? clinic;
  final String? vetName;
  final double? estimatedCost;
  final double? actualCost;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const VetAppointment({
    required this.id,
    required this.petId,
    required this.title,
    required this.visitType,
    required this.scheduledAt,
    this.clinic,
    this.vetName,
    this.estimatedCost,
    this.actualCost,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['title'] = Variable<String>(title);
    map['visit_type'] = Variable<String>(visitType);
    map['scheduled_at'] = Variable<DateTime>(scheduledAt);
    if (!nullToAbsent || clinic != null) {
      map['clinic'] = Variable<String>(clinic);
    }
    if (!nullToAbsent || vetName != null) {
      map['vet_name'] = Variable<String>(vetName);
    }
    if (!nullToAbsent || estimatedCost != null) {
      map['estimated_cost'] = Variable<double>(estimatedCost);
    }
    if (!nullToAbsent || actualCost != null) {
      map['actual_cost'] = Variable<double>(actualCost);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  VetAppointmentsCompanion toCompanion(bool nullToAbsent) {
    return VetAppointmentsCompanion(
      id: Value(id),
      petId: Value(petId),
      title: Value(title),
      visitType: Value(visitType),
      scheduledAt: Value(scheduledAt),
      clinic: clinic == null && nullToAbsent
          ? const Value.absent()
          : Value(clinic),
      vetName: vetName == null && nullToAbsent
          ? const Value.absent()
          : Value(vetName),
      estimatedCost: estimatedCost == null && nullToAbsent
          ? const Value.absent()
          : Value(estimatedCost),
      actualCost: actualCost == null && nullToAbsent
          ? const Value.absent()
          : Value(actualCost),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory VetAppointment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VetAppointment(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      title: serializer.fromJson<String>(json['title']),
      visitType: serializer.fromJson<String>(json['visitType']),
      scheduledAt: serializer.fromJson<DateTime>(json['scheduledAt']),
      clinic: serializer.fromJson<String?>(json['clinic']),
      vetName: serializer.fromJson<String?>(json['vetName']),
      estimatedCost: serializer.fromJson<double?>(json['estimatedCost']),
      actualCost: serializer.fromJson<double?>(json['actualCost']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'title': serializer.toJson<String>(title),
      'visitType': serializer.toJson<String>(visitType),
      'scheduledAt': serializer.toJson<DateTime>(scheduledAt),
      'clinic': serializer.toJson<String?>(clinic),
      'vetName': serializer.toJson<String?>(vetName),
      'estimatedCost': serializer.toJson<double?>(estimatedCost),
      'actualCost': serializer.toJson<double?>(actualCost),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  VetAppointment copyWith({
    int? id,
    int? petId,
    String? title,
    String? visitType,
    DateTime? scheduledAt,
    Value<String?> clinic = const Value.absent(),
    Value<String?> vetName = const Value.absent(),
    Value<double?> estimatedCost = const Value.absent(),
    Value<double?> actualCost = const Value.absent(),
    String? status,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => VetAppointment(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    title: title ?? this.title,
    visitType: visitType ?? this.visitType,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    clinic: clinic.present ? clinic.value : this.clinic,
    vetName: vetName.present ? vetName.value : this.vetName,
    estimatedCost: estimatedCost.present
        ? estimatedCost.value
        : this.estimatedCost,
    actualCost: actualCost.present ? actualCost.value : this.actualCost,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  VetAppointment copyWithCompanion(VetAppointmentsCompanion data) {
    return VetAppointment(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      title: data.title.present ? data.title.value : this.title,
      visitType: data.visitType.present ? data.visitType.value : this.visitType,
      scheduledAt: data.scheduledAt.present
          ? data.scheduledAt.value
          : this.scheduledAt,
      clinic: data.clinic.present ? data.clinic.value : this.clinic,
      vetName: data.vetName.present ? data.vetName.value : this.vetName,
      estimatedCost: data.estimatedCost.present
          ? data.estimatedCost.value
          : this.estimatedCost,
      actualCost: data.actualCost.present
          ? data.actualCost.value
          : this.actualCost,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VetAppointment(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('title: $title, ')
          ..write('visitType: $visitType, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('clinic: $clinic, ')
          ..write('vetName: $vetName, ')
          ..write('estimatedCost: $estimatedCost, ')
          ..write('actualCost: $actualCost, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    title,
    visitType,
    scheduledAt,
    clinic,
    vetName,
    estimatedCost,
    actualCost,
    status,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VetAppointment &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.title == this.title &&
          other.visitType == this.visitType &&
          other.scheduledAt == this.scheduledAt &&
          other.clinic == this.clinic &&
          other.vetName == this.vetName &&
          other.estimatedCost == this.estimatedCost &&
          other.actualCost == this.actualCost &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class VetAppointmentsCompanion extends UpdateCompanion<VetAppointment> {
  final Value<int> id;
  final Value<int> petId;
  final Value<String> title;
  final Value<String> visitType;
  final Value<DateTime> scheduledAt;
  final Value<String?> clinic;
  final Value<String?> vetName;
  final Value<double?> estimatedCost;
  final Value<double?> actualCost;
  final Value<String> status;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const VetAppointmentsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.title = const Value.absent(),
    this.visitType = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.clinic = const Value.absent(),
    this.vetName = const Value.absent(),
    this.estimatedCost = const Value.absent(),
    this.actualCost = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  VetAppointmentsCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required String title,
    this.visitType = const Value.absent(),
    required DateTime scheduledAt,
    this.clinic = const Value.absent(),
    this.vetName = const Value.absent(),
    this.estimatedCost = const Value.absent(),
    this.actualCost = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : petId = Value(petId),
       title = Value(title),
       scheduledAt = Value(scheduledAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<VetAppointment> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<String>? title,
    Expression<String>? visitType,
    Expression<DateTime>? scheduledAt,
    Expression<String>? clinic,
    Expression<String>? vetName,
    Expression<double>? estimatedCost,
    Expression<double>? actualCost,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (title != null) 'title': title,
      if (visitType != null) 'visit_type': visitType,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (clinic != null) 'clinic': clinic,
      if (vetName != null) 'vet_name': vetName,
      if (estimatedCost != null) 'estimated_cost': estimatedCost,
      if (actualCost != null) 'actual_cost': actualCost,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  VetAppointmentsCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<String>? title,
    Value<String>? visitType,
    Value<DateTime>? scheduledAt,
    Value<String?>? clinic,
    Value<String?>? vetName,
    Value<double?>? estimatedCost,
    Value<double?>? actualCost,
    Value<String>? status,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return VetAppointmentsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      visitType: visitType ?? this.visitType,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      clinic: clinic ?? this.clinic,
      vetName: vetName ?? this.vetName,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      actualCost: actualCost ?? this.actualCost,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (visitType.present) {
      map['visit_type'] = Variable<String>(visitType.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt.value);
    }
    if (clinic.present) {
      map['clinic'] = Variable<String>(clinic.value);
    }
    if (vetName.present) {
      map['vet_name'] = Variable<String>(vetName.value);
    }
    if (estimatedCost.present) {
      map['estimated_cost'] = Variable<double>(estimatedCost.value);
    }
    if (actualCost.present) {
      map['actual_cost'] = Variable<double>(actualCost.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VetAppointmentsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('title: $title, ')
          ..write('visitType: $visitType, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('clinic: $clinic, ')
          ..write('vetName: $vetName, ')
          ..write('estimatedCost: $estimatedCost, ')
          ..write('actualCost: $actualCost, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CostEntriesTable extends CostEntries
    with TableInfo<$CostEntriesTable, CostEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CostEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spentAtMeta = const VerificationMeta(
    'spentAt',
  );
  @override
  late final GeneratedColumn<DateTime> spentAt = GeneratedColumn<DateTime>(
    'spent_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    category,
    amount,
    spentAt,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cost_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CostEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('spent_at')) {
      context.handle(
        _spentAtMeta,
        spentAt.isAcceptableOrUnknown(data['spent_at']!, _spentAtMeta),
      );
    } else if (isInserting) {
      context.missing(_spentAtMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CostEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CostEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      spentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}spent_at'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $CostEntriesTable createAlias(String alias) {
    return $CostEntriesTable(attachedDatabase, alias);
  }
}

class CostEntry extends DataClass implements Insertable<CostEntry> {
  final int id;
  final int petId;
  final String category;
  final double amount;
  final DateTime spentAt;
  final String? notes;
  const CostEntry({
    required this.id,
    required this.petId,
    required this.category,
    required this.amount,
    required this.spentAt,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['category'] = Variable<String>(category);
    map['amount'] = Variable<double>(amount);
    map['spent_at'] = Variable<DateTime>(spentAt);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  CostEntriesCompanion toCompanion(bool nullToAbsent) {
    return CostEntriesCompanion(
      id: Value(id),
      petId: Value(petId),
      category: Value(category),
      amount: Value(amount),
      spentAt: Value(spentAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory CostEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CostEntry(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      category: serializer.fromJson<String>(json['category']),
      amount: serializer.fromJson<double>(json['amount']),
      spentAt: serializer.fromJson<DateTime>(json['spentAt']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'category': serializer.toJson<String>(category),
      'amount': serializer.toJson<double>(amount),
      'spentAt': serializer.toJson<DateTime>(spentAt),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  CostEntry copyWith({
    int? id,
    int? petId,
    String? category,
    double? amount,
    DateTime? spentAt,
    Value<String?> notes = const Value.absent(),
  }) => CostEntry(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    spentAt: spentAt ?? this.spentAt,
    notes: notes.present ? notes.value : this.notes,
  );
  CostEntry copyWithCompanion(CostEntriesCompanion data) {
    return CostEntry(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      spentAt: data.spentAt.present ? data.spentAt.value : this.spentAt,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CostEntry(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('spentAt: $spentAt, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, petId, category, amount, spentAt, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CostEntry &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.spentAt == this.spentAt &&
          other.notes == this.notes);
}

class CostEntriesCompanion extends UpdateCompanion<CostEntry> {
  final Value<int> id;
  final Value<int> petId;
  final Value<String> category;
  final Value<double> amount;
  final Value<DateTime> spentAt;
  final Value<String?> notes;
  const CostEntriesCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.spentAt = const Value.absent(),
    this.notes = const Value.absent(),
  });
  CostEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required String category,
    required double amount,
    required DateTime spentAt,
    this.notes = const Value.absent(),
  }) : petId = Value(petId),
       category = Value(category),
       amount = Value(amount),
       spentAt = Value(spentAt);
  static Insertable<CostEntry> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<String>? category,
    Expression<double>? amount,
    Expression<DateTime>? spentAt,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (spentAt != null) 'spent_at': spentAt,
      if (notes != null) 'notes': notes,
    });
  }

  CostEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<String>? category,
    Value<double>? amount,
    Value<DateTime>? spentAt,
    Value<String?>? notes,
  }) {
    return CostEntriesCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      spentAt: spentAt ?? this.spentAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (spentAt.present) {
      map['spent_at'] = Variable<DateTime>(spentAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CostEntriesCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('spentAt: $spentAt, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $SymptomEntriesTable extends SymptomEntries
    with TableInfo<$SymptomEntriesTable, SymptomEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SymptomEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _observedAtMeta = const VerificationMeta(
    'observedAt',
  );
  @override
  late final GeneratedColumn<DateTime> observedAt = GeneratedColumn<DateTime>(
    'observed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _symptomMeta = const VerificationMeta(
    'symptom',
  );
  @override
  late final GeneratedColumn<String> symptom = GeneratedColumn<String>(
    'symptom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<String> severity = GeneratedColumn<String>(
    'severity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('mild'),
  );
  static const VerificationMeta _appetiteMeta = const VerificationMeta(
    'appetite',
  );
  @override
  late final GeneratedColumn<String> appetite = GeneratedColumn<String>(
    'appetite',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('normal'),
  );
  static const VerificationMeta _energyMeta = const VerificationMeta('energy');
  @override
  late final GeneratedColumn<String> energy = GeneratedColumn<String>(
    'energy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('normal'),
  );
  static const VerificationMeta _temperatureCMeta = const VerificationMeta(
    'temperatureC',
  );
  @override
  late final GeneratedColumn<double> temperatureC = GeneratedColumn<double>(
    'temperature_c',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vetContactedMeta = const VerificationMeta(
    'vetContacted',
  );
  @override
  late final GeneratedColumn<bool> vetContacted = GeneratedColumn<bool>(
    'vet_contacted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("vet_contacted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    observedAt,
    symptom,
    severity,
    appetite,
    energy,
    temperatureC,
    vetContacted,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'symptom_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SymptomEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('observed_at')) {
      context.handle(
        _observedAtMeta,
        observedAt.isAcceptableOrUnknown(data['observed_at']!, _observedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_observedAtMeta);
    }
    if (data.containsKey('symptom')) {
      context.handle(
        _symptomMeta,
        symptom.isAcceptableOrUnknown(data['symptom']!, _symptomMeta),
      );
    } else if (isInserting) {
      context.missing(_symptomMeta);
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    }
    if (data.containsKey('appetite')) {
      context.handle(
        _appetiteMeta,
        appetite.isAcceptableOrUnknown(data['appetite']!, _appetiteMeta),
      );
    }
    if (data.containsKey('energy')) {
      context.handle(
        _energyMeta,
        energy.isAcceptableOrUnknown(data['energy']!, _energyMeta),
      );
    }
    if (data.containsKey('temperature_c')) {
      context.handle(
        _temperatureCMeta,
        temperatureC.isAcceptableOrUnknown(
          data['temperature_c']!,
          _temperatureCMeta,
        ),
      );
    }
    if (data.containsKey('vet_contacted')) {
      context.handle(
        _vetContactedMeta,
        vetContacted.isAcceptableOrUnknown(
          data['vet_contacted']!,
          _vetContactedMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SymptomEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SymptomEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      observedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}observed_at'],
      )!,
      symptom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symptom'],
      )!,
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}severity'],
      )!,
      appetite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appetite'],
      )!,
      energy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}energy'],
      )!,
      temperatureC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temperature_c'],
      ),
      vetContacted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}vet_contacted'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $SymptomEntriesTable createAlias(String alias) {
    return $SymptomEntriesTable(attachedDatabase, alias);
  }
}

class SymptomEntry extends DataClass implements Insertable<SymptomEntry> {
  final int id;
  final int petId;
  final DateTime observedAt;
  final String symptom;
  final String severity;
  final String appetite;
  final String energy;
  final double? temperatureC;
  final bool vetContacted;
  final String? notes;
  const SymptomEntry({
    required this.id,
    required this.petId,
    required this.observedAt,
    required this.symptom,
    required this.severity,
    required this.appetite,
    required this.energy,
    this.temperatureC,
    required this.vetContacted,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['observed_at'] = Variable<DateTime>(observedAt);
    map['symptom'] = Variable<String>(symptom);
    map['severity'] = Variable<String>(severity);
    map['appetite'] = Variable<String>(appetite);
    map['energy'] = Variable<String>(energy);
    if (!nullToAbsent || temperatureC != null) {
      map['temperature_c'] = Variable<double>(temperatureC);
    }
    map['vet_contacted'] = Variable<bool>(vetContacted);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  SymptomEntriesCompanion toCompanion(bool nullToAbsent) {
    return SymptomEntriesCompanion(
      id: Value(id),
      petId: Value(petId),
      observedAt: Value(observedAt),
      symptom: Value(symptom),
      severity: Value(severity),
      appetite: Value(appetite),
      energy: Value(energy),
      temperatureC: temperatureC == null && nullToAbsent
          ? const Value.absent()
          : Value(temperatureC),
      vetContacted: Value(vetContacted),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory SymptomEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SymptomEntry(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      observedAt: serializer.fromJson<DateTime>(json['observedAt']),
      symptom: serializer.fromJson<String>(json['symptom']),
      severity: serializer.fromJson<String>(json['severity']),
      appetite: serializer.fromJson<String>(json['appetite']),
      energy: serializer.fromJson<String>(json['energy']),
      temperatureC: serializer.fromJson<double?>(json['temperatureC']),
      vetContacted: serializer.fromJson<bool>(json['vetContacted']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'observedAt': serializer.toJson<DateTime>(observedAt),
      'symptom': serializer.toJson<String>(symptom),
      'severity': serializer.toJson<String>(severity),
      'appetite': serializer.toJson<String>(appetite),
      'energy': serializer.toJson<String>(energy),
      'temperatureC': serializer.toJson<double?>(temperatureC),
      'vetContacted': serializer.toJson<bool>(vetContacted),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  SymptomEntry copyWith({
    int? id,
    int? petId,
    DateTime? observedAt,
    String? symptom,
    String? severity,
    String? appetite,
    String? energy,
    Value<double?> temperatureC = const Value.absent(),
    bool? vetContacted,
    Value<String?> notes = const Value.absent(),
  }) => SymptomEntry(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    observedAt: observedAt ?? this.observedAt,
    symptom: symptom ?? this.symptom,
    severity: severity ?? this.severity,
    appetite: appetite ?? this.appetite,
    energy: energy ?? this.energy,
    temperatureC: temperatureC.present ? temperatureC.value : this.temperatureC,
    vetContacted: vetContacted ?? this.vetContacted,
    notes: notes.present ? notes.value : this.notes,
  );
  SymptomEntry copyWithCompanion(SymptomEntriesCompanion data) {
    return SymptomEntry(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      observedAt: data.observedAt.present
          ? data.observedAt.value
          : this.observedAt,
      symptom: data.symptom.present ? data.symptom.value : this.symptom,
      severity: data.severity.present ? data.severity.value : this.severity,
      appetite: data.appetite.present ? data.appetite.value : this.appetite,
      energy: data.energy.present ? data.energy.value : this.energy,
      temperatureC: data.temperatureC.present
          ? data.temperatureC.value
          : this.temperatureC,
      vetContacted: data.vetContacted.present
          ? data.vetContacted.value
          : this.vetContacted,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SymptomEntry(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('observedAt: $observedAt, ')
          ..write('symptom: $symptom, ')
          ..write('severity: $severity, ')
          ..write('appetite: $appetite, ')
          ..write('energy: $energy, ')
          ..write('temperatureC: $temperatureC, ')
          ..write('vetContacted: $vetContacted, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    observedAt,
    symptom,
    severity,
    appetite,
    energy,
    temperatureC,
    vetContacted,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SymptomEntry &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.observedAt == this.observedAt &&
          other.symptom == this.symptom &&
          other.severity == this.severity &&
          other.appetite == this.appetite &&
          other.energy == this.energy &&
          other.temperatureC == this.temperatureC &&
          other.vetContacted == this.vetContacted &&
          other.notes == this.notes);
}

class SymptomEntriesCompanion extends UpdateCompanion<SymptomEntry> {
  final Value<int> id;
  final Value<int> petId;
  final Value<DateTime> observedAt;
  final Value<String> symptom;
  final Value<String> severity;
  final Value<String> appetite;
  final Value<String> energy;
  final Value<double?> temperatureC;
  final Value<bool> vetContacted;
  final Value<String?> notes;
  const SymptomEntriesCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.observedAt = const Value.absent(),
    this.symptom = const Value.absent(),
    this.severity = const Value.absent(),
    this.appetite = const Value.absent(),
    this.energy = const Value.absent(),
    this.temperatureC = const Value.absent(),
    this.vetContacted = const Value.absent(),
    this.notes = const Value.absent(),
  });
  SymptomEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required DateTime observedAt,
    required String symptom,
    this.severity = const Value.absent(),
    this.appetite = const Value.absent(),
    this.energy = const Value.absent(),
    this.temperatureC = const Value.absent(),
    this.vetContacted = const Value.absent(),
    this.notes = const Value.absent(),
  }) : petId = Value(petId),
       observedAt = Value(observedAt),
       symptom = Value(symptom);
  static Insertable<SymptomEntry> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<DateTime>? observedAt,
    Expression<String>? symptom,
    Expression<String>? severity,
    Expression<String>? appetite,
    Expression<String>? energy,
    Expression<double>? temperatureC,
    Expression<bool>? vetContacted,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (observedAt != null) 'observed_at': observedAt,
      if (symptom != null) 'symptom': symptom,
      if (severity != null) 'severity': severity,
      if (appetite != null) 'appetite': appetite,
      if (energy != null) 'energy': energy,
      if (temperatureC != null) 'temperature_c': temperatureC,
      if (vetContacted != null) 'vet_contacted': vetContacted,
      if (notes != null) 'notes': notes,
    });
  }

  SymptomEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<DateTime>? observedAt,
    Value<String>? symptom,
    Value<String>? severity,
    Value<String>? appetite,
    Value<String>? energy,
    Value<double?>? temperatureC,
    Value<bool>? vetContacted,
    Value<String?>? notes,
  }) {
    return SymptomEntriesCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      observedAt: observedAt ?? this.observedAt,
      symptom: symptom ?? this.symptom,
      severity: severity ?? this.severity,
      appetite: appetite ?? this.appetite,
      energy: energy ?? this.energy,
      temperatureC: temperatureC ?? this.temperatureC,
      vetContacted: vetContacted ?? this.vetContacted,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (observedAt.present) {
      map['observed_at'] = Variable<DateTime>(observedAt.value);
    }
    if (symptom.present) {
      map['symptom'] = Variable<String>(symptom.value);
    }
    if (severity.present) {
      map['severity'] = Variable<String>(severity.value);
    }
    if (appetite.present) {
      map['appetite'] = Variable<String>(appetite.value);
    }
    if (energy.present) {
      map['energy'] = Variable<String>(energy.value);
    }
    if (temperatureC.present) {
      map['temperature_c'] = Variable<double>(temperatureC.value);
    }
    if (vetContacted.present) {
      map['vet_contacted'] = Variable<bool>(vetContacted.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SymptomEntriesCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('observedAt: $observedAt, ')
          ..write('symptom: $symptom, ')
          ..write('severity: $severity, ')
          ..write('appetite: $appetite, ')
          ..write('energy: $energy, ')
          ..write('temperatureC: $temperatureC, ')
          ..write('vetContacted: $vetContacted, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $TrainingGoalsTable extends TrainingGoals
    with TableInfo<$TrainingGoalsTable, TrainingGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrainingGoalsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _skillMeta = const VerificationMeta('skill');
  @override
  late final GeneratedColumn<String> skill = GeneratedColumn<String>(
    'skill',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('obedience'),
  );
  static const VerificationMeta _targetLevelMeta = const VerificationMeta(
    'targetLevel',
  );
  @override
  late final GeneratedColumn<String> targetLevel = GeneratedColumn<String>(
    'target_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('reliable'),
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<DateTime> targetDate = GeneratedColumn<DateTime>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentLevelMeta = const VerificationMeta(
    'currentLevel',
  );
  @override
  late final GeneratedColumn<String> currentLevel = GeneratedColumn<String>(
    'current_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('beginner'),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    skill,
    category,
    targetLevel,
    targetDate,
    currentLevel,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'training_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrainingGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('skill')) {
      context.handle(
        _skillMeta,
        skill.isAcceptableOrUnknown(data['skill']!, _skillMeta),
      );
    } else if (isInserting) {
      context.missing(_skillMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('target_level')) {
      context.handle(
        _targetLevelMeta,
        targetLevel.isAcceptableOrUnknown(
          data['target_level']!,
          _targetLevelMeta,
        ),
      );
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('current_level')) {
      context.handle(
        _currentLevelMeta,
        currentLevel.isAcceptableOrUnknown(
          data['current_level']!,
          _currentLevelMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrainingGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrainingGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      skill: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      targetLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_level'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}target_date'],
      ),
      currentLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_level'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TrainingGoalsTable createAlias(String alias) {
    return $TrainingGoalsTable(attachedDatabase, alias);
  }
}

class TrainingGoal extends DataClass implements Insertable<TrainingGoal> {
  final int id;
  final int petId;
  final String skill;
  final String category;
  final String targetLevel;
  final DateTime? targetDate;
  final String currentLevel;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  const TrainingGoal({
    required this.id,
    required this.petId,
    required this.skill,
    required this.category,
    required this.targetLevel,
    this.targetDate,
    required this.currentLevel,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['skill'] = Variable<String>(skill);
    map['category'] = Variable<String>(category);
    map['target_level'] = Variable<String>(targetLevel);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<DateTime>(targetDate);
    }
    map['current_level'] = Variable<String>(currentLevel);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TrainingGoalsCompanion toCompanion(bool nullToAbsent) {
    return TrainingGoalsCompanion(
      id: Value(id),
      petId: Value(petId),
      skill: Value(skill),
      category: Value(category),
      targetLevel: Value(targetLevel),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      currentLevel: Value(currentLevel),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TrainingGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrainingGoal(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      skill: serializer.fromJson<String>(json['skill']),
      category: serializer.fromJson<String>(json['category']),
      targetLevel: serializer.fromJson<String>(json['targetLevel']),
      targetDate: serializer.fromJson<DateTime?>(json['targetDate']),
      currentLevel: serializer.fromJson<String>(json['currentLevel']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'skill': serializer.toJson<String>(skill),
      'category': serializer.toJson<String>(category),
      'targetLevel': serializer.toJson<String>(targetLevel),
      'targetDate': serializer.toJson<DateTime?>(targetDate),
      'currentLevel': serializer.toJson<String>(currentLevel),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TrainingGoal copyWith({
    int? id,
    int? petId,
    String? skill,
    String? category,
    String? targetLevel,
    Value<DateTime?> targetDate = const Value.absent(),
    String? currentLevel,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TrainingGoal(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    skill: skill ?? this.skill,
    category: category ?? this.category,
    targetLevel: targetLevel ?? this.targetLevel,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    currentLevel: currentLevel ?? this.currentLevel,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TrainingGoal copyWithCompanion(TrainingGoalsCompanion data) {
    return TrainingGoal(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      skill: data.skill.present ? data.skill.value : this.skill,
      category: data.category.present ? data.category.value : this.category,
      targetLevel: data.targetLevel.present
          ? data.targetLevel.value
          : this.targetLevel,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      currentLevel: data.currentLevel.present
          ? data.currentLevel.value
          : this.currentLevel,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrainingGoal(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('skill: $skill, ')
          ..write('category: $category, ')
          ..write('targetLevel: $targetLevel, ')
          ..write('targetDate: $targetDate, ')
          ..write('currentLevel: $currentLevel, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    skill,
    category,
    targetLevel,
    targetDate,
    currentLevel,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrainingGoal &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.skill == this.skill &&
          other.category == this.category &&
          other.targetLevel == this.targetLevel &&
          other.targetDate == this.targetDate &&
          other.currentLevel == this.currentLevel &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TrainingGoalsCompanion extends UpdateCompanion<TrainingGoal> {
  final Value<int> id;
  final Value<int> petId;
  final Value<String> skill;
  final Value<String> category;
  final Value<String> targetLevel;
  final Value<DateTime?> targetDate;
  final Value<String> currentLevel;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const TrainingGoalsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.skill = const Value.absent(),
    this.category = const Value.absent(),
    this.targetLevel = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.currentLevel = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TrainingGoalsCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required String skill,
    this.category = const Value.absent(),
    this.targetLevel = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.currentLevel = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : petId = Value(petId),
       skill = Value(skill),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TrainingGoal> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<String>? skill,
    Expression<String>? category,
    Expression<String>? targetLevel,
    Expression<DateTime>? targetDate,
    Expression<String>? currentLevel,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (skill != null) 'skill': skill,
      if (category != null) 'category': category,
      if (targetLevel != null) 'target_level': targetLevel,
      if (targetDate != null) 'target_date': targetDate,
      if (currentLevel != null) 'current_level': currentLevel,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TrainingGoalsCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<String>? skill,
    Value<String>? category,
    Value<String>? targetLevel,
    Value<DateTime?>? targetDate,
    Value<String>? currentLevel,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return TrainingGoalsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      skill: skill ?? this.skill,
      category: category ?? this.category,
      targetLevel: targetLevel ?? this.targetLevel,
      targetDate: targetDate ?? this.targetDate,
      currentLevel: currentLevel ?? this.currentLevel,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (skill.present) {
      map['skill'] = Variable<String>(skill.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (targetLevel.present) {
      map['target_level'] = Variable<String>(targetLevel.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<DateTime>(targetDate.value);
    }
    if (currentLevel.present) {
      map['current_level'] = Variable<String>(currentLevel.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrainingGoalsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('skill: $skill, ')
          ..write('category: $category, ')
          ..write('targetLevel: $targetLevel, ')
          ..write('targetDate: $targetDate, ')
          ..write('currentLevel: $currentLevel, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TrainingEntriesTable extends TrainingEntries
    with TableInfo<$TrainingEntriesTable, TrainingEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrainingEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _trainedAtMeta = const VerificationMeta(
    'trainedAt',
  );
  @override
  late final GeneratedColumn<DateTime> trainedAt = GeneratedColumn<DateTime>(
    'trained_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skillMeta = const VerificationMeta('skill');
  @override
  late final GeneratedColumn<String> skill = GeneratedColumn<String>(
    'skill',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('obedience'),
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _successRateMeta = const VerificationMeta(
    'successRate',
  );
  @override
  late final GeneratedColumn<double> successRate = GeneratedColumn<double>(
    'success_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isMilestoneMeta = const VerificationMeta(
    'isMilestone',
  );
  @override
  late final GeneratedColumn<bool> isMilestone = GeneratedColumn<bool>(
    'is_milestone',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_milestone" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    trainedAt,
    skill,
    category,
    durationMinutes,
    successRate,
    isMilestone,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'training_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrainingEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('trained_at')) {
      context.handle(
        _trainedAtMeta,
        trainedAt.isAcceptableOrUnknown(data['trained_at']!, _trainedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_trainedAtMeta);
    }
    if (data.containsKey('skill')) {
      context.handle(
        _skillMeta,
        skill.isAcceptableOrUnknown(data['skill']!, _skillMeta),
      );
    } else if (isInserting) {
      context.missing(_skillMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinutesMeta);
    }
    if (data.containsKey('success_rate')) {
      context.handle(
        _successRateMeta,
        successRate.isAcceptableOrUnknown(
          data['success_rate']!,
          _successRateMeta,
        ),
      );
    }
    if (data.containsKey('is_milestone')) {
      context.handle(
        _isMilestoneMeta,
        isMilestone.isAcceptableOrUnknown(
          data['is_milestone']!,
          _isMilestoneMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrainingEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrainingEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      trainedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}trained_at'],
      )!,
      skill: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      successRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}success_rate'],
      )!,
      isMilestone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_milestone'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $TrainingEntriesTable createAlias(String alias) {
    return $TrainingEntriesTable(attachedDatabase, alias);
  }
}

class TrainingEntry extends DataClass implements Insertable<TrainingEntry> {
  final int id;
  final int petId;
  final DateTime trainedAt;
  final String skill;
  final String category;
  final int durationMinutes;
  final double successRate;
  final bool isMilestone;
  final String? notes;
  const TrainingEntry({
    required this.id,
    required this.petId,
    required this.trainedAt,
    required this.skill,
    required this.category,
    required this.durationMinutes,
    required this.successRate,
    required this.isMilestone,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['trained_at'] = Variable<DateTime>(trainedAt);
    map['skill'] = Variable<String>(skill);
    map['category'] = Variable<String>(category);
    map['duration_minutes'] = Variable<int>(durationMinutes);
    map['success_rate'] = Variable<double>(successRate);
    map['is_milestone'] = Variable<bool>(isMilestone);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  TrainingEntriesCompanion toCompanion(bool nullToAbsent) {
    return TrainingEntriesCompanion(
      id: Value(id),
      petId: Value(petId),
      trainedAt: Value(trainedAt),
      skill: Value(skill),
      category: Value(category),
      durationMinutes: Value(durationMinutes),
      successRate: Value(successRate),
      isMilestone: Value(isMilestone),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory TrainingEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrainingEntry(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      trainedAt: serializer.fromJson<DateTime>(json['trainedAt']),
      skill: serializer.fromJson<String>(json['skill']),
      category: serializer.fromJson<String>(json['category']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      successRate: serializer.fromJson<double>(json['successRate']),
      isMilestone: serializer.fromJson<bool>(json['isMilestone']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'trainedAt': serializer.toJson<DateTime>(trainedAt),
      'skill': serializer.toJson<String>(skill),
      'category': serializer.toJson<String>(category),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'successRate': serializer.toJson<double>(successRate),
      'isMilestone': serializer.toJson<bool>(isMilestone),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  TrainingEntry copyWith({
    int? id,
    int? petId,
    DateTime? trainedAt,
    String? skill,
    String? category,
    int? durationMinutes,
    double? successRate,
    bool? isMilestone,
    Value<String?> notes = const Value.absent(),
  }) => TrainingEntry(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    trainedAt: trainedAt ?? this.trainedAt,
    skill: skill ?? this.skill,
    category: category ?? this.category,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    successRate: successRate ?? this.successRate,
    isMilestone: isMilestone ?? this.isMilestone,
    notes: notes.present ? notes.value : this.notes,
  );
  TrainingEntry copyWithCompanion(TrainingEntriesCompanion data) {
    return TrainingEntry(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      trainedAt: data.trainedAt.present ? data.trainedAt.value : this.trainedAt,
      skill: data.skill.present ? data.skill.value : this.skill,
      category: data.category.present ? data.category.value : this.category,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      successRate: data.successRate.present
          ? data.successRate.value
          : this.successRate,
      isMilestone: data.isMilestone.present
          ? data.isMilestone.value
          : this.isMilestone,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrainingEntry(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('trainedAt: $trainedAt, ')
          ..write('skill: $skill, ')
          ..write('category: $category, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('successRate: $successRate, ')
          ..write('isMilestone: $isMilestone, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    trainedAt,
    skill,
    category,
    durationMinutes,
    successRate,
    isMilestone,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrainingEntry &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.trainedAt == this.trainedAt &&
          other.skill == this.skill &&
          other.category == this.category &&
          other.durationMinutes == this.durationMinutes &&
          other.successRate == this.successRate &&
          other.isMilestone == this.isMilestone &&
          other.notes == this.notes);
}

class TrainingEntriesCompanion extends UpdateCompanion<TrainingEntry> {
  final Value<int> id;
  final Value<int> petId;
  final Value<DateTime> trainedAt;
  final Value<String> skill;
  final Value<String> category;
  final Value<int> durationMinutes;
  final Value<double> successRate;
  final Value<bool> isMilestone;
  final Value<String?> notes;
  const TrainingEntriesCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.trainedAt = const Value.absent(),
    this.skill = const Value.absent(),
    this.category = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.successRate = const Value.absent(),
    this.isMilestone = const Value.absent(),
    this.notes = const Value.absent(),
  });
  TrainingEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required DateTime trainedAt,
    required String skill,
    this.category = const Value.absent(),
    required int durationMinutes,
    this.successRate = const Value.absent(),
    this.isMilestone = const Value.absent(),
    this.notes = const Value.absent(),
  }) : petId = Value(petId),
       trainedAt = Value(trainedAt),
       skill = Value(skill),
       durationMinutes = Value(durationMinutes);
  static Insertable<TrainingEntry> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<DateTime>? trainedAt,
    Expression<String>? skill,
    Expression<String>? category,
    Expression<int>? durationMinutes,
    Expression<double>? successRate,
    Expression<bool>? isMilestone,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (trainedAt != null) 'trained_at': trainedAt,
      if (skill != null) 'skill': skill,
      if (category != null) 'category': category,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (successRate != null) 'success_rate': successRate,
      if (isMilestone != null) 'is_milestone': isMilestone,
      if (notes != null) 'notes': notes,
    });
  }

  TrainingEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<DateTime>? trainedAt,
    Value<String>? skill,
    Value<String>? category,
    Value<int>? durationMinutes,
    Value<double>? successRate,
    Value<bool>? isMilestone,
    Value<String?>? notes,
  }) {
    return TrainingEntriesCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      trainedAt: trainedAt ?? this.trainedAt,
      skill: skill ?? this.skill,
      category: category ?? this.category,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      successRate: successRate ?? this.successRate,
      isMilestone: isMilestone ?? this.isMilestone,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (trainedAt.present) {
      map['trained_at'] = Variable<DateTime>(trainedAt.value);
    }
    if (skill.present) {
      map['skill'] = Variable<String>(skill.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (successRate.present) {
      map['success_rate'] = Variable<double>(successRate.value);
    }
    if (isMilestone.present) {
      map['is_milestone'] = Variable<bool>(isMilestone.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrainingEntriesCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('trainedAt: $trainedAt, ')
          ..write('skill: $skill, ')
          ..write('category: $category, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('successRate: $successRate, ')
          ..write('isMilestone: $isMilestone, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $PetDocumentsTable extends PetDocuments
    with TableInfo<$PetDocumentsTable, PetDocument> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PetDocumentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
  );
  static const VerificationMeta _issuedAtMeta = const VerificationMeta(
    'issuedAt',
  );
  @override
  late final GeneratedColumn<DateTime> issuedAt = GeneratedColumn<DateTime>(
    'issued_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceNumberMeta = const VerificationMeta(
    'referenceNumber',
  );
  @override
  late final GeneratedColumn<String> referenceNumber = GeneratedColumn<String>(
    'reference_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _issuerMeta = const VerificationMeta('issuer');
  @override
  late final GeneratedColumn<String> issuer = GeneratedColumn<String>(
    'issuer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    true,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    title,
    category,
    issuedAt,
    expiresAt,
    referenceNumber,
    issuer,
    filePath,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pet_documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<PetDocument> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('issued_at')) {
      context.handle(
        _issuedAtMeta,
        issuedAt.isAcceptableOrUnknown(data['issued_at']!, _issuedAtMeta),
      );
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    }
    if (data.containsKey('reference_number')) {
      context.handle(
        _referenceNumberMeta,
        referenceNumber.isAcceptableOrUnknown(
          data['reference_number']!,
          _referenceNumberMeta,
        ),
      );
    }
    if (data.containsKey('issuer')) {
      context.handle(
        _issuerMeta,
        issuer.isAcceptableOrUnknown(data['issuer']!, _issuerMeta),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PetDocument map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PetDocument(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      issuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}issued_at'],
      ),
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      ),
      referenceNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_number'],
      ),
      issuer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}issuer'],
      ),
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PetDocumentsTable createAlias(String alias) {
    return $PetDocumentsTable(attachedDatabase, alias);
  }
}

class PetDocument extends DataClass implements Insertable<PetDocument> {
  final int id;
  final int petId;
  final String title;
  final String category;
  final DateTime? issuedAt;
  final DateTime? expiresAt;
  final String? referenceNumber;
  final String? issuer;
  final String? filePath;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PetDocument({
    required this.id,
    required this.petId,
    required this.title,
    required this.category,
    this.issuedAt,
    this.expiresAt,
    this.referenceNumber,
    this.issuer,
    this.filePath,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['title'] = Variable<String>(title);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || issuedAt != null) {
      map['issued_at'] = Variable<DateTime>(issuedAt);
    }
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    if (!nullToAbsent || referenceNumber != null) {
      map['reference_number'] = Variable<String>(referenceNumber);
    }
    if (!nullToAbsent || issuer != null) {
      map['issuer'] = Variable<String>(issuer);
    }
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PetDocumentsCompanion toCompanion(bool nullToAbsent) {
    return PetDocumentsCompanion(
      id: Value(id),
      petId: Value(petId),
      title: Value(title),
      category: Value(category),
      issuedAt: issuedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(issuedAt),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      referenceNumber: referenceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceNumber),
      issuer: issuer == null && nullToAbsent
          ? const Value.absent()
          : Value(issuer),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PetDocument.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PetDocument(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<String>(json['category']),
      issuedAt: serializer.fromJson<DateTime?>(json['issuedAt']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      referenceNumber: serializer.fromJson<String?>(json['referenceNumber']),
      issuer: serializer.fromJson<String?>(json['issuer']),
      filePath: serializer.fromJson<String?>(json['filePath']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(category),
      'issuedAt': serializer.toJson<DateTime?>(issuedAt),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'referenceNumber': serializer.toJson<String?>(referenceNumber),
      'issuer': serializer.toJson<String?>(issuer),
      'filePath': serializer.toJson<String?>(filePath),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PetDocument copyWith({
    int? id,
    int? petId,
    String? title,
    String? category,
    Value<DateTime?> issuedAt = const Value.absent(),
    Value<DateTime?> expiresAt = const Value.absent(),
    Value<String?> referenceNumber = const Value.absent(),
    Value<String?> issuer = const Value.absent(),
    Value<String?> filePath = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PetDocument(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    title: title ?? this.title,
    category: category ?? this.category,
    issuedAt: issuedAt.present ? issuedAt.value : this.issuedAt,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    referenceNumber: referenceNumber.present
        ? referenceNumber.value
        : this.referenceNumber,
    issuer: issuer.present ? issuer.value : this.issuer,
    filePath: filePath.present ? filePath.value : this.filePath,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PetDocument copyWithCompanion(PetDocumentsCompanion data) {
    return PetDocument(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      issuedAt: data.issuedAt.present ? data.issuedAt.value : this.issuedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      referenceNumber: data.referenceNumber.present
          ? data.referenceNumber.value
          : this.referenceNumber,
      issuer: data.issuer.present ? data.issuer.value : this.issuer,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PetDocument(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('issuedAt: $issuedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('referenceNumber: $referenceNumber, ')
          ..write('issuer: $issuer, ')
          ..write('filePath: $filePath, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    title,
    category,
    issuedAt,
    expiresAt,
    referenceNumber,
    issuer,
    filePath,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PetDocument &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.title == this.title &&
          other.category == this.category &&
          other.issuedAt == this.issuedAt &&
          other.expiresAt == this.expiresAt &&
          other.referenceNumber == this.referenceNumber &&
          other.issuer == this.issuer &&
          other.filePath == this.filePath &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PetDocumentsCompanion extends UpdateCompanion<PetDocument> {
  final Value<int> id;
  final Value<int> petId;
  final Value<String> title;
  final Value<String> category;
  final Value<DateTime?> issuedAt;
  final Value<DateTime?> expiresAt;
  final Value<String?> referenceNumber;
  final Value<String?> issuer;
  final Value<String?> filePath;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const PetDocumentsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.issuedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.referenceNumber = const Value.absent(),
    this.issuer = const Value.absent(),
    this.filePath = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PetDocumentsCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required String title,
    this.category = const Value.absent(),
    this.issuedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.referenceNumber = const Value.absent(),
    this.issuer = const Value.absent(),
    this.filePath = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : petId = Value(petId),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PetDocument> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<String>? title,
    Expression<String>? category,
    Expression<DateTime>? issuedAt,
    Expression<DateTime>? expiresAt,
    Expression<String>? referenceNumber,
    Expression<String>? issuer,
    Expression<String>? filePath,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (issuedAt != null) 'issued_at': issuedAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (referenceNumber != null) 'reference_number': referenceNumber,
      if (issuer != null) 'issuer': issuer,
      if (filePath != null) 'file_path': filePath,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PetDocumentsCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<String>? title,
    Value<String>? category,
    Value<DateTime?>? issuedAt,
    Value<DateTime?>? expiresAt,
    Value<String?>? referenceNumber,
    Value<String?>? issuer,
    Value<String?>? filePath,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return PetDocumentsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      category: category ?? this.category,
      issuedAt: issuedAt ?? this.issuedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      issuer: issuer ?? this.issuer,
      filePath: filePath ?? this.filePath,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (issuedAt.present) {
      map['issued_at'] = Variable<DateTime>(issuedAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (referenceNumber.present) {
      map['reference_number'] = Variable<String>(referenceNumber.value);
    }
    if (issuer.present) {
      map['issuer'] = Variable<String>(issuer.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PetDocumentsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('issuedAt: $issuedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('referenceNumber: $referenceNumber, ')
          ..write('issuer: $issuer, ')
          ..write('filePath: $filePath, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SavedFiltersTable extends SavedFilters
    with TableInfo<$SavedFiltersTable, SavedFilter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedFiltersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _queryMeta = const VerificationMeta('query');
  @override
  late final GeneratedColumn<String> query = GeneratedColumn<String>(
    'query',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _speciesMeta = const VerificationMeta(
    'species',
  );
  @override
  late final GeneratedColumn<String> species = GeneratedColumn<String>(
    'species',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortKeyMeta = const VerificationMeta(
    'sortKey',
  );
  @override
  late final GeneratedColumn<String> sortKey = GeneratedColumn<String>(
    'sort_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('name'),
  );
  static const VerificationMeta _onlyOverdueMeta = const VerificationMeta(
    'onlyOverdue',
  );
  @override
  late final GeneratedColumn<bool> onlyOverdue = GeneratedColumn<bool>(
    'only_overdue',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("only_overdue" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _includeArchivedMeta = const VerificationMeta(
    'includeArchived',
  );
  @override
  late final GeneratedColumn<bool> includeArchived = GeneratedColumn<bool>(
    'include_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("include_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    query,
    species,
    sortKey,
    onlyOverdue,
    includeArchived,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_filters';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedFilter> instance, {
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
    if (data.containsKey('query')) {
      context.handle(
        _queryMeta,
        query.isAcceptableOrUnknown(data['query']!, _queryMeta),
      );
    }
    if (data.containsKey('species')) {
      context.handle(
        _speciesMeta,
        species.isAcceptableOrUnknown(data['species']!, _speciesMeta),
      );
    }
    if (data.containsKey('sort_key')) {
      context.handle(
        _sortKeyMeta,
        sortKey.isAcceptableOrUnknown(data['sort_key']!, _sortKeyMeta),
      );
    }
    if (data.containsKey('only_overdue')) {
      context.handle(
        _onlyOverdueMeta,
        onlyOverdue.isAcceptableOrUnknown(
          data['only_overdue']!,
          _onlyOverdueMeta,
        ),
      );
    }
    if (data.containsKey('include_archived')) {
      context.handle(
        _includeArchivedMeta,
        includeArchived.isAcceptableOrUnknown(
          data['include_archived']!,
          _includeArchivedMeta,
        ),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedFilter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedFilter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      query: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query'],
      )!,
      species: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species'],
      ),
      sortKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sort_key'],
      )!,
      onlyOverdue: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}only_overdue'],
      )!,
      includeArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}include_archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SavedFiltersTable createAlias(String alias) {
    return $SavedFiltersTable(attachedDatabase, alias);
  }
}

class SavedFilter extends DataClass implements Insertable<SavedFilter> {
  final int id;
  final String name;
  final String query;
  final String? species;
  final String sortKey;
  final bool onlyOverdue;
  final bool includeArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SavedFilter({
    required this.id,
    required this.name,
    required this.query,
    this.species,
    required this.sortKey,
    required this.onlyOverdue,
    required this.includeArchived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['query'] = Variable<String>(query);
    if (!nullToAbsent || species != null) {
      map['species'] = Variable<String>(species);
    }
    map['sort_key'] = Variable<String>(sortKey);
    map['only_overdue'] = Variable<bool>(onlyOverdue);
    map['include_archived'] = Variable<bool>(includeArchived);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SavedFiltersCompanion toCompanion(bool nullToAbsent) {
    return SavedFiltersCompanion(
      id: Value(id),
      name: Value(name),
      query: Value(query),
      species: species == null && nullToAbsent
          ? const Value.absent()
          : Value(species),
      sortKey: Value(sortKey),
      onlyOverdue: Value(onlyOverdue),
      includeArchived: Value(includeArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SavedFilter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedFilter(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      query: serializer.fromJson<String>(json['query']),
      species: serializer.fromJson<String?>(json['species']),
      sortKey: serializer.fromJson<String>(json['sortKey']),
      onlyOverdue: serializer.fromJson<bool>(json['onlyOverdue']),
      includeArchived: serializer.fromJson<bool>(json['includeArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'query': serializer.toJson<String>(query),
      'species': serializer.toJson<String?>(species),
      'sortKey': serializer.toJson<String>(sortKey),
      'onlyOverdue': serializer.toJson<bool>(onlyOverdue),
      'includeArchived': serializer.toJson<bool>(includeArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SavedFilter copyWith({
    int? id,
    String? name,
    String? query,
    Value<String?> species = const Value.absent(),
    String? sortKey,
    bool? onlyOverdue,
    bool? includeArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SavedFilter(
    id: id ?? this.id,
    name: name ?? this.name,
    query: query ?? this.query,
    species: species.present ? species.value : this.species,
    sortKey: sortKey ?? this.sortKey,
    onlyOverdue: onlyOverdue ?? this.onlyOverdue,
    includeArchived: includeArchived ?? this.includeArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SavedFilter copyWithCompanion(SavedFiltersCompanion data) {
    return SavedFilter(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      query: data.query.present ? data.query.value : this.query,
      species: data.species.present ? data.species.value : this.species,
      sortKey: data.sortKey.present ? data.sortKey.value : this.sortKey,
      onlyOverdue: data.onlyOverdue.present
          ? data.onlyOverdue.value
          : this.onlyOverdue,
      includeArchived: data.includeArchived.present
          ? data.includeArchived.value
          : this.includeArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedFilter(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('query: $query, ')
          ..write('species: $species, ')
          ..write('sortKey: $sortKey, ')
          ..write('onlyOverdue: $onlyOverdue, ')
          ..write('includeArchived: $includeArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    query,
    species,
    sortKey,
    onlyOverdue,
    includeArchived,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedFilter &&
          other.id == this.id &&
          other.name == this.name &&
          other.query == this.query &&
          other.species == this.species &&
          other.sortKey == this.sortKey &&
          other.onlyOverdue == this.onlyOverdue &&
          other.includeArchived == this.includeArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SavedFiltersCompanion extends UpdateCompanion<SavedFilter> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> query;
  final Value<String?> species;
  final Value<String> sortKey;
  final Value<bool> onlyOverdue;
  final Value<bool> includeArchived;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SavedFiltersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.query = const Value.absent(),
    this.species = const Value.absent(),
    this.sortKey = const Value.absent(),
    this.onlyOverdue = const Value.absent(),
    this.includeArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SavedFiltersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.query = const Value.absent(),
    this.species = const Value.absent(),
    this.sortKey = const Value.absent(),
    this.onlyOverdue = const Value.absent(),
    this.includeArchived = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SavedFilter> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? query,
    Expression<String>? species,
    Expression<String>? sortKey,
    Expression<bool>? onlyOverdue,
    Expression<bool>? includeArchived,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (query != null) 'query': query,
      if (species != null) 'species': species,
      if (sortKey != null) 'sort_key': sortKey,
      if (onlyOverdue != null) 'only_overdue': onlyOverdue,
      if (includeArchived != null) 'include_archived': includeArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SavedFiltersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? query,
    Value<String?>? species,
    Value<String>? sortKey,
    Value<bool>? onlyOverdue,
    Value<bool>? includeArchived,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return SavedFiltersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      query: query ?? this.query,
      species: species ?? this.species,
      sortKey: sortKey ?? this.sortKey,
      onlyOverdue: onlyOverdue ?? this.onlyOverdue,
      includeArchived: includeArchived ?? this.includeArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (query.present) {
      map['query'] = Variable<String>(query.value);
    }
    if (species.present) {
      map['species'] = Variable<String>(species.value);
    }
    if (sortKey.present) {
      map['sort_key'] = Variable<String>(sortKey.value);
    }
    if (onlyOverdue.present) {
      map['only_overdue'] = Variable<bool>(onlyOverdue.value);
    }
    if (includeArchived.present) {
      map['include_archived'] = Variable<bool>(includeArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedFiltersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('query: $query, ')
          ..write('species: $species, ')
          ..write('sortKey: $sortKey, ')
          ..write('onlyOverdue: $onlyOverdue, ')
          ..write('includeArchived: $includeArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PhotoEntriesTable extends PhotoEntries
    with TableInfo<$PhotoEntriesTable, PhotoEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhotoEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    false,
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
  static const VerificationMeta _captionMeta = const VerificationMeta(
    'caption',
  );
  @override
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
    'caption',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _milestoneMeta = const VerificationMeta(
    'milestone',
  );
  @override
  late final GeneratedColumn<String> milestone = GeneratedColumn<String>(
    'milestone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    photoPath,
    takenAt,
    caption,
    milestone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photo_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhotoEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    } else if (isInserting) {
      context.missing(_photoPathMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
      );
    }
    if (data.containsKey('milestone')) {
      context.handle(
        _milestoneMeta,
        milestone.isAcceptableOrUnknown(data['milestone']!, _milestoneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PhotoEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhotoEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      )!,
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}taken_at'],
      )!,
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      ),
      milestone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}milestone'],
      ),
    );
  }

  @override
  $PhotoEntriesTable createAlias(String alias) {
    return $PhotoEntriesTable(attachedDatabase, alias);
  }
}

class PhotoEntry extends DataClass implements Insertable<PhotoEntry> {
  final int id;
  final int petId;
  final String photoPath;
  final DateTime takenAt;
  final String? caption;
  final String? milestone;
  const PhotoEntry({
    required this.id,
    required this.petId,
    required this.photoPath,
    required this.takenAt,
    this.caption,
    this.milestone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['photo_path'] = Variable<String>(photoPath);
    map['taken_at'] = Variable<DateTime>(takenAt);
    if (!nullToAbsent || caption != null) {
      map['caption'] = Variable<String>(caption);
    }
    if (!nullToAbsent || milestone != null) {
      map['milestone'] = Variable<String>(milestone);
    }
    return map;
  }

  PhotoEntriesCompanion toCompanion(bool nullToAbsent) {
    return PhotoEntriesCompanion(
      id: Value(id),
      petId: Value(petId),
      photoPath: Value(photoPath),
      takenAt: Value(takenAt),
      caption: caption == null && nullToAbsent
          ? const Value.absent()
          : Value(caption),
      milestone: milestone == null && nullToAbsent
          ? const Value.absent()
          : Value(milestone),
    );
  }

  factory PhotoEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhotoEntry(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      photoPath: serializer.fromJson<String>(json['photoPath']),
      takenAt: serializer.fromJson<DateTime>(json['takenAt']),
      caption: serializer.fromJson<String?>(json['caption']),
      milestone: serializer.fromJson<String?>(json['milestone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'photoPath': serializer.toJson<String>(photoPath),
      'takenAt': serializer.toJson<DateTime>(takenAt),
      'caption': serializer.toJson<String?>(caption),
      'milestone': serializer.toJson<String?>(milestone),
    };
  }

  PhotoEntry copyWith({
    int? id,
    int? petId,
    String? photoPath,
    DateTime? takenAt,
    Value<String?> caption = const Value.absent(),
    Value<String?> milestone = const Value.absent(),
  }) => PhotoEntry(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    photoPath: photoPath ?? this.photoPath,
    takenAt: takenAt ?? this.takenAt,
    caption: caption.present ? caption.value : this.caption,
    milestone: milestone.present ? milestone.value : this.milestone,
  );
  PhotoEntry copyWithCompanion(PhotoEntriesCompanion data) {
    return PhotoEntry(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      caption: data.caption.present ? data.caption.value : this.caption,
      milestone: data.milestone.present ? data.milestone.value : this.milestone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhotoEntry(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('photoPath: $photoPath, ')
          ..write('takenAt: $takenAt, ')
          ..write('caption: $caption, ')
          ..write('milestone: $milestone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, petId, photoPath, takenAt, caption, milestone);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhotoEntry &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.photoPath == this.photoPath &&
          other.takenAt == this.takenAt &&
          other.caption == this.caption &&
          other.milestone == this.milestone);
}

class PhotoEntriesCompanion extends UpdateCompanion<PhotoEntry> {
  final Value<int> id;
  final Value<int> petId;
  final Value<String> photoPath;
  final Value<DateTime> takenAt;
  final Value<String?> caption;
  final Value<String?> milestone;
  const PhotoEntriesCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.caption = const Value.absent(),
    this.milestone = const Value.absent(),
  });
  PhotoEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required String photoPath,
    required DateTime takenAt,
    this.caption = const Value.absent(),
    this.milestone = const Value.absent(),
  }) : petId = Value(petId),
       photoPath = Value(photoPath),
       takenAt = Value(takenAt);
  static Insertable<PhotoEntry> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<String>? photoPath,
    Expression<DateTime>? takenAt,
    Expression<String>? caption,
    Expression<String>? milestone,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (photoPath != null) 'photo_path': photoPath,
      if (takenAt != null) 'taken_at': takenAt,
      if (caption != null) 'caption': caption,
      if (milestone != null) 'milestone': milestone,
    });
  }

  PhotoEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<String>? photoPath,
    Value<DateTime>? takenAt,
    Value<String?>? caption,
    Value<String?>? milestone,
  }) {
    return PhotoEntriesCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      photoPath: photoPath ?? this.photoPath,
      takenAt: takenAt ?? this.takenAt,
      caption: caption ?? this.caption,
      milestone: milestone ?? this.milestone,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (milestone.present) {
      map['milestone'] = Variable<String>(milestone.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhotoEntriesCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('photoPath: $photoPath, ')
          ..write('takenAt: $takenAt, ')
          ..write('caption: $caption, ')
          ..write('milestone: $milestone')
          ..write(')'))
        .toString();
  }
}

class $WeightGoalsTable extends WeightGoals
    with TableInfo<$WeightGoalsTable, WeightGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightGoalsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _targetWeightKgMeta = const VerificationMeta(
    'targetWeightKg',
  );
  @override
  late final GeneratedColumn<double> targetWeightKg = GeneratedColumn<double>(
    'target_weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<DateTime> targetDate = GeneratedColumn<DateTime>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startWeightKgMeta = const VerificationMeta(
    'startWeightKg',
  );
  @override
  late final GeneratedColumn<double> startWeightKg = GeneratedColumn<double>(
    'start_weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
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
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    targetWeightKg,
    targetDate,
    startWeightKg,
    createdAt,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeightGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('target_weight_kg')) {
      context.handle(
        _targetWeightKgMeta,
        targetWeightKg.isAcceptableOrUnknown(
          data['target_weight_kg']!,
          _targetWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetWeightKgMeta);
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('start_weight_kg')) {
      context.handle(
        _startWeightKgMeta,
        startWeightKg.isAcceptableOrUnknown(
          data['start_weight_kg']!,
          _startWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startWeightKgMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      targetWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_weight_kg'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}target_date'],
      ),
      startWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_weight_kg'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $WeightGoalsTable createAlias(String alias) {
    return $WeightGoalsTable(attachedDatabase, alias);
  }
}

class WeightGoal extends DataClass implements Insertable<WeightGoal> {
  final int id;
  final int petId;
  final double targetWeightKg;
  final DateTime? targetDate;
  final double startWeightKg;
  final DateTime createdAt;
  final bool isActive;
  const WeightGoal({
    required this.id,
    required this.petId,
    required this.targetWeightKg,
    this.targetDate,
    required this.startWeightKg,
    required this.createdAt,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['target_weight_kg'] = Variable<double>(targetWeightKg);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<DateTime>(targetDate);
    }
    map['start_weight_kg'] = Variable<double>(startWeightKg);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  WeightGoalsCompanion toCompanion(bool nullToAbsent) {
    return WeightGoalsCompanion(
      id: Value(id),
      petId: Value(petId),
      targetWeightKg: Value(targetWeightKg),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      startWeightKg: Value(startWeightKg),
      createdAt: Value(createdAt),
      isActive: Value(isActive),
    );
  }

  factory WeightGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightGoal(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      targetWeightKg: serializer.fromJson<double>(json['targetWeightKg']),
      targetDate: serializer.fromJson<DateTime?>(json['targetDate']),
      startWeightKg: serializer.fromJson<double>(json['startWeightKg']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'targetWeightKg': serializer.toJson<double>(targetWeightKg),
      'targetDate': serializer.toJson<DateTime?>(targetDate),
      'startWeightKg': serializer.toJson<double>(startWeightKg),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  WeightGoal copyWith({
    int? id,
    int? petId,
    double? targetWeightKg,
    Value<DateTime?> targetDate = const Value.absent(),
    double? startWeightKg,
    DateTime? createdAt,
    bool? isActive,
  }) => WeightGoal(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    targetWeightKg: targetWeightKg ?? this.targetWeightKg,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    startWeightKg: startWeightKg ?? this.startWeightKg,
    createdAt: createdAt ?? this.createdAt,
    isActive: isActive ?? this.isActive,
  );
  WeightGoal copyWithCompanion(WeightGoalsCompanion data) {
    return WeightGoal(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      targetWeightKg: data.targetWeightKg.present
          ? data.targetWeightKg.value
          : this.targetWeightKg,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      startWeightKg: data.startWeightKg.present
          ? data.startWeightKg.value
          : this.startWeightKg,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightGoal(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('targetDate: $targetDate, ')
          ..write('startWeightKg: $startWeightKg, ')
          ..write('createdAt: $createdAt, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    targetWeightKg,
    targetDate,
    startWeightKg,
    createdAt,
    isActive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightGoal &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.targetWeightKg == this.targetWeightKg &&
          other.targetDate == this.targetDate &&
          other.startWeightKg == this.startWeightKg &&
          other.createdAt == this.createdAt &&
          other.isActive == this.isActive);
}

class WeightGoalsCompanion extends UpdateCompanion<WeightGoal> {
  final Value<int> id;
  final Value<int> petId;
  final Value<double> targetWeightKg;
  final Value<DateTime?> targetDate;
  final Value<double> startWeightKg;
  final Value<DateTime> createdAt;
  final Value<bool> isActive;
  const WeightGoalsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.startWeightKg = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isActive = const Value.absent(),
  });
  WeightGoalsCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required double targetWeightKg,
    this.targetDate = const Value.absent(),
    required double startWeightKg,
    required DateTime createdAt,
    this.isActive = const Value.absent(),
  }) : petId = Value(petId),
       targetWeightKg = Value(targetWeightKg),
       startWeightKg = Value(startWeightKg),
       createdAt = Value(createdAt);
  static Insertable<WeightGoal> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<double>? targetWeightKg,
    Expression<DateTime>? targetDate,
    Expression<double>? startWeightKg,
    Expression<DateTime>? createdAt,
    Expression<bool>? isActive,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (targetWeightKg != null) 'target_weight_kg': targetWeightKg,
      if (targetDate != null) 'target_date': targetDate,
      if (startWeightKg != null) 'start_weight_kg': startWeightKg,
      if (createdAt != null) 'created_at': createdAt,
      if (isActive != null) 'is_active': isActive,
    });
  }

  WeightGoalsCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<double>? targetWeightKg,
    Value<DateTime?>? targetDate,
    Value<double>? startWeightKg,
    Value<DateTime>? createdAt,
    Value<bool>? isActive,
  }) {
    return WeightGoalsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      targetDate: targetDate ?? this.targetDate,
      startWeightKg: startWeightKg ?? this.startWeightKg,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (targetWeightKg.present) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<DateTime>(targetDate.value);
    }
    if (startWeightKg.present) {
      map['start_weight_kg'] = Variable<double>(startWeightKg.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightGoalsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('targetDate: $targetDate, ')
          ..write('startWeightKg: $startWeightKg, ')
          ..write('createdAt: $createdAt, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }
}

class $BodyConditionEntriesTable extends BodyConditionEntries
    with TableInfo<$BodyConditionEntriesTable, BodyConditionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyConditionEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [id, petId, recordedAt, score, notes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_condition_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyConditionEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BodyConditionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyConditionEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $BodyConditionEntriesTable createAlias(String alias) {
    return $BodyConditionEntriesTable(attachedDatabase, alias);
  }
}

class BodyConditionEntry extends DataClass
    implements Insertable<BodyConditionEntry> {
  final int id;
  final int petId;
  final DateTime recordedAt;
  final int score;
  final String? notes;
  const BodyConditionEntry({
    required this.id,
    required this.petId,
    required this.recordedAt,
    required this.score,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['score'] = Variable<int>(score);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  BodyConditionEntriesCompanion toCompanion(bool nullToAbsent) {
    return BodyConditionEntriesCompanion(
      id: Value(id),
      petId: Value(petId),
      recordedAt: Value(recordedAt),
      score: Value(score),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory BodyConditionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyConditionEntry(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      score: serializer.fromJson<int>(json['score']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'score': serializer.toJson<int>(score),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  BodyConditionEntry copyWith({
    int? id,
    int? petId,
    DateTime? recordedAt,
    int? score,
    Value<String?> notes = const Value.absent(),
  }) => BodyConditionEntry(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    recordedAt: recordedAt ?? this.recordedAt,
    score: score ?? this.score,
    notes: notes.present ? notes.value : this.notes,
  );
  BodyConditionEntry copyWithCompanion(BodyConditionEntriesCompanion data) {
    return BodyConditionEntry(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      score: data.score.present ? data.score.value : this.score,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyConditionEntry(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('score: $score, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, petId, recordedAt, score, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyConditionEntry &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.recordedAt == this.recordedAt &&
          other.score == this.score &&
          other.notes == this.notes);
}

class BodyConditionEntriesCompanion
    extends UpdateCompanion<BodyConditionEntry> {
  final Value<int> id;
  final Value<int> petId;
  final Value<DateTime> recordedAt;
  final Value<int> score;
  final Value<String?> notes;
  const BodyConditionEntriesCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.score = const Value.absent(),
    this.notes = const Value.absent(),
  });
  BodyConditionEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required DateTime recordedAt,
    required int score,
    this.notes = const Value.absent(),
  }) : petId = Value(petId),
       recordedAt = Value(recordedAt),
       score = Value(score);
  static Insertable<BodyConditionEntry> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<DateTime>? recordedAt,
    Expression<int>? score,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (score != null) 'score': score,
      if (notes != null) 'notes': notes,
    });
  }

  BodyConditionEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<DateTime>? recordedAt,
    Value<int>? score,
    Value<String?>? notes,
  }) {
    return BodyConditionEntriesCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      recordedAt: recordedAt ?? this.recordedAt,
      score: score ?? this.score,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyConditionEntriesCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('score: $score, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

abstract class _$PawLogDatabase extends GeneratedDatabase {
  _$PawLogDatabase(QueryExecutor e) : super(e);
  $PawLogDatabaseManager get managers => $PawLogDatabaseManager(this);
  late final $PetsTable pets = $PetsTable(this);
  late final $CareSchedulesTable careSchedules = $CareSchedulesTable(this);
  late final $CareLogsTable careLogs = $CareLogsTable(this);
  late final $WeightEntriesTable weightEntries = $WeightEntriesTable(this);
  late final $VetRecordsTable vetRecords = $VetRecordsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $MedicationPlansTable medicationPlans = $MedicationPlansTable(
    this,
  );
  late final $MedicationDosesTable medicationDoses = $MedicationDosesTable(
    this,
  );
  late final $FeedingPlansTable feedingPlans = $FeedingPlansTable(this);
  late final $MealLogsTable mealLogs = $MealLogsTable(this);
  late final $WalkGoalsTable walkGoals = $WalkGoalsTable(this);
  late final $WalkLogsTable walkLogs = $WalkLogsTable(this);
  late final $GroomingPlansTable groomingPlans = $GroomingPlansTable(this);
  late final $GroomingLogsTable groomingLogs = $GroomingLogsTable(this);
  late final $VetAppointmentsTable vetAppointments = $VetAppointmentsTable(
    this,
  );
  late final $CostEntriesTable costEntries = $CostEntriesTable(this);
  late final $SymptomEntriesTable symptomEntries = $SymptomEntriesTable(this);
  late final $TrainingGoalsTable trainingGoals = $TrainingGoalsTable(this);
  late final $TrainingEntriesTable trainingEntries = $TrainingEntriesTable(
    this,
  );
  late final $PetDocumentsTable petDocuments = $PetDocumentsTable(this);
  late final $SavedFiltersTable savedFilters = $SavedFiltersTable(this);
  late final $PhotoEntriesTable photoEntries = $PhotoEntriesTable(this);
  late final $WeightGoalsTable weightGoals = $WeightGoalsTable(this);
  late final $BodyConditionEntriesTable bodyConditionEntries =
      $BodyConditionEntriesTable(this);
  late final Index idxPetsArchived = Index(
    'idx_pets_archived',
    'CREATE INDEX idx_pets_archived ON pets (is_archived)',
  );
  late final Index idxPetsSpecies = Index(
    'idx_pets_species',
    'CREATE INDEX idx_pets_species ON pets (species)',
  );
  late final Index idxPetsName = Index(
    'idx_pets_name',
    'CREATE INDEX idx_pets_name ON pets (name)',
  );
  late final Index idxSchedulesPetId = Index(
    'idx_schedules_pet_id',
    'CREATE INDEX idx_schedules_pet_id ON care_schedules (pet_id)',
  );
  late final Index idxSchedulesNextDue = Index(
    'idx_schedules_next_due',
    'CREATE INDEX idx_schedules_next_due ON care_schedules (next_due_at)',
  );
  late final Index idxSchedulesCareType = Index(
    'idx_schedules_care_type',
    'CREATE INDEX idx_schedules_care_type ON care_schedules (care_type)',
  );
  late final Index idxLogsPetId = Index(
    'idx_logs_pet_id',
    'CREATE INDEX idx_logs_pet_id ON care_logs (pet_id)',
  );
  late final Index idxLogsScheduleId = Index(
    'idx_logs_schedule_id',
    'CREATE INDEX idx_logs_schedule_id ON care_logs (schedule_id)',
  );
  late final Index idxLogsPerformedAt = Index(
    'idx_logs_performed_at',
    'CREATE INDEX idx_logs_performed_at ON care_logs (performed_at)',
  );
  late final Index idxLogsCareType = Index(
    'idx_logs_care_type',
    'CREATE INDEX idx_logs_care_type ON care_logs (care_type)',
  );
  late final Index idxWeightsPetId = Index(
    'idx_weights_pet_id',
    'CREATE INDEX idx_weights_pet_id ON weight_entries (pet_id)',
  );
  late final Index idxWeightsRecordedAt = Index(
    'idx_weights_recorded_at',
    'CREATE INDEX idx_weights_recorded_at ON weight_entries (recorded_at)',
  );
  late final Index idxVetRecordsPetId = Index(
    'idx_vet_records_pet_id',
    'CREATE INDEX idx_vet_records_pet_id ON vet_records (pet_id)',
  );
  late final Index idxVetRecordsDate = Index(
    'idx_vet_records_date',
    'CREATE INDEX idx_vet_records_date ON vet_records (date)',
  );
  late final Index idxVetRecordsNextDue = Index(
    'idx_vet_records_next_due',
    'CREATE INDEX idx_vet_records_next_due ON vet_records (next_due_date)',
  );
  late final Index idxMedPlansPetId = Index(
    'idx_med_plans_pet_id',
    'CREATE INDEX idx_med_plans_pet_id ON medication_plans (pet_id)',
  );
  late final Index idxMedDosesPetId = Index(
    'idx_med_doses_pet_id',
    'CREATE INDEX idx_med_doses_pet_id ON medication_doses (pet_id)',
  );
  late final Index idxMedDosesPlanId = Index(
    'idx_med_doses_plan_id',
    'CREATE INDEX idx_med_doses_plan_id ON medication_doses (plan_id)',
  );
  late final Index idxMedDosesGivenAt = Index(
    'idx_med_doses_given_at',
    'CREATE INDEX idx_med_doses_given_at ON medication_doses (given_at)',
  );
  late final Index idxFeedingPlansPetId = Index(
    'idx_feeding_plans_pet_id',
    'CREATE INDEX idx_feeding_plans_pet_id ON feeding_plans (pet_id)',
  );
  late final Index idxMealLogsPetId = Index(
    'idx_meal_logs_pet_id',
    'CREATE INDEX idx_meal_logs_pet_id ON meal_logs (pet_id)',
  );
  late final Index idxMealLogsFedAt = Index(
    'idx_meal_logs_fed_at',
    'CREATE INDEX idx_meal_logs_fed_at ON meal_logs (fed_at)',
  );
  late final Index idxWalkGoalsPetId = Index(
    'idx_walk_goals_pet_id',
    'CREATE INDEX idx_walk_goals_pet_id ON walk_goals (pet_id)',
  );
  late final Index idxWalkLogsPetId = Index(
    'idx_walk_logs_pet_id',
    'CREATE INDEX idx_walk_logs_pet_id ON walk_logs (pet_id)',
  );
  late final Index idxWalkLogsStartedAt = Index(
    'idx_walk_logs_started_at',
    'CREATE INDEX idx_walk_logs_started_at ON walk_logs (started_at)',
  );
  late final Index idxGroomingPlansPetId = Index(
    'idx_grooming_plans_pet_id',
    'CREATE INDEX idx_grooming_plans_pet_id ON grooming_plans (pet_id)',
  );
  late final Index idxGroomingLogsPetId = Index(
    'idx_grooming_logs_pet_id',
    'CREATE INDEX idx_grooming_logs_pet_id ON grooming_logs (pet_id)',
  );
  late final Index idxGroomingLogsGroomedAt = Index(
    'idx_grooming_logs_groomed_at',
    'CREATE INDEX idx_grooming_logs_groomed_at ON grooming_logs (groomed_at)',
  );
  late final Index idxVetAppointmentsPetId = Index(
    'idx_vet_appointments_pet_id',
    'CREATE INDEX idx_vet_appointments_pet_id ON vet_appointments (pet_id)',
  );
  late final Index idxVetAppointmentsScheduledAt = Index(
    'idx_vet_appointments_scheduled_at',
    'CREATE INDEX idx_vet_appointments_scheduled_at ON vet_appointments (scheduled_at)',
  );
  late final Index idxCostEntriesPetId = Index(
    'idx_cost_entries_pet_id',
    'CREATE INDEX idx_cost_entries_pet_id ON cost_entries (pet_id)',
  );
  late final Index idxCostEntriesSpentAt = Index(
    'idx_cost_entries_spent_at',
    'CREATE INDEX idx_cost_entries_spent_at ON cost_entries (spent_at)',
  );
  late final Index idxSymptomEntriesPetId = Index(
    'idx_symptom_entries_pet_id',
    'CREATE INDEX idx_symptom_entries_pet_id ON symptom_entries (pet_id)',
  );
  late final Index idxSymptomEntriesObservedAt = Index(
    'idx_symptom_entries_observed_at',
    'CREATE INDEX idx_symptom_entries_observed_at ON symptom_entries (observed_at)',
  );
  late final Index idxTrainingGoalsPetId = Index(
    'idx_training_goals_pet_id',
    'CREATE INDEX idx_training_goals_pet_id ON training_goals (pet_id)',
  );
  late final Index idxTrainingEntriesPetId = Index(
    'idx_training_entries_pet_id',
    'CREATE INDEX idx_training_entries_pet_id ON training_entries (pet_id)',
  );
  late final Index idxTrainingEntriesTrainedAt = Index(
    'idx_training_entries_trained_at',
    'CREATE INDEX idx_training_entries_trained_at ON training_entries (trained_at)',
  );
  late final Index idxPetDocumentsPetId = Index(
    'idx_pet_documents_pet_id',
    'CREATE INDEX idx_pet_documents_pet_id ON pet_documents (pet_id)',
  );
  late final Index idxPetDocumentsExpiresAt = Index(
    'idx_pet_documents_expires_at',
    'CREATE INDEX idx_pet_documents_expires_at ON pet_documents (expires_at)',
  );
  late final Index idxPhotoEntriesPetId = Index(
    'idx_photo_entries_pet_id',
    'CREATE INDEX idx_photo_entries_pet_id ON photo_entries (pet_id)',
  );
  late final Index idxPhotoEntriesTakenAt = Index(
    'idx_photo_entries_taken_at',
    'CREATE INDEX idx_photo_entries_taken_at ON photo_entries (taken_at)',
  );
  late final Index idxWeightGoalsPetId = Index(
    'idx_weight_goals_pet_id',
    'CREATE INDEX idx_weight_goals_pet_id ON weight_goals (pet_id)',
  );
  late final Index idxBcsEntriesPetId = Index(
    'idx_bcs_entries_pet_id',
    'CREATE INDEX idx_bcs_entries_pet_id ON body_condition_entries (pet_id)',
  );
  late final Index idxBcsEntriesRecordedAt = Index(
    'idx_bcs_entries_recorded_at',
    'CREATE INDEX idx_bcs_entries_recorded_at ON body_condition_entries (recorded_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    pets,
    careSchedules,
    careLogs,
    weightEntries,
    vetRecords,
    appSettings,
    medicationPlans,
    medicationDoses,
    feedingPlans,
    mealLogs,
    walkGoals,
    walkLogs,
    groomingPlans,
    groomingLogs,
    vetAppointments,
    costEntries,
    symptomEntries,
    trainingGoals,
    trainingEntries,
    petDocuments,
    savedFilters,
    photoEntries,
    weightGoals,
    bodyConditionEntries,
    idxPetsArchived,
    idxPetsSpecies,
    idxPetsName,
    idxSchedulesPetId,
    idxSchedulesNextDue,
    idxSchedulesCareType,
    idxLogsPetId,
    idxLogsScheduleId,
    idxLogsPerformedAt,
    idxLogsCareType,
    idxWeightsPetId,
    idxWeightsRecordedAt,
    idxVetRecordsPetId,
    idxVetRecordsDate,
    idxVetRecordsNextDue,
    idxMedPlansPetId,
    idxMedDosesPetId,
    idxMedDosesPlanId,
    idxMedDosesGivenAt,
    idxFeedingPlansPetId,
    idxMealLogsPetId,
    idxMealLogsFedAt,
    idxWalkGoalsPetId,
    idxWalkLogsPetId,
    idxWalkLogsStartedAt,
    idxGroomingPlansPetId,
    idxGroomingLogsPetId,
    idxGroomingLogsGroomedAt,
    idxVetAppointmentsPetId,
    idxVetAppointmentsScheduledAt,
    idxCostEntriesPetId,
    idxCostEntriesSpentAt,
    idxSymptomEntriesPetId,
    idxSymptomEntriesObservedAt,
    idxTrainingGoalsPetId,
    idxTrainingEntriesPetId,
    idxTrainingEntriesTrainedAt,
    idxPetDocumentsPetId,
    idxPetDocumentsExpiresAt,
    idxPhotoEntriesPetId,
    idxPhotoEntriesTakenAt,
    idxWeightGoalsPetId,
    idxBcsEntriesPetId,
    idxBcsEntriesRecordedAt,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('care_schedules', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('care_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'care_schedules',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('care_logs', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('weight_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('vet_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medication_plans', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medication_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medication_doses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medication_doses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('feeding_plans', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('meal_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('walk_goals', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('walk_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('grooming_plans', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('grooming_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('vet_appointments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cost_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('symptom_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('training_goals', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('training_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pet_documents', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('photo_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('weight_goals', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('body_condition_entries', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$PetsTableCreateCompanionBuilder = PetsCompanion Function({
  Value<int> id,
  required String name,
  required String species,
  Value<String?> breed,
  Value<String> sex,
  Value<DateTime?> dateOfBirth,
  Value<double?> weightKg,
  Value<double?> targetWeightKg,
  Value<String?> microchip,
  Value<String?> photoPath,
  Value<String?> notes,
  Value<bool> isArchived,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $$PetsTableUpdateCompanionBuilder = PetsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> species,
  Value<String?> breed,
  Value<String> sex,
  Value<DateTime?> dateOfBirth,
  Value<double?> weightKg,
  Value<double?> targetWeightKg,
  Value<String?> microchip,
  Value<String?> photoPath,
  Value<String?> notes,
  Value<bool> isArchived,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$PetsTableReferences
    extends BaseReferences<_$PawLogDatabase, $PetsTable, Pet> {
  $$PetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CareSchedulesTable, List<CareSchedule>>
  _careSchedulesRefsTable(_$PawLogDatabase db) => MultiTypedResultKey.fromTable(
    db.careSchedules,
    aliasName: 'pets__id__care_schedules__pet_id',
  );

  $$CareSchedulesTableProcessedTableManager get careSchedulesRefs {
    final manager = $$CareSchedulesTableTableManager(
      $_db,
      $_db.careSchedules,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_careSchedulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CareLogsTable, List<CareLog>> _careLogsRefsTable(
    _$PawLogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.careLogs,
    aliasName: 'pets__id__care_logs__pet_id',
  );

  $$CareLogsTableProcessedTableManager get careLogsRefs {
    final manager = $$CareLogsTableTableManager(
      $_db,
      $_db.careLogs,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_careLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WeightEntriesTable, List<WeightEntry>>
  _weightEntriesRefsTable(_$PawLogDatabase db) => MultiTypedResultKey.fromTable(
    db.weightEntries,
    aliasName: 'pets__id__weight_entries__pet_id',
  );

  $$WeightEntriesTableProcessedTableManager get weightEntriesRefs {
    final manager = $$WeightEntriesTableTableManager(
      $_db,
      $_db.weightEntries,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_weightEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VetRecordsTable, List<VetRecord>>
  _vetRecordsRefsTable(_$PawLogDatabase db) => MultiTypedResultKey.fromTable(
    db.vetRecords,
    aliasName: 'pets__id__vet_records__pet_id',
  );

  $$VetRecordsTableProcessedTableManager get vetRecordsRefs {
    final manager = $$VetRecordsTableTableManager(
      $_db,
      $_db.vetRecords,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_vetRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MedicationPlansTable, List<MedicationPlan>>
  _medicationPlansRefsTable(_$PawLogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicationPlans,
        aliasName: 'pets__id__medication_plans__pet_id',
      );

  $$MedicationPlansTableProcessedTableManager get medicationPlansRefs {
    final manager = $$MedicationPlansTableTableManager(
      $_db,
      $_db.medicationPlans,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicationPlansRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MedicationDosesTable, List<MedicationDose>>
  _medicationDosesRefsTable(_$PawLogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicationDoses,
        aliasName: 'pets__id__medication_doses__pet_id',
      );

  $$MedicationDosesTableProcessedTableManager get medicationDosesRefs {
    final manager = $$MedicationDosesTableTableManager(
      $_db,
      $_db.medicationDoses,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicationDosesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FeedingPlansTable, List<FeedingPlan>>
  _feedingPlansRefsTable(_$PawLogDatabase db) => MultiTypedResultKey.fromTable(
    db.feedingPlans,
    aliasName: 'pets__id__feeding_plans__pet_id',
  );

  $$FeedingPlansTableProcessedTableManager get feedingPlansRefs {
    final manager = $$FeedingPlansTableTableManager(
      $_db,
      $_db.feedingPlans,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_feedingPlansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MealLogsTable, List<MealLog>> _mealLogsRefsTable(
    _$PawLogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.mealLogs,
    aliasName: 'pets__id__meal_logs__pet_id',
  );

  $$MealLogsTableProcessedTableManager get mealLogsRefs {
    final manager = $$MealLogsTableTableManager(
      $_db,
      $_db.mealLogs,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mealLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WalkGoalsTable, List<WalkGoal>>
  _walkGoalsRefsTable(_$PawLogDatabase db) => MultiTypedResultKey.fromTable(
    db.walkGoals,
    aliasName: 'pets__id__walk_goals__pet_id',
  );

  $$WalkGoalsTableProcessedTableManager get walkGoalsRefs {
    final manager = $$WalkGoalsTableTableManager(
      $_db,
      $_db.walkGoals,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_walkGoalsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WalkLogsTable, List<WalkLog>> _walkLogsRefsTable(
    _$PawLogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.walkLogs,
    aliasName: 'pets__id__walk_logs__pet_id',
  );

  $$WalkLogsTableProcessedTableManager get walkLogsRefs {
    final manager = $$WalkLogsTableTableManager(
      $_db,
      $_db.walkLogs,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_walkLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GroomingPlansTable, List<GroomingPlan>>
  _groomingPlansRefsTable(_$PawLogDatabase db) => MultiTypedResultKey.fromTable(
    db.groomingPlans,
    aliasName: 'pets__id__grooming_plans__pet_id',
  );

  $$GroomingPlansTableProcessedTableManager get groomingPlansRefs {
    final manager = $$GroomingPlansTableTableManager(
      $_db,
      $_db.groomingPlans,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_groomingPlansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GroomingLogsTable, List<GroomingLog>>
  _groomingLogsRefsTable(_$PawLogDatabase db) => MultiTypedResultKey.fromTable(
    db.groomingLogs,
    aliasName: 'pets__id__grooming_logs__pet_id',
  );

  $$GroomingLogsTableProcessedTableManager get groomingLogsRefs {
    final manager = $$GroomingLogsTableTableManager(
      $_db,
      $_db.groomingLogs,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_groomingLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VetAppointmentsTable, List<VetAppointment>>
  _vetAppointmentsRefsTable(_$PawLogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.vetAppointments,
        aliasName: 'pets__id__vet_appointments__pet_id',
      );

  $$VetAppointmentsTableProcessedTableManager get vetAppointmentsRefs {
    final manager = $$VetAppointmentsTableTableManager(
      $_db,
      $_db.vetAppointments,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _vetAppointmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CostEntriesTable, List<CostEntry>>
  _costEntriesRefsTable(_$PawLogDatabase db) => MultiTypedResultKey.fromTable(
    db.costEntries,
    aliasName: 'pets__id__cost_entries__pet_id',
  );

  $$CostEntriesTableProcessedTableManager get costEntriesRefs {
    final manager = $$CostEntriesTableTableManager(
      $_db,
      $_db.costEntries,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_costEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SymptomEntriesTable, List<SymptomEntry>>
  _symptomEntriesRefsTable(_$PawLogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.symptomEntries,
        aliasName: 'pets__id__symptom_entries__pet_id',
      );

  $$SymptomEntriesTableProcessedTableManager get symptomEntriesRefs {
    final manager = $$SymptomEntriesTableTableManager(
      $_db,
      $_db.symptomEntries,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_symptomEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrainingGoalsTable, List<TrainingGoal>>
  _trainingGoalsRefsTable(_$PawLogDatabase db) => MultiTypedResultKey.fromTable(
    db.trainingGoals,
    aliasName: 'pets__id__training_goals__pet_id',
  );

  $$TrainingGoalsTableProcessedTableManager get trainingGoalsRefs {
    final manager = $$TrainingGoalsTableTableManager(
      $_db,
      $_db.trainingGoals,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_trainingGoalsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrainingEntriesTable, List<TrainingEntry>>
  _trainingEntriesRefsTable(_$PawLogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.trainingEntries,
        aliasName: 'pets__id__training_entries__pet_id',
      );

  $$TrainingEntriesTableProcessedTableManager get trainingEntriesRefs {
    final manager = $$TrainingEntriesTableTableManager(
      $_db,
      $_db.trainingEntries,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _trainingEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PetDocumentsTable, List<PetDocument>>
  _petDocumentsRefsTable(_$PawLogDatabase db) => MultiTypedResultKey.fromTable(
    db.petDocuments,
    aliasName: 'pets__id__pet_documents__pet_id',
  );

  $$PetDocumentsTableProcessedTableManager get petDocumentsRefs {
    final manager = $$PetDocumentsTableTableManager(
      $_db,
      $_db.petDocuments,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_petDocumentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PhotoEntriesTable, List<PhotoEntry>>
  _photoEntriesRefsTable(_$PawLogDatabase db) => MultiTypedResultKey.fromTable(
    db.photoEntries,
    aliasName: 'pets__id__photo_entries__pet_id',
  );

  $$PhotoEntriesTableProcessedTableManager get photoEntriesRefs {
    final manager = $$PhotoEntriesTableTableManager(
      $_db,
      $_db.photoEntries,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_photoEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WeightGoalsTable, List<WeightGoal>>
  _weightGoalsRefsTable(_$PawLogDatabase db) => MultiTypedResultKey.fromTable(
    db.weightGoals,
    aliasName: 'pets__id__weight_goals__pet_id',
  );

  $$WeightGoalsTableProcessedTableManager get weightGoalsRefs {
    final manager = $$WeightGoalsTableTableManager(
      $_db,
      $_db.weightGoals,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_weightGoalsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $BodyConditionEntriesTable,
    List<BodyConditionEntry>
  >
  _bodyConditionEntriesRefsTable(_$PawLogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.bodyConditionEntries,
        aliasName: 'pets__id__body_condition_entries__pet_id',
      );

  $$BodyConditionEntriesTableProcessedTableManager
  get bodyConditionEntriesRefs {
    final manager = $$BodyConditionEntriesTableTableManager(
      $_db,
      $_db.bodyConditionEntries,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bodyConditionEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PetsTableFilterComposer extends Composer<_$PawLogDatabase, $PetsTable> {
  $$PetsTableFilterComposer({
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

  ColumnFilters<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get breed => $composableBuilder(
    column: $table.breed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get microchip => $composableBuilder(
    column: $table.microchip,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> careSchedulesRefs(
    Expression<bool> Function($$CareSchedulesTableFilterComposer f) f,
  ) {
    final $$CareSchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careSchedules,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareSchedulesTableFilterComposer(
            $db: $db,
            $table: $db.careSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> careLogsRefs(
    Expression<bool> Function($$CareLogsTableFilterComposer f) f,
  ) {
    final $$CareLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careLogs,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareLogsTableFilterComposer(
            $db: $db,
            $table: $db.careLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> weightEntriesRefs(
    Expression<bool> Function($$WeightEntriesTableFilterComposer f) f,
  ) {
    final $$WeightEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.weightEntries,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WeightEntriesTableFilterComposer(
            $db: $db,
            $table: $db.weightEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> vetRecordsRefs(
    Expression<bool> Function($$VetRecordsTableFilterComposer f) f,
  ) {
    final $$VetRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vetRecords,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VetRecordsTableFilterComposer(
            $db: $db,
            $table: $db.vetRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> medicationPlansRefs(
    Expression<bool> Function($$MedicationPlansTableFilterComposer f) f,
  ) {
    final $$MedicationPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationPlans,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationPlansTableFilterComposer(
            $db: $db,
            $table: $db.medicationPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> medicationDosesRefs(
    Expression<bool> Function($$MedicationDosesTableFilterComposer f) f,
  ) {
    final $$MedicationDosesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationDoses,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationDosesTableFilterComposer(
            $db: $db,
            $table: $db.medicationDoses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> feedingPlansRefs(
    Expression<bool> Function($$FeedingPlansTableFilterComposer f) f,
  ) {
    final $$FeedingPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.feedingPlans,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedingPlansTableFilterComposer(
            $db: $db,
            $table: $db.feedingPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mealLogsRefs(
    Expression<bool> Function($$MealLogsTableFilterComposer f) f,
  ) {
    final $$MealLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealLogs,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealLogsTableFilterComposer(
            $db: $db,
            $table: $db.mealLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> walkGoalsRefs(
    Expression<bool> Function($$WalkGoalsTableFilterComposer f) f,
  ) {
    final $$WalkGoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walkGoals,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalkGoalsTableFilterComposer(
            $db: $db,
            $table: $db.walkGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> walkLogsRefs(
    Expression<bool> Function($$WalkLogsTableFilterComposer f) f,
  ) {
    final $$WalkLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walkLogs,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalkLogsTableFilterComposer(
            $db: $db,
            $table: $db.walkLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> groomingPlansRefs(
    Expression<bool> Function($$GroomingPlansTableFilterComposer f) f,
  ) {
    final $$GroomingPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.groomingPlans,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroomingPlansTableFilterComposer(
            $db: $db,
            $table: $db.groomingPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> groomingLogsRefs(
    Expression<bool> Function($$GroomingLogsTableFilterComposer f) f,
  ) {
    final $$GroomingLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.groomingLogs,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroomingLogsTableFilterComposer(
            $db: $db,
            $table: $db.groomingLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> vetAppointmentsRefs(
    Expression<bool> Function($$VetAppointmentsTableFilterComposer f) f,
  ) {
    final $$VetAppointmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vetAppointments,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VetAppointmentsTableFilterComposer(
            $db: $db,
            $table: $db.vetAppointments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> costEntriesRefs(
    Expression<bool> Function($$CostEntriesTableFilterComposer f) f,
  ) {
    final $$CostEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.costEntries,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CostEntriesTableFilterComposer(
            $db: $db,
            $table: $db.costEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> symptomEntriesRefs(
    Expression<bool> Function($$SymptomEntriesTableFilterComposer f) f,
  ) {
    final $$SymptomEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.symptomEntries,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomEntriesTableFilterComposer(
            $db: $db,
            $table: $db.symptomEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trainingGoalsRefs(
    Expression<bool> Function($$TrainingGoalsTableFilterComposer f) f,
  ) {
    final $$TrainingGoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trainingGoals,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingGoalsTableFilterComposer(
            $db: $db,
            $table: $db.trainingGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trainingEntriesRefs(
    Expression<bool> Function($$TrainingEntriesTableFilterComposer f) f,
  ) {
    final $$TrainingEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trainingEntries,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingEntriesTableFilterComposer(
            $db: $db,
            $table: $db.trainingEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> petDocumentsRefs(
    Expression<bool> Function($$PetDocumentsTableFilterComposer f) f,
  ) {
    final $$PetDocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.petDocuments,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetDocumentsTableFilterComposer(
            $db: $db,
            $table: $db.petDocuments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> photoEntriesRefs(
    Expression<bool> Function($$PhotoEntriesTableFilterComposer f) f,
  ) {
    final $$PhotoEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.photoEntries,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotoEntriesTableFilterComposer(
            $db: $db,
            $table: $db.photoEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> weightGoalsRefs(
    Expression<bool> Function($$WeightGoalsTableFilterComposer f) f,
  ) {
    final $$WeightGoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.weightGoals,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WeightGoalsTableFilterComposer(
            $db: $db,
            $table: $db.weightGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bodyConditionEntriesRefs(
    Expression<bool> Function($$BodyConditionEntriesTableFilterComposer f) f,
  ) {
    final $$BodyConditionEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bodyConditionEntries,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BodyConditionEntriesTableFilterComposer(
            $db: $db,
            $table: $db.bodyConditionEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PetsTableOrderingComposer
    extends Composer<_$PawLogDatabase, $PetsTable> {
  $$PetsTableOrderingComposer({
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

  ColumnOrderings<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get breed => $composableBuilder(
    column: $table.breed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get microchip => $composableBuilder(
    column: $table.microchip,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PetsTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $PetsTable> {
  $$PetsTableAnnotationComposer({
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

  GeneratedColumn<String> get species =>
      $composableBuilder(column: $table.species, builder: (column) => column);

  GeneratedColumn<String> get breed =>
      $composableBuilder(column: $table.breed, builder: (column) => column);

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<String> get microchip =>
      $composableBuilder(column: $table.microchip, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> careSchedulesRefs<T extends Object>(
    Expression<T> Function($$CareSchedulesTableAnnotationComposer a) f,
  ) {
    final $$CareSchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careSchedules,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareSchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.careSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> careLogsRefs<T extends Object>(
    Expression<T> Function($$CareLogsTableAnnotationComposer a) f,
  ) {
    final $$CareLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careLogs,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.careLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> weightEntriesRefs<T extends Object>(
    Expression<T> Function($$WeightEntriesTableAnnotationComposer a) f,
  ) {
    final $$WeightEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.weightEntries,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WeightEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.weightEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> vetRecordsRefs<T extends Object>(
    Expression<T> Function($$VetRecordsTableAnnotationComposer a) f,
  ) {
    final $$VetRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vetRecords,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VetRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.vetRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> medicationPlansRefs<T extends Object>(
    Expression<T> Function($$MedicationPlansTableAnnotationComposer a) f,
  ) {
    final $$MedicationPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationPlans,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.medicationPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> medicationDosesRefs<T extends Object>(
    Expression<T> Function($$MedicationDosesTableAnnotationComposer a) f,
  ) {
    final $$MedicationDosesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationDoses,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationDosesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicationDoses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> feedingPlansRefs<T extends Object>(
    Expression<T> Function($$FeedingPlansTableAnnotationComposer a) f,
  ) {
    final $$FeedingPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.feedingPlans,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeedingPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.feedingPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mealLogsRefs<T extends Object>(
    Expression<T> Function($$MealLogsTableAnnotationComposer a) f,
  ) {
    final $$MealLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealLogs,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.mealLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> walkGoalsRefs<T extends Object>(
    Expression<T> Function($$WalkGoalsTableAnnotationComposer a) f,
  ) {
    final $$WalkGoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walkGoals,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalkGoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.walkGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> walkLogsRefs<T extends Object>(
    Expression<T> Function($$WalkLogsTableAnnotationComposer a) f,
  ) {
    final $$WalkLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walkLogs,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalkLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.walkLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> groomingPlansRefs<T extends Object>(
    Expression<T> Function($$GroomingPlansTableAnnotationComposer a) f,
  ) {
    final $$GroomingPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.groomingPlans,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroomingPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.groomingPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> groomingLogsRefs<T extends Object>(
    Expression<T> Function($$GroomingLogsTableAnnotationComposer a) f,
  ) {
    final $$GroomingLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.groomingLogs,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroomingLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.groomingLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> vetAppointmentsRefs<T extends Object>(
    Expression<T> Function($$VetAppointmentsTableAnnotationComposer a) f,
  ) {
    final $$VetAppointmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vetAppointments,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VetAppointmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.vetAppointments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> costEntriesRefs<T extends Object>(
    Expression<T> Function($$CostEntriesTableAnnotationComposer a) f,
  ) {
    final $$CostEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.costEntries,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CostEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.costEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> symptomEntriesRefs<T extends Object>(
    Expression<T> Function($$SymptomEntriesTableAnnotationComposer a) f,
  ) {
    final $$SymptomEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.symptomEntries,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.symptomEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trainingGoalsRefs<T extends Object>(
    Expression<T> Function($$TrainingGoalsTableAnnotationComposer a) f,
  ) {
    final $$TrainingGoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trainingGoals,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingGoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.trainingGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trainingEntriesRefs<T extends Object>(
    Expression<T> Function($$TrainingEntriesTableAnnotationComposer a) f,
  ) {
    final $$TrainingEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trainingEntries,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.trainingEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> petDocumentsRefs<T extends Object>(
    Expression<T> Function($$PetDocumentsTableAnnotationComposer a) f,
  ) {
    final $$PetDocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.petDocuments,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetDocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.petDocuments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> photoEntriesRefs<T extends Object>(
    Expression<T> Function($$PhotoEntriesTableAnnotationComposer a) f,
  ) {
    final $$PhotoEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.photoEntries,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotoEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.photoEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> weightGoalsRefs<T extends Object>(
    Expression<T> Function($$WeightGoalsTableAnnotationComposer a) f,
  ) {
    final $$WeightGoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.weightGoals,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WeightGoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.weightGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bodyConditionEntriesRefs<T extends Object>(
    Expression<T> Function($$BodyConditionEntriesTableAnnotationComposer a) f,
  ) {
    final $$BodyConditionEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bodyConditionEntries,
          getReferencedColumn: (t) => t.petId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BodyConditionEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.bodyConditionEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PetsTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $PetsTable,
          Pet,
          $$PetsTableFilterComposer,
          $$PetsTableOrderingComposer,
          $$PetsTableAnnotationComposer,
          $$PetsTableCreateCompanionBuilder,
          $$PetsTableUpdateCompanionBuilder,
          (Pet, $$PetsTableReferences),
          Pet,
          PrefetchHooks Function({
            bool careSchedulesRefs,
            bool careLogsRefs,
            bool weightEntriesRefs,
            bool vetRecordsRefs,
            bool medicationPlansRefs,
            bool medicationDosesRefs,
            bool feedingPlansRefs,
            bool mealLogsRefs,
            bool walkGoalsRefs,
            bool walkLogsRefs,
            bool groomingPlansRefs,
            bool groomingLogsRefs,
            bool vetAppointmentsRefs,
            bool costEntriesRefs,
            bool symptomEntriesRefs,
            bool trainingGoalsRefs,
            bool trainingEntriesRefs,
            bool petDocumentsRefs,
            bool photoEntriesRefs,
            bool weightGoalsRefs,
            bool bodyConditionEntriesRefs,
          })
        > {
  $$PetsTableTableManager(_$PawLogDatabase db, $PetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> species = const Value.absent(),
                Value<String?> breed = const Value.absent(),
                Value<String> sex = const Value.absent(),
                Value<DateTime?> dateOfBirth = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> targetWeightKg = const Value.absent(),
                Value<String?> microchip = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PetsCompanion(
                id: id,
                name: name,
                species: species,
                breed: breed,
                sex: sex,
                dateOfBirth: dateOfBirth,
                weightKg: weightKg,
                targetWeightKg: targetWeightKg,
                microchip: microchip,
                photoPath: photoPath,
                notes: notes,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String species,
                Value<String?> breed = const Value.absent(),
                Value<String> sex = const Value.absent(),
                Value<DateTime?> dateOfBirth = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> targetWeightKg = const Value.absent(),
                Value<String?> microchip = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => PetsCompanion.insert(
                id: id,
                name: name,
                species: species,
                breed: breed,
                sex: sex,
                dateOfBirth: dateOfBirth,
                weightKg: weightKg,
                targetWeightKg: targetWeightKg,
                microchip: microchip,
                photoPath: photoPath,
                notes: notes,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PetsTable, Pet>(table),
                  $$PetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                careSchedulesRefs = false,
                careLogsRefs = false,
                weightEntriesRefs = false,
                vetRecordsRefs = false,
                medicationPlansRefs = false,
                medicationDosesRefs = false,
                feedingPlansRefs = false,
                mealLogsRefs = false,
                walkGoalsRefs = false,
                walkLogsRefs = false,
                groomingPlansRefs = false,
                groomingLogsRefs = false,
                vetAppointmentsRefs = false,
                costEntriesRefs = false,
                symptomEntriesRefs = false,
                trainingGoalsRefs = false,
                trainingEntriesRefs = false,
                petDocumentsRefs = false,
                photoEntriesRefs = false,
                weightGoalsRefs = false,
                bodyConditionEntriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (careSchedulesRefs) db.careSchedules,
                    if (careLogsRefs) db.careLogs,
                    if (weightEntriesRefs) db.weightEntries,
                    if (vetRecordsRefs) db.vetRecords,
                    if (medicationPlansRefs) db.medicationPlans,
                    if (medicationDosesRefs) db.medicationDoses,
                    if (feedingPlansRefs) db.feedingPlans,
                    if (mealLogsRefs) db.mealLogs,
                    if (walkGoalsRefs) db.walkGoals,
                    if (walkLogsRefs) db.walkLogs,
                    if (groomingPlansRefs) db.groomingPlans,
                    if (groomingLogsRefs) db.groomingLogs,
                    if (vetAppointmentsRefs) db.vetAppointments,
                    if (costEntriesRefs) db.costEntries,
                    if (symptomEntriesRefs) db.symptomEntries,
                    if (trainingGoalsRefs) db.trainingGoals,
                    if (trainingEntriesRefs) db.trainingEntries,
                    if (petDocumentsRefs) db.petDocuments,
                    if (photoEntriesRefs) db.photoEntries,
                    if (weightGoalsRefs) db.weightGoals,
                    if (bodyConditionEntriesRefs) db.bodyConditionEntries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (careSchedulesRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          CareSchedule,
                          $CareSchedulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._careSchedulesRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).careSchedulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (careLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          CareLog,
                          $CareLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._careLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PetsTableReferences(db, table, p0).careLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (weightEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          WeightEntry,
                          $WeightEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._weightEntriesRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).weightEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (vetRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          VetRecord,
                          $VetRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._vetRecordsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).vetRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (medicationPlansRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          MedicationPlan,
                          $MedicationPlansTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._medicationPlansRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).medicationPlansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (medicationDosesRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          MedicationDose,
                          $MedicationDosesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._medicationDosesRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).medicationDosesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (feedingPlansRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          FeedingPlan,
                          $FeedingPlansTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._feedingPlansRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).feedingPlansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (mealLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          MealLog,
                          $MealLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._mealLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PetsTableReferences(db, table, p0).mealLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (walkGoalsRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          WalkGoal,
                          $WalkGoalsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._walkGoalsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).walkGoalsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (walkLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          WalkLog,
                          $WalkLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._walkLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PetsTableReferences(db, table, p0).walkLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (groomingPlansRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          GroomingPlan,
                          $GroomingPlansTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._groomingPlansRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).groomingPlansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (groomingLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          GroomingLog,
                          $GroomingLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._groomingLogsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).groomingLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (vetAppointmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          VetAppointment,
                          $VetAppointmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._vetAppointmentsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).vetAppointmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (costEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          CostEntry,
                          $CostEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._costEntriesRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).costEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (symptomEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          SymptomEntry,
                          $SymptomEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._symptomEntriesRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).symptomEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (trainingGoalsRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          TrainingGoal,
                          $TrainingGoalsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._trainingGoalsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).trainingGoalsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (trainingEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          TrainingEntry,
                          $TrainingEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._trainingEntriesRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).trainingEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (petDocumentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          PetDocument,
                          $PetDocumentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._petDocumentsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).petDocumentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (photoEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          PhotoEntry,
                          $PhotoEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._photoEntriesRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).photoEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (weightGoalsRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          WeightGoal,
                          $WeightGoalsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._weightGoalsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).weightGoalsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (bodyConditionEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          BodyConditionEntry,
                          $BodyConditionEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._bodyConditionEntriesRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).bodyConditionEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PetsTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $PetsTable,
      Pet,
      $$PetsTableFilterComposer,
      $$PetsTableOrderingComposer,
      $$PetsTableAnnotationComposer,
      $$PetsTableCreateCompanionBuilder,
      $$PetsTableUpdateCompanionBuilder,
      (Pet, $$PetsTableReferences),
      Pet,
      PrefetchHooks Function({
        bool careSchedulesRefs,
        bool careLogsRefs,
        bool weightEntriesRefs,
        bool vetRecordsRefs,
        bool medicationPlansRefs,
        bool medicationDosesRefs,
        bool feedingPlansRefs,
        bool mealLogsRefs,
        bool walkGoalsRefs,
        bool walkLogsRefs,
        bool groomingPlansRefs,
        bool groomingLogsRefs,
        bool vetAppointmentsRefs,
        bool costEntriesRefs,
        bool symptomEntriesRefs,
        bool trainingGoalsRefs,
        bool trainingEntriesRefs,
        bool petDocumentsRefs,
        bool photoEntriesRefs,
        bool weightGoalsRefs,
        bool bodyConditionEntriesRefs,
      })
    >;
typedef $$CareSchedulesTableCreateCompanionBuilder =
    CareSchedulesCompanion Function({
      Value<int> id,
      required int petId,
      required String careType,
      Value<String?> label,
      required int intervalDays,
      required DateTime startDate,
      Value<DateTime?> lastCompletedAt,
      required DateTime nextDueAt,
      Value<DateTime?> snoozedUntil,
      Value<bool> isEnabled,
    });
typedef $$CareSchedulesTableUpdateCompanionBuilder =
    CareSchedulesCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<String> careType,
      Value<String?> label,
      Value<int> intervalDays,
      Value<DateTime> startDate,
      Value<DateTime?> lastCompletedAt,
      Value<DateTime> nextDueAt,
      Value<DateTime?> snoozedUntil,
      Value<bool> isEnabled,
    });

final class $$CareSchedulesTableReferences
    extends
        BaseReferences<_$PawLogDatabase, $CareSchedulesTable, CareSchedule> {
  $$CareSchedulesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('care_schedules__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CareLogsTable, List<CareLog>> _careLogsRefsTable(
    _$PawLogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.careLogs,
    aliasName: 'care_schedules__id__care_logs__schedule_id',
  );

  $$CareLogsTableProcessedTableManager get careLogsRefs {
    final manager = $$CareLogsTableTableManager(
      $_db,
      $_db.careLogs,
    ).filter((f) => f.scheduleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_careLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CareSchedulesTableFilterComposer
    extends Composer<_$PawLogDatabase, $CareSchedulesTable> {
  $$CareSchedulesTableFilterComposer({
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

  ColumnFilters<String> get careType => $composableBuilder(
    column: $table.careType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastCompletedAt => $composableBuilder(
    column: $table.lastCompletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> careLogsRefs(
    Expression<bool> Function($$CareLogsTableFilterComposer f) f,
  ) {
    final $$CareLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careLogs,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareLogsTableFilterComposer(
            $db: $db,
            $table: $db.careLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CareSchedulesTableOrderingComposer
    extends Composer<_$PawLogDatabase, $CareSchedulesTable> {
  $$CareSchedulesTableOrderingComposer({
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

  ColumnOrderings<String> get careType => $composableBuilder(
    column: $table.careType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastCompletedAt => $composableBuilder(
    column: $table.lastCompletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CareSchedulesTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $CareSchedulesTable> {
  $$CareSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get careType =>
      $composableBuilder(column: $table.careType, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get lastCompletedAt => $composableBuilder(
    column: $table.lastCompletedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextDueAt =>
      $composableBuilder(column: $table.nextDueAt, builder: (column) => column);

  GeneratedColumn<DateTime> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> careLogsRefs<T extends Object>(
    Expression<T> Function($$CareLogsTableAnnotationComposer a) f,
  ) {
    final $$CareLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careLogs,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.careLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CareSchedulesTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $CareSchedulesTable,
          CareSchedule,
          $$CareSchedulesTableFilterComposer,
          $$CareSchedulesTableOrderingComposer,
          $$CareSchedulesTableAnnotationComposer,
          $$CareSchedulesTableCreateCompanionBuilder,
          $$CareSchedulesTableUpdateCompanionBuilder,
          (CareSchedule, $$CareSchedulesTableReferences),
          CareSchedule,
          PrefetchHooks Function({bool petId, bool careLogsRefs})
        > {
  $$CareSchedulesTableTableManager(
    _$PawLogDatabase db,
    $CareSchedulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CareSchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CareSchedulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CareSchedulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<String> careType = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime?> lastCompletedAt = const Value.absent(),
                Value<DateTime> nextDueAt = const Value.absent(),
                Value<DateTime?> snoozedUntil = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
              }) => CareSchedulesCompanion(
                id: id,
                petId: petId,
                careType: careType,
                label: label,
                intervalDays: intervalDays,
                startDate: startDate,
                lastCompletedAt: lastCompletedAt,
                nextDueAt: nextDueAt,
                snoozedUntil: snoozedUntil,
                isEnabled: isEnabled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required String careType,
                Value<String?> label = const Value.absent(),
                required int intervalDays,
                required DateTime startDate,
                Value<DateTime?> lastCompletedAt = const Value.absent(),
                required DateTime nextDueAt,
                Value<DateTime?> snoozedUntil = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
              }) => CareSchedulesCompanion.insert(
                id: id,
                petId: petId,
                careType: careType,
                label: label,
                intervalDays: intervalDays,
                startDate: startDate,
                lastCompletedAt: lastCompletedAt,
                nextDueAt: nextDueAt,
                snoozedUntil: snoozedUntil,
                isEnabled: isEnabled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CareSchedulesTable, CareSchedule>(table),
                  $$CareSchedulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false, careLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (careLogsRefs) db.careLogs],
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$CareSchedulesTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$CareSchedulesTableReferences
                            ._petIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (careLogsRefs)
                    await $_getPrefetchedDataByColumns<
                      CareSchedule,
                      $CareSchedulesTable,
                      CareLog,
                      $CareLogsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CareSchedulesTableReferences
                          ._careLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CareSchedulesTableReferences(
                            db,
                            table,
                            p0,
                          ).careLogsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'schedule_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CareSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $CareSchedulesTable,
      CareSchedule,
      $$CareSchedulesTableFilterComposer,
      $$CareSchedulesTableOrderingComposer,
      $$CareSchedulesTableAnnotationComposer,
      $$CareSchedulesTableCreateCompanionBuilder,
      $$CareSchedulesTableUpdateCompanionBuilder,
      (CareSchedule, $$CareSchedulesTableReferences),
      CareSchedule,
      PrefetchHooks Function({bool petId, bool careLogsRefs})
    >;
typedef $$CareLogsTableCreateCompanionBuilder = CareLogsCompanion Function({
  Value<int> id,
  required int petId,
  Value<int?> scheduleId,
  required String careType,
  Value<String?> label,
  required DateTime performedAt,
  Value<String?> notes,
  Value<bool> wasSkipped,
  Value<DateTime?> previousDueAt,
  Value<DateTime?> previousLastCompletedAt,
  Value<DateTime?> previousSnoozedUntil,
});
typedef $$CareLogsTableUpdateCompanionBuilder = CareLogsCompanion Function({
  Value<int> id,
  Value<int> petId,
  Value<int?> scheduleId,
  Value<String> careType,
  Value<String?> label,
  Value<DateTime> performedAt,
  Value<String?> notes,
  Value<bool> wasSkipped,
  Value<DateTime?> previousDueAt,
  Value<DateTime?> previousLastCompletedAt,
  Value<DateTime?> previousSnoozedUntil,
});

final class $$CareLogsTableReferences
    extends BaseReferences<_$PawLogDatabase, $CareLogsTable, CareLog> {
  $$CareLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('care_logs__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CareSchedulesTable _scheduleIdTable(_$PawLogDatabase db) => db
      .careSchedules
      .createAlias('care_logs__schedule_id__care_schedules__id');

  $$CareSchedulesTableProcessedTableManager? get scheduleId {
    final $_column = $_itemColumn<int>('schedule_id');
    if ($_column == null) return null;
    final manager = $$CareSchedulesTableTableManager(
      $_db,
      $_db.careSchedules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scheduleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CareLogsTableFilterComposer
    extends Composer<_$PawLogDatabase, $CareLogsTable> {
  $$CareLogsTableFilterComposer({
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

  ColumnFilters<String> get careType => $composableBuilder(
    column: $table.careType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get performedAt => $composableBuilder(
    column: $table.performedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wasSkipped => $composableBuilder(
    column: $table.wasSkipped,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get previousDueAt => $composableBuilder(
    column: $table.previousDueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get previousLastCompletedAt => $composableBuilder(
    column: $table.previousLastCompletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get previousSnoozedUntil => $composableBuilder(
    column: $table.previousSnoozedUntil,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CareSchedulesTableFilterComposer get scheduleId {
    final $$CareSchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.careSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareSchedulesTableFilterComposer(
            $db: $db,
            $table: $db.careSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CareLogsTableOrderingComposer
    extends Composer<_$PawLogDatabase, $CareLogsTable> {
  $$CareLogsTableOrderingComposer({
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

  ColumnOrderings<String> get careType => $composableBuilder(
    column: $table.careType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get performedAt => $composableBuilder(
    column: $table.performedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wasSkipped => $composableBuilder(
    column: $table.wasSkipped,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get previousDueAt => $composableBuilder(
    column: $table.previousDueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get previousLastCompletedAt => $composableBuilder(
    column: $table.previousLastCompletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get previousSnoozedUntil => $composableBuilder(
    column: $table.previousSnoozedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CareSchedulesTableOrderingComposer get scheduleId {
    final $$CareSchedulesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.careSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareSchedulesTableOrderingComposer(
            $db: $db,
            $table: $db.careSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CareLogsTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $CareLogsTable> {
  $$CareLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get careType =>
      $composableBuilder(column: $table.careType, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<DateTime> get performedAt => $composableBuilder(
    column: $table.performedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get wasSkipped => $composableBuilder(
    column: $table.wasSkipped,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get previousDueAt => $composableBuilder(
    column: $table.previousDueAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get previousLastCompletedAt => $composableBuilder(
    column: $table.previousLastCompletedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get previousSnoozedUntil => $composableBuilder(
    column: $table.previousSnoozedUntil,
    builder: (column) => column,
  );

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CareSchedulesTableAnnotationComposer get scheduleId {
    final $$CareSchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.careSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareSchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.careSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CareLogsTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $CareLogsTable,
          CareLog,
          $$CareLogsTableFilterComposer,
          $$CareLogsTableOrderingComposer,
          $$CareLogsTableAnnotationComposer,
          $$CareLogsTableCreateCompanionBuilder,
          $$CareLogsTableUpdateCompanionBuilder,
          (CareLog, $$CareLogsTableReferences),
          CareLog,
          PrefetchHooks Function({bool petId, bool scheduleId})
        > {
  $$CareLogsTableTableManager(_$PawLogDatabase db, $CareLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CareLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CareLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CareLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<int?> scheduleId = const Value.absent(),
                Value<String> careType = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<DateTime> performedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> wasSkipped = const Value.absent(),
                Value<DateTime?> previousDueAt = const Value.absent(),
                Value<DateTime?> previousLastCompletedAt = const Value.absent(),
                Value<DateTime?> previousSnoozedUntil = const Value.absent(),
              }) => CareLogsCompanion(
                id: id,
                petId: petId,
                scheduleId: scheduleId,
                careType: careType,
                label: label,
                performedAt: performedAt,
                notes: notes,
                wasSkipped: wasSkipped,
                previousDueAt: previousDueAt,
                previousLastCompletedAt: previousLastCompletedAt,
                previousSnoozedUntil: previousSnoozedUntil,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                Value<int?> scheduleId = const Value.absent(),
                required String careType,
                Value<String?> label = const Value.absent(),
                required DateTime performedAt,
                Value<String?> notes = const Value.absent(),
                Value<bool> wasSkipped = const Value.absent(),
                Value<DateTime?> previousDueAt = const Value.absent(),
                Value<DateTime?> previousLastCompletedAt = const Value.absent(),
                Value<DateTime?> previousSnoozedUntil = const Value.absent(),
              }) => CareLogsCompanion.insert(
                id: id,
                petId: petId,
                scheduleId: scheduleId,
                careType: careType,
                label: label,
                performedAt: performedAt,
                notes: notes,
                wasSkipped: wasSkipped,
                previousDueAt: previousDueAt,
                previousLastCompletedAt: previousLastCompletedAt,
                previousSnoozedUntil: previousSnoozedUntil,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CareLogsTable, CareLog>(table),
                  $$CareLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false, scheduleId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$CareLogsTableReferences._petIdTable(
                          db,
                        ),
                        referencedColumn: $$CareLogsTableReferences
                            ._petIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (scheduleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.scheduleId,
                        referencedTable: $$CareLogsTableReferences
                            ._scheduleIdTable(db),
                        referencedColumn: $$CareLogsTableReferences
                            ._scheduleIdTable(db)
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

typedef $$CareLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $CareLogsTable,
      CareLog,
      $$CareLogsTableFilterComposer,
      $$CareLogsTableOrderingComposer,
      $$CareLogsTableAnnotationComposer,
      $$CareLogsTableCreateCompanionBuilder,
      $$CareLogsTableUpdateCompanionBuilder,
      (CareLog, $$CareLogsTableReferences),
      CareLog,
      PrefetchHooks Function({bool petId, bool scheduleId})
    >;
typedef $$WeightEntriesTableCreateCompanionBuilder =
    WeightEntriesCompanion Function({
      Value<int> id,
      required int petId,
      required DateTime recordedAt,
      required double weightKg,
      Value<int?> bodyConditionScore,
      Value<String?> notes,
    });
typedef $$WeightEntriesTableUpdateCompanionBuilder =
    WeightEntriesCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<DateTime> recordedAt,
      Value<double> weightKg,
      Value<int?> bodyConditionScore,
      Value<String?> notes,
    });

final class $$WeightEntriesTableReferences
    extends BaseReferences<_$PawLogDatabase, $WeightEntriesTable, WeightEntry> {
  $$WeightEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('weight_entries__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WeightEntriesTableFilterComposer
    extends Composer<_$PawLogDatabase, $WeightEntriesTable> {
  $$WeightEntriesTableFilterComposer({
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

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bodyConditionScore => $composableBuilder(
    column: $table.bodyConditionScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WeightEntriesTableOrderingComposer
    extends Composer<_$PawLogDatabase, $WeightEntriesTable> {
  $$WeightEntriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bodyConditionScore => $composableBuilder(
    column: $table.bodyConditionScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WeightEntriesTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $WeightEntriesTable> {
  $$WeightEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get bodyConditionScore => $composableBuilder(
    column: $table.bodyConditionScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WeightEntriesTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $WeightEntriesTable,
          WeightEntry,
          $$WeightEntriesTableFilterComposer,
          $$WeightEntriesTableOrderingComposer,
          $$WeightEntriesTableAnnotationComposer,
          $$WeightEntriesTableCreateCompanionBuilder,
          $$WeightEntriesTableUpdateCompanionBuilder,
          (WeightEntry, $$WeightEntriesTableReferences),
          WeightEntry,
          PrefetchHooks Function({bool petId})
        > {
  $$WeightEntriesTableTableManager(
    _$PawLogDatabase db,
    $WeightEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<int?> bodyConditionScore = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => WeightEntriesCompanion(
                id: id,
                petId: petId,
                recordedAt: recordedAt,
                weightKg: weightKg,
                bodyConditionScore: bodyConditionScore,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required DateTime recordedAt,
                required double weightKg,
                Value<int?> bodyConditionScore = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => WeightEntriesCompanion.insert(
                id: id,
                petId: petId,
                recordedAt: recordedAt,
                weightKg: weightKg,
                bodyConditionScore: bodyConditionScore,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeightEntriesTable, WeightEntry>(table),
                  $$WeightEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$WeightEntriesTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$WeightEntriesTableReferences
                            ._petIdTable(db)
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

typedef $$WeightEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $WeightEntriesTable,
      WeightEntry,
      $$WeightEntriesTableFilterComposer,
      $$WeightEntriesTableOrderingComposer,
      $$WeightEntriesTableAnnotationComposer,
      $$WeightEntriesTableCreateCompanionBuilder,
      $$WeightEntriesTableUpdateCompanionBuilder,
      (WeightEntry, $$WeightEntriesTableReferences),
      WeightEntry,
      PrefetchHooks Function({bool petId})
    >;
typedef $$VetRecordsTableCreateCompanionBuilder = VetRecordsCompanion Function({
  Value<int> id,
  required int petId,
  required String title,
  required DateTime date,
  Value<DateTime?> nextDueDate,
  Value<String?> clinic,
  Value<String?> notes,
  Value<bool> isVaccine,
  Value<double?> cost,
  Value<String?> batchNumber,
  Value<String?> manufacturer,
});
typedef $$VetRecordsTableUpdateCompanionBuilder = VetRecordsCompanion Function({
  Value<int> id,
  Value<int> petId,
  Value<String> title,
  Value<DateTime> date,
  Value<DateTime?> nextDueDate,
  Value<String?> clinic,
  Value<String?> notes,
  Value<bool> isVaccine,
  Value<double?> cost,
  Value<String?> batchNumber,
  Value<String?> manufacturer,
});

final class $$VetRecordsTableReferences
    extends BaseReferences<_$PawLogDatabase, $VetRecordsTable, VetRecord> {
  $$VetRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('vet_records__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VetRecordsTableFilterComposer
    extends Composer<_$PawLogDatabase, $VetRecordsTable> {
  $$VetRecordsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clinic => $composableBuilder(
    column: $table.clinic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVaccine => $composableBuilder(
    column: $table.isVaccine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VetRecordsTableOrderingComposer
    extends Composer<_$PawLogDatabase, $VetRecordsTable> {
  $$VetRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clinic => $composableBuilder(
    column: $table.clinic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVaccine => $composableBuilder(
    column: $table.isVaccine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VetRecordsTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $VetRecordsTable> {
  $$VetRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clinic =>
      $composableBuilder(column: $table.clinic, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isVaccine =>
      $composableBuilder(column: $table.isVaccine, builder: (column) => column);

  GeneratedColumn<double> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => column,
  );

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VetRecordsTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $VetRecordsTable,
          VetRecord,
          $$VetRecordsTableFilterComposer,
          $$VetRecordsTableOrderingComposer,
          $$VetRecordsTableAnnotationComposer,
          $$VetRecordsTableCreateCompanionBuilder,
          $$VetRecordsTableUpdateCompanionBuilder,
          (VetRecord, $$VetRecordsTableReferences),
          VetRecord,
          PrefetchHooks Function({bool petId})
        > {
  $$VetRecordsTableTableManager(_$PawLogDatabase db, $VetRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VetRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VetRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VetRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<DateTime?> nextDueDate = const Value.absent(),
                Value<String?> clinic = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isVaccine = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                Value<String?> batchNumber = const Value.absent(),
                Value<String?> manufacturer = const Value.absent(),
              }) => VetRecordsCompanion(
                id: id,
                petId: petId,
                title: title,
                date: date,
                nextDueDate: nextDueDate,
                clinic: clinic,
                notes: notes,
                isVaccine: isVaccine,
                cost: cost,
                batchNumber: batchNumber,
                manufacturer: manufacturer,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required String title,
                required DateTime date,
                Value<DateTime?> nextDueDate = const Value.absent(),
                Value<String?> clinic = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isVaccine = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                Value<String?> batchNumber = const Value.absent(),
                Value<String?> manufacturer = const Value.absent(),
              }) => VetRecordsCompanion.insert(
                id: id,
                petId: petId,
                title: title,
                date: date,
                nextDueDate: nextDueDate,
                clinic: clinic,
                notes: notes,
                isVaccine: isVaccine,
                cost: cost,
                batchNumber: batchNumber,
                manufacturer: manufacturer,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VetRecordsTable, VetRecord>(table),
                  $$VetRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$VetRecordsTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$VetRecordsTableReferences
                            ._petIdTable(db)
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

typedef $$VetRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $VetRecordsTable,
      VetRecord,
      $$VetRecordsTableFilterComposer,
      $$VetRecordsTableOrderingComposer,
      $$VetRecordsTableAnnotationComposer,
      $$VetRecordsTableCreateCompanionBuilder,
      $$VetRecordsTableUpdateCompanionBuilder,
      (VetRecord, $$VetRecordsTableReferences),
      VetRecord,
      PrefetchHooks Function({bool petId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> themeMode,
      Value<String> weightUnit,
      Value<bool> notificationsEnabled,
      Value<bool> onboardingCompleted,
      Value<bool> digestEnabled,
      Value<int> digestHour,
      Value<int> digestMinute,
      Value<bool> quietHoursEnabled,
      Value<int> quietStartHour,
      Value<int> quietEndHour,
      Value<bool> overdueAlertsEnabled,
      Value<bool> vaccineAlertsEnabled,
      Value<bool> documentAlertsEnabled,
      Value<String> currencyCode,
      Value<double?> monthlyBudget,
      Value<bool> reduceMotion,
      Value<bool> largeText,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> themeMode,
      Value<String> weightUnit,
      Value<bool> notificationsEnabled,
      Value<bool> onboardingCompleted,
      Value<bool> digestEnabled,
      Value<int> digestHour,
      Value<int> digestMinute,
      Value<bool> quietHoursEnabled,
      Value<int> quietStartHour,
      Value<int> quietEndHour,
      Value<bool> overdueAlertsEnabled,
      Value<bool> vaccineAlertsEnabled,
      Value<bool> documentAlertsEnabled,
      Value<String> currencyCode,
      Value<double?> monthlyBudget,
      Value<bool> reduceMotion,
      Value<bool> largeText,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$PawLogDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get digestEnabled => $composableBuilder(
    column: $table.digestEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get digestHour => $composableBuilder(
    column: $table.digestHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get digestMinute => $composableBuilder(
    column: $table.digestMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get quietHoursEnabled => $composableBuilder(
    column: $table.quietHoursEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quietStartHour => $composableBuilder(
    column: $table.quietStartHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quietEndHour => $composableBuilder(
    column: $table.quietEndHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get overdueAlertsEnabled => $composableBuilder(
    column: $table.overdueAlertsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get vaccineAlertsEnabled => $composableBuilder(
    column: $table.vaccineAlertsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get documentAlertsEnabled => $composableBuilder(
    column: $table.documentAlertsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monthlyBudget => $composableBuilder(
    column: $table.monthlyBudget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reduceMotion => $composableBuilder(
    column: $table.reduceMotion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get largeText => $composableBuilder(
    column: $table.largeText,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$PawLogDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get digestEnabled => $composableBuilder(
    column: $table.digestEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get digestHour => $composableBuilder(
    column: $table.digestHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get digestMinute => $composableBuilder(
    column: $table.digestMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get quietHoursEnabled => $composableBuilder(
    column: $table.quietHoursEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quietStartHour => $composableBuilder(
    column: $table.quietStartHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quietEndHour => $composableBuilder(
    column: $table.quietEndHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get overdueAlertsEnabled => $composableBuilder(
    column: $table.overdueAlertsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get vaccineAlertsEnabled => $composableBuilder(
    column: $table.vaccineAlertsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get documentAlertsEnabled => $composableBuilder(
    column: $table.documentAlertsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monthlyBudget => $composableBuilder(
    column: $table.monthlyBudget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reduceMotion => $composableBuilder(
    column: $table.reduceMotion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get largeText => $composableBuilder(
    column: $table.largeText,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get digestEnabled => $composableBuilder(
    column: $table.digestEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get digestHour => $composableBuilder(
    column: $table.digestHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get digestMinute => $composableBuilder(
    column: $table.digestMinute,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get quietHoursEnabled => $composableBuilder(
    column: $table.quietHoursEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quietStartHour => $composableBuilder(
    column: $table.quietStartHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quietEndHour => $composableBuilder(
    column: $table.quietEndHour,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get overdueAlertsEnabled => $composableBuilder(
    column: $table.overdueAlertsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get vaccineAlertsEnabled => $composableBuilder(
    column: $table.vaccineAlertsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get documentAlertsEnabled => $composableBuilder(
    column: $table.documentAlertsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get monthlyBudget => $composableBuilder(
    column: $table.monthlyBudget,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reduceMotion => $composableBuilder(
    column: $table.reduceMotion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get largeText =>
      $composableBuilder(column: $table.largeText, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$PawLogDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$PawLogDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> weightUnit = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<bool> digestEnabled = const Value.absent(),
                Value<int> digestHour = const Value.absent(),
                Value<int> digestMinute = const Value.absent(),
                Value<bool> quietHoursEnabled = const Value.absent(),
                Value<int> quietStartHour = const Value.absent(),
                Value<int> quietEndHour = const Value.absent(),
                Value<bool> overdueAlertsEnabled = const Value.absent(),
                Value<bool> vaccineAlertsEnabled = const Value.absent(),
                Value<bool> documentAlertsEnabled = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<double?> monthlyBudget = const Value.absent(),
                Value<bool> reduceMotion = const Value.absent(),
                Value<bool> largeText = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                themeMode: themeMode,
                weightUnit: weightUnit,
                notificationsEnabled: notificationsEnabled,
                onboardingCompleted: onboardingCompleted,
                digestEnabled: digestEnabled,
                digestHour: digestHour,
                digestMinute: digestMinute,
                quietHoursEnabled: quietHoursEnabled,
                quietStartHour: quietStartHour,
                quietEndHour: quietEndHour,
                overdueAlertsEnabled: overdueAlertsEnabled,
                vaccineAlertsEnabled: vaccineAlertsEnabled,
                documentAlertsEnabled: documentAlertsEnabled,
                currencyCode: currencyCode,
                monthlyBudget: monthlyBudget,
                reduceMotion: reduceMotion,
                largeText: largeText,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> weightUnit = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<bool> digestEnabled = const Value.absent(),
                Value<int> digestHour = const Value.absent(),
                Value<int> digestMinute = const Value.absent(),
                Value<bool> quietHoursEnabled = const Value.absent(),
                Value<int> quietStartHour = const Value.absent(),
                Value<int> quietEndHour = const Value.absent(),
                Value<bool> overdueAlertsEnabled = const Value.absent(),
                Value<bool> vaccineAlertsEnabled = const Value.absent(),
                Value<bool> documentAlertsEnabled = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<double?> monthlyBudget = const Value.absent(),
                Value<bool> reduceMotion = const Value.absent(),
                Value<bool> largeText = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                themeMode: themeMode,
                weightUnit: weightUnit,
                notificationsEnabled: notificationsEnabled,
                onboardingCompleted: onboardingCompleted,
                digestEnabled: digestEnabled,
                digestHour: digestHour,
                digestMinute: digestMinute,
                quietHoursEnabled: quietHoursEnabled,
                quietStartHour: quietStartHour,
                quietEndHour: quietEndHour,
                overdueAlertsEnabled: overdueAlertsEnabled,
                vaccineAlertsEnabled: vaccineAlertsEnabled,
                documentAlertsEnabled: documentAlertsEnabled,
                currencyCode: currencyCode,
                monthlyBudget: monthlyBudget,
                reduceMotion: reduceMotion,
                largeText: largeText,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<
                    _$PawLogDatabase,
                    $AppSettingsTable,
                    AppSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$PawLogDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$MedicationPlansTableCreateCompanionBuilder =
    MedicationPlansCompanion Function({
      Value<int> id,
      required int petId,
      required String name,
      required double doseMgPerKg,
      Value<double?> concentrationMgPerMl,
      Value<double?> tabletStrengthMg,
      required int frequencyHours,
      required DateTime startDate,
      Value<DateTime?> endDate,
      Value<String?> instructions,
      Value<bool> isActive,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$MedicationPlansTableUpdateCompanionBuilder =
    MedicationPlansCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<String> name,
      Value<double> doseMgPerKg,
      Value<double?> concentrationMgPerMl,
      Value<double?> tabletStrengthMg,
      Value<int> frequencyHours,
      Value<DateTime> startDate,
      Value<DateTime?> endDate,
      Value<String?> instructions,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$MedicationPlansTableReferences
    extends
        BaseReferences<
          _$PawLogDatabase,
          $MedicationPlansTable,
          MedicationPlan
        > {
  $$MedicationPlansTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('medication_plans__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MedicationDosesTable, List<MedicationDose>>
  _medicationDosesRefsTable(_$PawLogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicationDoses,
        aliasName: 'medication_plans__id__medication_doses__plan_id',
      );

  $$MedicationDosesTableProcessedTableManager get medicationDosesRefs {
    final manager = $$MedicationDosesTableTableManager(
      $_db,
      $_db.medicationDoses,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicationDosesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MedicationPlansTableFilterComposer
    extends Composer<_$PawLogDatabase, $MedicationPlansTable> {
  $$MedicationPlansTableFilterComposer({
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

  ColumnFilters<double> get doseMgPerKg => $composableBuilder(
    column: $table.doseMgPerKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get concentrationMgPerMl => $composableBuilder(
    column: $table.concentrationMgPerMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tabletStrengthMg => $composableBuilder(
    column: $table.tabletStrengthMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get frequencyHours => $composableBuilder(
    column: $table.frequencyHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> medicationDosesRefs(
    Expression<bool> Function($$MedicationDosesTableFilterComposer f) f,
  ) {
    final $$MedicationDosesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationDoses,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationDosesTableFilterComposer(
            $db: $db,
            $table: $db.medicationDoses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicationPlansTableOrderingComposer
    extends Composer<_$PawLogDatabase, $MedicationPlansTable> {
  $$MedicationPlansTableOrderingComposer({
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

  ColumnOrderings<double> get doseMgPerKg => $composableBuilder(
    column: $table.doseMgPerKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get concentrationMgPerMl => $composableBuilder(
    column: $table.concentrationMgPerMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tabletStrengthMg => $composableBuilder(
    column: $table.tabletStrengthMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frequencyHours => $composableBuilder(
    column: $table.frequencyHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationPlansTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $MedicationPlansTable> {
  $$MedicationPlansTableAnnotationComposer({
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

  GeneratedColumn<double> get doseMgPerKg => $composableBuilder(
    column: $table.doseMgPerKg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get concentrationMgPerMl => $composableBuilder(
    column: $table.concentrationMgPerMl,
    builder: (column) => column,
  );

  GeneratedColumn<double> get tabletStrengthMg => $composableBuilder(
    column: $table.tabletStrengthMg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get frequencyHours => $composableBuilder(
    column: $table.frequencyHours,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> medicationDosesRefs<T extends Object>(
    Expression<T> Function($$MedicationDosesTableAnnotationComposer a) f,
  ) {
    final $$MedicationDosesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationDoses,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationDosesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicationDoses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicationPlansTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $MedicationPlansTable,
          MedicationPlan,
          $$MedicationPlansTableFilterComposer,
          $$MedicationPlansTableOrderingComposer,
          $$MedicationPlansTableAnnotationComposer,
          $$MedicationPlansTableCreateCompanionBuilder,
          $$MedicationPlansTableUpdateCompanionBuilder,
          (MedicationPlan, $$MedicationPlansTableReferences),
          MedicationPlan,
          PrefetchHooks Function({bool petId, bool medicationDosesRefs})
        > {
  $$MedicationPlansTableTableManager(
    _$PawLogDatabase db,
    $MedicationPlansTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicationPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> doseMgPerKg = const Value.absent(),
                Value<double?> concentrationMgPerMl = const Value.absent(),
                Value<double?> tabletStrengthMg = const Value.absent(),
                Value<int> frequencyHours = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<String?> instructions = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MedicationPlansCompanion(
                id: id,
                petId: petId,
                name: name,
                doseMgPerKg: doseMgPerKg,
                concentrationMgPerMl: concentrationMgPerMl,
                tabletStrengthMg: tabletStrengthMg,
                frequencyHours: frequencyHours,
                startDate: startDate,
                endDate: endDate,
                instructions: instructions,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required String name,
                required double doseMgPerKg,
                Value<double?> concentrationMgPerMl = const Value.absent(),
                Value<double?> tabletStrengthMg = const Value.absent(),
                required int frequencyHours,
                required DateTime startDate,
                Value<DateTime?> endDate = const Value.absent(),
                Value<String?> instructions = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => MedicationPlansCompanion.insert(
                id: id,
                petId: petId,
                name: name,
                doseMgPerKg: doseMgPerKg,
                concentrationMgPerMl: concentrationMgPerMl,
                tabletStrengthMg: tabletStrengthMg,
                frequencyHours: frequencyHours,
                startDate: startDate,
                endDate: endDate,
                instructions: instructions,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicationPlansTable, MedicationPlan>(table),
                  $$MedicationPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({petId = false, medicationDosesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (medicationDosesRefs) db.medicationDoses,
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
                        if (petId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.petId,
                            referencedTable: $$MedicationPlansTableReferences
                                ._petIdTable(db),
                            referencedColumn: $$MedicationPlansTableReferences
                                ._petIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (medicationDosesRefs)
                        await $_getPrefetchedDataByColumns<
                          MedicationPlan,
                          $MedicationPlansTable,
                          MedicationDose,
                          $MedicationDosesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MedicationPlansTableReferences
                              ._medicationDosesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicationPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).medicationDosesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MedicationPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $MedicationPlansTable,
      MedicationPlan,
      $$MedicationPlansTableFilterComposer,
      $$MedicationPlansTableOrderingComposer,
      $$MedicationPlansTableAnnotationComposer,
      $$MedicationPlansTableCreateCompanionBuilder,
      $$MedicationPlansTableUpdateCompanionBuilder,
      (MedicationPlan, $$MedicationPlansTableReferences),
      MedicationPlan,
      PrefetchHooks Function({bool petId, bool medicationDosesRefs})
    >;
typedef $$MedicationDosesTableCreateCompanionBuilder =
    MedicationDosesCompanion Function({
      Value<int> id,
      required int planId,
      required int petId,
      required DateTime givenAt,
      required double doseMg,
      Value<double?> volumeMl,
      Value<String> status,
      Value<String?> notes,
    });
typedef $$MedicationDosesTableUpdateCompanionBuilder =
    MedicationDosesCompanion Function({
      Value<int> id,
      Value<int> planId,
      Value<int> petId,
      Value<DateTime> givenAt,
      Value<double> doseMg,
      Value<double?> volumeMl,
      Value<String> status,
      Value<String?> notes,
    });

final class $$MedicationDosesTableReferences
    extends
        BaseReferences<
          _$PawLogDatabase,
          $MedicationDosesTable,
          MedicationDose
        > {
  $$MedicationDosesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MedicationPlansTable _planIdTable(_$PawLogDatabase db) => db
      .medicationPlans
      .createAlias('medication_doses__plan_id__medication_plans__id');

  $$MedicationPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<int>('plan_id')!;

    final manager = $$MedicationPlansTableTableManager(
      $_db,
      $_db.medicationPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('medication_doses__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MedicationDosesTableFilterComposer
    extends Composer<_$PawLogDatabase, $MedicationDosesTable> {
  $$MedicationDosesTableFilterComposer({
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

  ColumnFilters<DateTime> get givenAt => $composableBuilder(
    column: $table.givenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get doseMg => $composableBuilder(
    column: $table.doseMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volumeMl => $composableBuilder(
    column: $table.volumeMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$MedicationPlansTableFilterComposer get planId {
    final $$MedicationPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.medicationPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationPlansTableFilterComposer(
            $db: $db,
            $table: $db.medicationPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationDosesTableOrderingComposer
    extends Composer<_$PawLogDatabase, $MedicationDosesTable> {
  $$MedicationDosesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get givenAt => $composableBuilder(
    column: $table.givenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get doseMg => $composableBuilder(
    column: $table.doseMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volumeMl => $composableBuilder(
    column: $table.volumeMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$MedicationPlansTableOrderingComposer get planId {
    final $$MedicationPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.medicationPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationPlansTableOrderingComposer(
            $db: $db,
            $table: $db.medicationPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationDosesTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $MedicationDosesTable> {
  $$MedicationDosesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get givenAt =>
      $composableBuilder(column: $table.givenAt, builder: (column) => column);

  GeneratedColumn<double> get doseMg =>
      $composableBuilder(column: $table.doseMg, builder: (column) => column);

  GeneratedColumn<double> get volumeMl =>
      $composableBuilder(column: $table.volumeMl, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$MedicationPlansTableAnnotationComposer get planId {
    final $$MedicationPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.medicationPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.medicationPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationDosesTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $MedicationDosesTable,
          MedicationDose,
          $$MedicationDosesTableFilterComposer,
          $$MedicationDosesTableOrderingComposer,
          $$MedicationDosesTableAnnotationComposer,
          $$MedicationDosesTableCreateCompanionBuilder,
          $$MedicationDosesTableUpdateCompanionBuilder,
          (MedicationDose, $$MedicationDosesTableReferences),
          MedicationDose,
          PrefetchHooks Function({bool planId, bool petId})
        > {
  $$MedicationDosesTableTableManager(
    _$PawLogDatabase db,
    $MedicationDosesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationDosesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationDosesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicationDosesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> planId = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<DateTime> givenAt = const Value.absent(),
                Value<double> doseMg = const Value.absent(),
                Value<double?> volumeMl = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => MedicationDosesCompanion(
                id: id,
                planId: planId,
                petId: petId,
                givenAt: givenAt,
                doseMg: doseMg,
                volumeMl: volumeMl,
                status: status,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int planId,
                required int petId,
                required DateTime givenAt,
                required double doseMg,
                Value<double?> volumeMl = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => MedicationDosesCompanion.insert(
                id: id,
                planId: planId,
                petId: petId,
                givenAt: givenAt,
                doseMg: doseMg,
                volumeMl: volumeMl,
                status: status,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicationDosesTable, MedicationDose>(table),
                  $$MedicationDosesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({planId = false, petId = false}) {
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
                    if (planId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.planId,
                        referencedTable: $$MedicationDosesTableReferences
                            ._planIdTable(db),
                        referencedColumn: $$MedicationDosesTableReferences
                            ._planIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$MedicationDosesTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$MedicationDosesTableReferences
                            ._petIdTable(db)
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

typedef $$MedicationDosesTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $MedicationDosesTable,
      MedicationDose,
      $$MedicationDosesTableFilterComposer,
      $$MedicationDosesTableOrderingComposer,
      $$MedicationDosesTableAnnotationComposer,
      $$MedicationDosesTableCreateCompanionBuilder,
      $$MedicationDosesTableUpdateCompanionBuilder,
      (MedicationDose, $$MedicationDosesTableReferences),
      MedicationDose,
      PrefetchHooks Function({bool planId, bool petId})
    >;
typedef $$FeedingPlansTableCreateCompanionBuilder =
    FeedingPlansCompanion Function({
      Value<int> id,
      required int petId,
      Value<int> mealsPerDay,
      Value<String?> foodName,
      Value<double?> kcalPer100g,
      Value<String> activityLevel,
      Value<String> lifeStage,
      Value<bool> isActive,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$FeedingPlansTableUpdateCompanionBuilder =
    FeedingPlansCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<int> mealsPerDay,
      Value<String?> foodName,
      Value<double?> kcalPer100g,
      Value<String> activityLevel,
      Value<String> lifeStage,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$FeedingPlansTableReferences
    extends BaseReferences<_$PawLogDatabase, $FeedingPlansTable, FeedingPlan> {
  $$FeedingPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('feeding_plans__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FeedingPlansTableFilterComposer
    extends Composer<_$PawLogDatabase, $FeedingPlansTable> {
  $$FeedingPlansTableFilterComposer({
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

  ColumnFilters<int> get mealsPerDay => $composableBuilder(
    column: $table.mealsPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foodName => $composableBuilder(
    column: $table.foodName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get kcalPer100g => $composableBuilder(
    column: $table.kcalPer100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lifeStage => $composableBuilder(
    column: $table.lifeStage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FeedingPlansTableOrderingComposer
    extends Composer<_$PawLogDatabase, $FeedingPlansTable> {
  $$FeedingPlansTableOrderingComposer({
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

  ColumnOrderings<int> get mealsPerDay => $composableBuilder(
    column: $table.mealsPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foodName => $composableBuilder(
    column: $table.foodName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kcalPer100g => $composableBuilder(
    column: $table.kcalPer100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lifeStage => $composableBuilder(
    column: $table.lifeStage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FeedingPlansTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $FeedingPlansTable> {
  $$FeedingPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get mealsPerDay => $composableBuilder(
    column: $table.mealsPerDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get foodName =>
      $composableBuilder(column: $table.foodName, builder: (column) => column);

  GeneratedColumn<double> get kcalPer100g => $composableBuilder(
    column: $table.kcalPer100g,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lifeStage =>
      $composableBuilder(column: $table.lifeStage, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FeedingPlansTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $FeedingPlansTable,
          FeedingPlan,
          $$FeedingPlansTableFilterComposer,
          $$FeedingPlansTableOrderingComposer,
          $$FeedingPlansTableAnnotationComposer,
          $$FeedingPlansTableCreateCompanionBuilder,
          $$FeedingPlansTableUpdateCompanionBuilder,
          (FeedingPlan, $$FeedingPlansTableReferences),
          FeedingPlan,
          PrefetchHooks Function({bool petId})
        > {
  $$FeedingPlansTableTableManager(_$PawLogDatabase db, $FeedingPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedingPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedingPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedingPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<int> mealsPerDay = const Value.absent(),
                Value<String?> foodName = const Value.absent(),
                Value<double?> kcalPer100g = const Value.absent(),
                Value<String> activityLevel = const Value.absent(),
                Value<String> lifeStage = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => FeedingPlansCompanion(
                id: id,
                petId: petId,
                mealsPerDay: mealsPerDay,
                foodName: foodName,
                kcalPer100g: kcalPer100g,
                activityLevel: activityLevel,
                lifeStage: lifeStage,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                Value<int> mealsPerDay = const Value.absent(),
                Value<String?> foodName = const Value.absent(),
                Value<double?> kcalPer100g = const Value.absent(),
                Value<String> activityLevel = const Value.absent(),
                Value<String> lifeStage = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => FeedingPlansCompanion.insert(
                id: id,
                petId: petId,
                mealsPerDay: mealsPerDay,
                foodName: foodName,
                kcalPer100g: kcalPer100g,
                activityLevel: activityLevel,
                lifeStage: lifeStage,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FeedingPlansTable, FeedingPlan>(table),
                  $$FeedingPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$FeedingPlansTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$FeedingPlansTableReferences
                            ._petIdTable(db)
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

typedef $$FeedingPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $FeedingPlansTable,
      FeedingPlan,
      $$FeedingPlansTableFilterComposer,
      $$FeedingPlansTableOrderingComposer,
      $$FeedingPlansTableAnnotationComposer,
      $$FeedingPlansTableCreateCompanionBuilder,
      $$FeedingPlansTableUpdateCompanionBuilder,
      (FeedingPlan, $$FeedingPlansTableReferences),
      FeedingPlan,
      PrefetchHooks Function({bool petId})
    >;
typedef $$MealLogsTableCreateCompanionBuilder = MealLogsCompanion Function({
  Value<int> id,
  required int petId,
  required DateTime fedAt,
  required String foodName,
  required double grams,
  Value<double?> kcalPer100g,
  Value<String> mealType,
  Value<String?> notes,
});
typedef $$MealLogsTableUpdateCompanionBuilder = MealLogsCompanion Function({
  Value<int> id,
  Value<int> petId,
  Value<DateTime> fedAt,
  Value<String> foodName,
  Value<double> grams,
  Value<double?> kcalPer100g,
  Value<String> mealType,
  Value<String?> notes,
});

final class $$MealLogsTableReferences
    extends BaseReferences<_$PawLogDatabase, $MealLogsTable, MealLog> {
  $$MealLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('meal_logs__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MealLogsTableFilterComposer
    extends Composer<_$PawLogDatabase, $MealLogsTable> {
  $$MealLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get fedAt => $composableBuilder(
    column: $table.fedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foodName => $composableBuilder(
    column: $table.foodName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get kcalPer100g => $composableBuilder(
    column: $table.kcalPer100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealLogsTableOrderingComposer
    extends Composer<_$PawLogDatabase, $MealLogsTable> {
  $$MealLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get fedAt => $composableBuilder(
    column: $table.fedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foodName => $composableBuilder(
    column: $table.foodName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kcalPer100g => $composableBuilder(
    column: $table.kcalPer100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealLogsTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $MealLogsTable> {
  $$MealLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get fedAt =>
      $composableBuilder(column: $table.fedAt, builder: (column) => column);

  GeneratedColumn<String> get foodName =>
      $composableBuilder(column: $table.foodName, builder: (column) => column);

  GeneratedColumn<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);

  GeneratedColumn<double> get kcalPer100g => $composableBuilder(
    column: $table.kcalPer100g,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mealType =>
      $composableBuilder(column: $table.mealType, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealLogsTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $MealLogsTable,
          MealLog,
          $$MealLogsTableFilterComposer,
          $$MealLogsTableOrderingComposer,
          $$MealLogsTableAnnotationComposer,
          $$MealLogsTableCreateCompanionBuilder,
          $$MealLogsTableUpdateCompanionBuilder,
          (MealLog, $$MealLogsTableReferences),
          MealLog,
          PrefetchHooks Function({bool petId})
        > {
  $$MealLogsTableTableManager(_$PawLogDatabase db, $MealLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<DateTime> fedAt = const Value.absent(),
                Value<String> foodName = const Value.absent(),
                Value<double> grams = const Value.absent(),
                Value<double?> kcalPer100g = const Value.absent(),
                Value<String> mealType = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => MealLogsCompanion(
                id: id,
                petId: petId,
                fedAt: fedAt,
                foodName: foodName,
                grams: grams,
                kcalPer100g: kcalPer100g,
                mealType: mealType,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required DateTime fedAt,
                required String foodName,
                required double grams,
                Value<double?> kcalPer100g = const Value.absent(),
                Value<String> mealType = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => MealLogsCompanion.insert(
                id: id,
                petId: petId,
                fedAt: fedAt,
                foodName: foodName,
                grams: grams,
                kcalPer100g: kcalPer100g,
                mealType: mealType,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealLogsTable, MealLog>(table),
                  $$MealLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$MealLogsTableReferences._petIdTable(
                          db,
                        ),
                        referencedColumn: $$MealLogsTableReferences
                            ._petIdTable(db)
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

typedef $$MealLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $MealLogsTable,
      MealLog,
      $$MealLogsTableFilterComposer,
      $$MealLogsTableOrderingComposer,
      $$MealLogsTableAnnotationComposer,
      $$MealLogsTableCreateCompanionBuilder,
      $$MealLogsTableUpdateCompanionBuilder,
      (MealLog, $$MealLogsTableReferences),
      MealLog,
      PrefetchHooks Function({bool petId})
    >;
typedef $$WalkGoalsTableCreateCompanionBuilder = WalkGoalsCompanion Function({
  Value<int> id,
  required int petId,
  required double weeklyDistanceKm,
  required int weeklyMinutes,
  Value<int> dailyWalks,
  Value<bool> isActive,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $$WalkGoalsTableUpdateCompanionBuilder = WalkGoalsCompanion Function({
  Value<int> id,
  Value<int> petId,
  Value<double> weeklyDistanceKm,
  Value<int> weeklyMinutes,
  Value<int> dailyWalks,
  Value<bool> isActive,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$WalkGoalsTableReferences
    extends BaseReferences<_$PawLogDatabase, $WalkGoalsTable, WalkGoal> {
  $$WalkGoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('walk_goals__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WalkGoalsTableFilterComposer
    extends Composer<_$PawLogDatabase, $WalkGoalsTable> {
  $$WalkGoalsTableFilterComposer({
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

  ColumnFilters<double> get weeklyDistanceKm => $composableBuilder(
    column: $table.weeklyDistanceKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklyMinutes => $composableBuilder(
    column: $table.weeklyMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyWalks => $composableBuilder(
    column: $table.dailyWalks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WalkGoalsTableOrderingComposer
    extends Composer<_$PawLogDatabase, $WalkGoalsTable> {
  $$WalkGoalsTableOrderingComposer({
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

  ColumnOrderings<double> get weeklyDistanceKm => $composableBuilder(
    column: $table.weeklyDistanceKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklyMinutes => $composableBuilder(
    column: $table.weeklyMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyWalks => $composableBuilder(
    column: $table.dailyWalks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WalkGoalsTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $WalkGoalsTable> {
  $$WalkGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get weeklyDistanceKm => $composableBuilder(
    column: $table.weeklyDistanceKm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weeklyMinutes => $composableBuilder(
    column: $table.weeklyMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyWalks => $composableBuilder(
    column: $table.dailyWalks,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WalkGoalsTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $WalkGoalsTable,
          WalkGoal,
          $$WalkGoalsTableFilterComposer,
          $$WalkGoalsTableOrderingComposer,
          $$WalkGoalsTableAnnotationComposer,
          $$WalkGoalsTableCreateCompanionBuilder,
          $$WalkGoalsTableUpdateCompanionBuilder,
          (WalkGoal, $$WalkGoalsTableReferences),
          WalkGoal,
          PrefetchHooks Function({bool petId})
        > {
  $$WalkGoalsTableTableManager(_$PawLogDatabase db, $WalkGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WalkGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WalkGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WalkGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<double> weeklyDistanceKm = const Value.absent(),
                Value<int> weeklyMinutes = const Value.absent(),
                Value<int> dailyWalks = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => WalkGoalsCompanion(
                id: id,
                petId: petId,
                weeklyDistanceKm: weeklyDistanceKm,
                weeklyMinutes: weeklyMinutes,
                dailyWalks: dailyWalks,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required double weeklyDistanceKm,
                required int weeklyMinutes,
                Value<int> dailyWalks = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => WalkGoalsCompanion.insert(
                id: id,
                petId: petId,
                weeklyDistanceKm: weeklyDistanceKm,
                weeklyMinutes: weeklyMinutes,
                dailyWalks: dailyWalks,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WalkGoalsTable, WalkGoal>(table),
                  $$WalkGoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$WalkGoalsTableReferences._petIdTable(
                          db,
                        ),
                        referencedColumn: $$WalkGoalsTableReferences
                            ._petIdTable(db)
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

typedef $$WalkGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $WalkGoalsTable,
      WalkGoal,
      $$WalkGoalsTableFilterComposer,
      $$WalkGoalsTableOrderingComposer,
      $$WalkGoalsTableAnnotationComposer,
      $$WalkGoalsTableCreateCompanionBuilder,
      $$WalkGoalsTableUpdateCompanionBuilder,
      (WalkGoal, $$WalkGoalsTableReferences),
      WalkGoal,
      PrefetchHooks Function({bool petId})
    >;
typedef $$WalkLogsTableCreateCompanionBuilder = WalkLogsCompanion Function({
  Value<int> id,
  required int petId,
  required DateTime startedAt,
  required int durationMinutes,
  required double distanceKm,
  Value<String> intensity,
  Value<String?> routeNotes,
  Value<String?> notes,
});
typedef $$WalkLogsTableUpdateCompanionBuilder = WalkLogsCompanion Function({
  Value<int> id,
  Value<int> petId,
  Value<DateTime> startedAt,
  Value<int> durationMinutes,
  Value<double> distanceKm,
  Value<String> intensity,
  Value<String?> routeNotes,
  Value<String?> notes,
});

final class $$WalkLogsTableReferences
    extends BaseReferences<_$PawLogDatabase, $WalkLogsTable, WalkLog> {
  $$WalkLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('walk_logs__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WalkLogsTableFilterComposer
    extends Composer<_$PawLogDatabase, $WalkLogsTable> {
  $$WalkLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeNotes => $composableBuilder(
    column: $table.routeNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WalkLogsTableOrderingComposer
    extends Composer<_$PawLogDatabase, $WalkLogsTable> {
  $$WalkLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeNotes => $composableBuilder(
    column: $table.routeNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WalkLogsTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $WalkLogsTable> {
  $$WalkLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get intensity =>
      $composableBuilder(column: $table.intensity, builder: (column) => column);

  GeneratedColumn<String> get routeNotes => $composableBuilder(
    column: $table.routeNotes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WalkLogsTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $WalkLogsTable,
          WalkLog,
          $$WalkLogsTableFilterComposer,
          $$WalkLogsTableOrderingComposer,
          $$WalkLogsTableAnnotationComposer,
          $$WalkLogsTableCreateCompanionBuilder,
          $$WalkLogsTableUpdateCompanionBuilder,
          (WalkLog, $$WalkLogsTableReferences),
          WalkLog,
          PrefetchHooks Function({bool petId})
        > {
  $$WalkLogsTableTableManager(_$PawLogDatabase db, $WalkLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WalkLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WalkLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WalkLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<double> distanceKm = const Value.absent(),
                Value<String> intensity = const Value.absent(),
                Value<String?> routeNotes = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => WalkLogsCompanion(
                id: id,
                petId: petId,
                startedAt: startedAt,
                durationMinutes: durationMinutes,
                distanceKm: distanceKm,
                intensity: intensity,
                routeNotes: routeNotes,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required DateTime startedAt,
                required int durationMinutes,
                required double distanceKm,
                Value<String> intensity = const Value.absent(),
                Value<String?> routeNotes = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => WalkLogsCompanion.insert(
                id: id,
                petId: petId,
                startedAt: startedAt,
                durationMinutes: durationMinutes,
                distanceKm: distanceKm,
                intensity: intensity,
                routeNotes: routeNotes,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WalkLogsTable, WalkLog>(table),
                  $$WalkLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$WalkLogsTableReferences._petIdTable(
                          db,
                        ),
                        referencedColumn: $$WalkLogsTableReferences
                            ._petIdTable(db)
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

typedef $$WalkLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $WalkLogsTable,
      WalkLog,
      $$WalkLogsTableFilterComposer,
      $$WalkLogsTableOrderingComposer,
      $$WalkLogsTableAnnotationComposer,
      $$WalkLogsTableCreateCompanionBuilder,
      $$WalkLogsTableUpdateCompanionBuilder,
      (WalkLog, $$WalkLogsTableReferences),
      WalkLog,
      PrefetchHooks Function({bool petId})
    >;
typedef $$GroomingPlansTableCreateCompanionBuilder =
    GroomingPlansCompanion Function({
      Value<int> id,
      required int petId,
      required String service,
      required int intervalDays,
      Value<String> coatType,
      Value<DateTime?> lastGroomedAt,
      required DateTime nextDueAt,
      Value<bool> isActive,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$GroomingPlansTableUpdateCompanionBuilder =
    GroomingPlansCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<String> service,
      Value<int> intervalDays,
      Value<String> coatType,
      Value<DateTime?> lastGroomedAt,
      Value<DateTime> nextDueAt,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$GroomingPlansTableReferences
    extends
        BaseReferences<_$PawLogDatabase, $GroomingPlansTable, GroomingPlan> {
  $$GroomingPlansTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('grooming_plans__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GroomingPlansTableFilterComposer
    extends Composer<_$PawLogDatabase, $GroomingPlansTable> {
  $$GroomingPlansTableFilterComposer({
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

  ColumnFilters<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coatType => $composableBuilder(
    column: $table.coatType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastGroomedAt => $composableBuilder(
    column: $table.lastGroomedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GroomingPlansTableOrderingComposer
    extends Composer<_$PawLogDatabase, $GroomingPlansTable> {
  $$GroomingPlansTableOrderingComposer({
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

  ColumnOrderings<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coatType => $composableBuilder(
    column: $table.coatType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastGroomedAt => $composableBuilder(
    column: $table.lastGroomedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GroomingPlansTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $GroomingPlansTable> {
  $$GroomingPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get service =>
      $composableBuilder(column: $table.service, builder: (column) => column);

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coatType =>
      $composableBuilder(column: $table.coatType, builder: (column) => column);

  GeneratedColumn<DateTime> get lastGroomedAt => $composableBuilder(
    column: $table.lastGroomedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextDueAt =>
      $composableBuilder(column: $table.nextDueAt, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GroomingPlansTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $GroomingPlansTable,
          GroomingPlan,
          $$GroomingPlansTableFilterComposer,
          $$GroomingPlansTableOrderingComposer,
          $$GroomingPlansTableAnnotationComposer,
          $$GroomingPlansTableCreateCompanionBuilder,
          $$GroomingPlansTableUpdateCompanionBuilder,
          (GroomingPlan, $$GroomingPlansTableReferences),
          GroomingPlan,
          PrefetchHooks Function({bool petId})
        > {
  $$GroomingPlansTableTableManager(
    _$PawLogDatabase db,
    $GroomingPlansTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GroomingPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GroomingPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GroomingPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<String> service = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<String> coatType = const Value.absent(),
                Value<DateTime?> lastGroomedAt = const Value.absent(),
                Value<DateTime> nextDueAt = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => GroomingPlansCompanion(
                id: id,
                petId: petId,
                service: service,
                intervalDays: intervalDays,
                coatType: coatType,
                lastGroomedAt: lastGroomedAt,
                nextDueAt: nextDueAt,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required String service,
                required int intervalDays,
                Value<String> coatType = const Value.absent(),
                Value<DateTime?> lastGroomedAt = const Value.absent(),
                required DateTime nextDueAt,
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => GroomingPlansCompanion.insert(
                id: id,
                petId: petId,
                service: service,
                intervalDays: intervalDays,
                coatType: coatType,
                lastGroomedAt: lastGroomedAt,
                nextDueAt: nextDueAt,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GroomingPlansTable, GroomingPlan>(table),
                  $$GroomingPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$GroomingPlansTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$GroomingPlansTableReferences
                            ._petIdTable(db)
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

typedef $$GroomingPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $GroomingPlansTable,
      GroomingPlan,
      $$GroomingPlansTableFilterComposer,
      $$GroomingPlansTableOrderingComposer,
      $$GroomingPlansTableAnnotationComposer,
      $$GroomingPlansTableCreateCompanionBuilder,
      $$GroomingPlansTableUpdateCompanionBuilder,
      (GroomingPlan, $$GroomingPlansTableReferences),
      GroomingPlan,
      PrefetchHooks Function({bool petId})
    >;
typedef $$GroomingLogsTableCreateCompanionBuilder =
    GroomingLogsCompanion Function({
      Value<int> id,
      required int petId,
      required DateTime groomedAt,
      required String service,
      Value<double?> cost,
      Value<String?> groomerName,
      Value<DateTime?> nextDueAt,
      Value<String?> notes,
    });
typedef $$GroomingLogsTableUpdateCompanionBuilder =
    GroomingLogsCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<DateTime> groomedAt,
      Value<String> service,
      Value<double?> cost,
      Value<String?> groomerName,
      Value<DateTime?> nextDueAt,
      Value<String?> notes,
    });

final class $$GroomingLogsTableReferences
    extends BaseReferences<_$PawLogDatabase, $GroomingLogsTable, GroomingLog> {
  $$GroomingLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('grooming_logs__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GroomingLogsTableFilterComposer
    extends Composer<_$PawLogDatabase, $GroomingLogsTable> {
  $$GroomingLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get groomedAt => $composableBuilder(
    column: $table.groomedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groomerName => $composableBuilder(
    column: $table.groomerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GroomingLogsTableOrderingComposer
    extends Composer<_$PawLogDatabase, $GroomingLogsTable> {
  $$GroomingLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get groomedAt => $composableBuilder(
    column: $table.groomedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groomerName => $composableBuilder(
    column: $table.groomerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GroomingLogsTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $GroomingLogsTable> {
  $$GroomingLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get groomedAt =>
      $composableBuilder(column: $table.groomedAt, builder: (column) => column);

  GeneratedColumn<String> get service =>
      $composableBuilder(column: $table.service, builder: (column) => column);

  GeneratedColumn<double> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<String> get groomerName => $composableBuilder(
    column: $table.groomerName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextDueAt =>
      $composableBuilder(column: $table.nextDueAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GroomingLogsTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $GroomingLogsTable,
          GroomingLog,
          $$GroomingLogsTableFilterComposer,
          $$GroomingLogsTableOrderingComposer,
          $$GroomingLogsTableAnnotationComposer,
          $$GroomingLogsTableCreateCompanionBuilder,
          $$GroomingLogsTableUpdateCompanionBuilder,
          (GroomingLog, $$GroomingLogsTableReferences),
          GroomingLog,
          PrefetchHooks Function({bool petId})
        > {
  $$GroomingLogsTableTableManager(_$PawLogDatabase db, $GroomingLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GroomingLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GroomingLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GroomingLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<DateTime> groomedAt = const Value.absent(),
                Value<String> service = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                Value<String?> groomerName = const Value.absent(),
                Value<DateTime?> nextDueAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => GroomingLogsCompanion(
                id: id,
                petId: petId,
                groomedAt: groomedAt,
                service: service,
                cost: cost,
                groomerName: groomerName,
                nextDueAt: nextDueAt,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required DateTime groomedAt,
                required String service,
                Value<double?> cost = const Value.absent(),
                Value<String?> groomerName = const Value.absent(),
                Value<DateTime?> nextDueAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => GroomingLogsCompanion.insert(
                id: id,
                petId: petId,
                groomedAt: groomedAt,
                service: service,
                cost: cost,
                groomerName: groomerName,
                nextDueAt: nextDueAt,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GroomingLogsTable, GroomingLog>(table),
                  $$GroomingLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$GroomingLogsTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$GroomingLogsTableReferences
                            ._petIdTable(db)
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

typedef $$GroomingLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $GroomingLogsTable,
      GroomingLog,
      $$GroomingLogsTableFilterComposer,
      $$GroomingLogsTableOrderingComposer,
      $$GroomingLogsTableAnnotationComposer,
      $$GroomingLogsTableCreateCompanionBuilder,
      $$GroomingLogsTableUpdateCompanionBuilder,
      (GroomingLog, $$GroomingLogsTableReferences),
      GroomingLog,
      PrefetchHooks Function({bool petId})
    >;
typedef $$VetAppointmentsTableCreateCompanionBuilder =
    VetAppointmentsCompanion Function({
      Value<int> id,
      required int petId,
      required String title,
      Value<String> visitType,
      required DateTime scheduledAt,
      Value<String?> clinic,
      Value<String?> vetName,
      Value<double?> estimatedCost,
      Value<double?> actualCost,
      Value<String> status,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$VetAppointmentsTableUpdateCompanionBuilder =
    VetAppointmentsCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<String> title,
      Value<String> visitType,
      Value<DateTime> scheduledAt,
      Value<String?> clinic,
      Value<String?> vetName,
      Value<double?> estimatedCost,
      Value<double?> actualCost,
      Value<String> status,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$VetAppointmentsTableReferences
    extends
        BaseReferences<
          _$PawLogDatabase,
          $VetAppointmentsTable,
          VetAppointment
        > {
  $$VetAppointmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('vet_appointments__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VetAppointmentsTableFilterComposer
    extends Composer<_$PawLogDatabase, $VetAppointmentsTable> {
  $$VetAppointmentsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visitType => $composableBuilder(
    column: $table.visitType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clinic => $composableBuilder(
    column: $table.clinic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vetName => $composableBuilder(
    column: $table.vetName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get estimatedCost => $composableBuilder(
    column: $table.estimatedCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get actualCost => $composableBuilder(
    column: $table.actualCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VetAppointmentsTableOrderingComposer
    extends Composer<_$PawLogDatabase, $VetAppointmentsTable> {
  $$VetAppointmentsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visitType => $composableBuilder(
    column: $table.visitType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clinic => $composableBuilder(
    column: $table.clinic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vetName => $composableBuilder(
    column: $table.vetName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get estimatedCost => $composableBuilder(
    column: $table.estimatedCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get actualCost => $composableBuilder(
    column: $table.actualCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VetAppointmentsTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $VetAppointmentsTable> {
  $$VetAppointmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get visitType =>
      $composableBuilder(column: $table.visitType, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clinic =>
      $composableBuilder(column: $table.clinic, builder: (column) => column);

  GeneratedColumn<String> get vetName =>
      $composableBuilder(column: $table.vetName, builder: (column) => column);

  GeneratedColumn<double> get estimatedCost => $composableBuilder(
    column: $table.estimatedCost,
    builder: (column) => column,
  );

  GeneratedColumn<double> get actualCost => $composableBuilder(
    column: $table.actualCost,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VetAppointmentsTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $VetAppointmentsTable,
          VetAppointment,
          $$VetAppointmentsTableFilterComposer,
          $$VetAppointmentsTableOrderingComposer,
          $$VetAppointmentsTableAnnotationComposer,
          $$VetAppointmentsTableCreateCompanionBuilder,
          $$VetAppointmentsTableUpdateCompanionBuilder,
          (VetAppointment, $$VetAppointmentsTableReferences),
          VetAppointment,
          PrefetchHooks Function({bool petId})
        > {
  $$VetAppointmentsTableTableManager(
    _$PawLogDatabase db,
    $VetAppointmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VetAppointmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VetAppointmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VetAppointmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> visitType = const Value.absent(),
                Value<DateTime> scheduledAt = const Value.absent(),
                Value<String?> clinic = const Value.absent(),
                Value<String?> vetName = const Value.absent(),
                Value<double?> estimatedCost = const Value.absent(),
                Value<double?> actualCost = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => VetAppointmentsCompanion(
                id: id,
                petId: petId,
                title: title,
                visitType: visitType,
                scheduledAt: scheduledAt,
                clinic: clinic,
                vetName: vetName,
                estimatedCost: estimatedCost,
                actualCost: actualCost,
                status: status,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required String title,
                Value<String> visitType = const Value.absent(),
                required DateTime scheduledAt,
                Value<String?> clinic = const Value.absent(),
                Value<String?> vetName = const Value.absent(),
                Value<double?> estimatedCost = const Value.absent(),
                Value<double?> actualCost = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => VetAppointmentsCompanion.insert(
                id: id,
                petId: petId,
                title: title,
                visitType: visitType,
                scheduledAt: scheduledAt,
                clinic: clinic,
                vetName: vetName,
                estimatedCost: estimatedCost,
                actualCost: actualCost,
                status: status,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VetAppointmentsTable, VetAppointment>(table),
                  $$VetAppointmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$VetAppointmentsTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$VetAppointmentsTableReferences
                            ._petIdTable(db)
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

typedef $$VetAppointmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $VetAppointmentsTable,
      VetAppointment,
      $$VetAppointmentsTableFilterComposer,
      $$VetAppointmentsTableOrderingComposer,
      $$VetAppointmentsTableAnnotationComposer,
      $$VetAppointmentsTableCreateCompanionBuilder,
      $$VetAppointmentsTableUpdateCompanionBuilder,
      (VetAppointment, $$VetAppointmentsTableReferences),
      VetAppointment,
      PrefetchHooks Function({bool petId})
    >;
typedef $$CostEntriesTableCreateCompanionBuilder =
    CostEntriesCompanion Function({
      Value<int> id,
      required int petId,
      required String category,
      required double amount,
      required DateTime spentAt,
      Value<String?> notes,
    });
typedef $$CostEntriesTableUpdateCompanionBuilder =
    CostEntriesCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<String> category,
      Value<double> amount,
      Value<DateTime> spentAt,
      Value<String?> notes,
    });

final class $$CostEntriesTableReferences
    extends BaseReferences<_$PawLogDatabase, $CostEntriesTable, CostEntry> {
  $$CostEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('cost_entries__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CostEntriesTableFilterComposer
    extends Composer<_$PawLogDatabase, $CostEntriesTable> {
  $$CostEntriesTableFilterComposer({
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CostEntriesTableOrderingComposer
    extends Composer<_$PawLogDatabase, $CostEntriesTable> {
  $$CostEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CostEntriesTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $CostEntriesTable> {
  $$CostEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get spentAt =>
      $composableBuilder(column: $table.spentAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CostEntriesTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $CostEntriesTable,
          CostEntry,
          $$CostEntriesTableFilterComposer,
          $$CostEntriesTableOrderingComposer,
          $$CostEntriesTableAnnotationComposer,
          $$CostEntriesTableCreateCompanionBuilder,
          $$CostEntriesTableUpdateCompanionBuilder,
          (CostEntry, $$CostEntriesTableReferences),
          CostEntry,
          PrefetchHooks Function({bool petId})
        > {
  $$CostEntriesTableTableManager(_$PawLogDatabase db, $CostEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CostEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CostEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CostEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<DateTime> spentAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => CostEntriesCompanion(
                id: id,
                petId: petId,
                category: category,
                amount: amount,
                spentAt: spentAt,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required String category,
                required double amount,
                required DateTime spentAt,
                Value<String?> notes = const Value.absent(),
              }) => CostEntriesCompanion.insert(
                id: id,
                petId: petId,
                category: category,
                amount: amount,
                spentAt: spentAt,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CostEntriesTable, CostEntry>(table),
                  $$CostEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$CostEntriesTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$CostEntriesTableReferences
                            ._petIdTable(db)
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

typedef $$CostEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $CostEntriesTable,
      CostEntry,
      $$CostEntriesTableFilterComposer,
      $$CostEntriesTableOrderingComposer,
      $$CostEntriesTableAnnotationComposer,
      $$CostEntriesTableCreateCompanionBuilder,
      $$CostEntriesTableUpdateCompanionBuilder,
      (CostEntry, $$CostEntriesTableReferences),
      CostEntry,
      PrefetchHooks Function({bool petId})
    >;
typedef $$SymptomEntriesTableCreateCompanionBuilder =
    SymptomEntriesCompanion Function({
      Value<int> id,
      required int petId,
      required DateTime observedAt,
      required String symptom,
      Value<String> severity,
      Value<String> appetite,
      Value<String> energy,
      Value<double?> temperatureC,
      Value<bool> vetContacted,
      Value<String?> notes,
    });
typedef $$SymptomEntriesTableUpdateCompanionBuilder =
    SymptomEntriesCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<DateTime> observedAt,
      Value<String> symptom,
      Value<String> severity,
      Value<String> appetite,
      Value<String> energy,
      Value<double?> temperatureC,
      Value<bool> vetContacted,
      Value<String?> notes,
    });

final class $$SymptomEntriesTableReferences
    extends
        BaseReferences<_$PawLogDatabase, $SymptomEntriesTable, SymptomEntry> {
  $$SymptomEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('symptom_entries__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SymptomEntriesTableFilterComposer
    extends Composer<_$PawLogDatabase, $SymptomEntriesTable> {
  $$SymptomEntriesTableFilterComposer({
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

  ColumnFilters<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symptom => $composableBuilder(
    column: $table.symptom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appetite => $composableBuilder(
    column: $table.appetite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get vetContacted => $composableBuilder(
    column: $table.vetContacted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SymptomEntriesTableOrderingComposer
    extends Composer<_$PawLogDatabase, $SymptomEntriesTable> {
  $$SymptomEntriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symptom => $composableBuilder(
    column: $table.symptom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appetite => $composableBuilder(
    column: $table.appetite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get vetContacted => $composableBuilder(
    column: $table.vetContacted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SymptomEntriesTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $SymptomEntriesTable> {
  $$SymptomEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get symptom =>
      $composableBuilder(column: $table.symptom, builder: (column) => column);

  GeneratedColumn<String> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<String> get appetite =>
      $composableBuilder(column: $table.appetite, builder: (column) => column);

  GeneratedColumn<String> get energy =>
      $composableBuilder(column: $table.energy, builder: (column) => column);

  GeneratedColumn<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get vetContacted => $composableBuilder(
    column: $table.vetContacted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SymptomEntriesTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $SymptomEntriesTable,
          SymptomEntry,
          $$SymptomEntriesTableFilterComposer,
          $$SymptomEntriesTableOrderingComposer,
          $$SymptomEntriesTableAnnotationComposer,
          $$SymptomEntriesTableCreateCompanionBuilder,
          $$SymptomEntriesTableUpdateCompanionBuilder,
          (SymptomEntry, $$SymptomEntriesTableReferences),
          SymptomEntry,
          PrefetchHooks Function({bool petId})
        > {
  $$SymptomEntriesTableTableManager(
    _$PawLogDatabase db,
    $SymptomEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SymptomEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SymptomEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SymptomEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<DateTime> observedAt = const Value.absent(),
                Value<String> symptom = const Value.absent(),
                Value<String> severity = const Value.absent(),
                Value<String> appetite = const Value.absent(),
                Value<String> energy = const Value.absent(),
                Value<double?> temperatureC = const Value.absent(),
                Value<bool> vetContacted = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => SymptomEntriesCompanion(
                id: id,
                petId: petId,
                observedAt: observedAt,
                symptom: symptom,
                severity: severity,
                appetite: appetite,
                energy: energy,
                temperatureC: temperatureC,
                vetContacted: vetContacted,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required DateTime observedAt,
                required String symptom,
                Value<String> severity = const Value.absent(),
                Value<String> appetite = const Value.absent(),
                Value<String> energy = const Value.absent(),
                Value<double?> temperatureC = const Value.absent(),
                Value<bool> vetContacted = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => SymptomEntriesCompanion.insert(
                id: id,
                petId: petId,
                observedAt: observedAt,
                symptom: symptom,
                severity: severity,
                appetite: appetite,
                energy: energy,
                temperatureC: temperatureC,
                vetContacted: vetContacted,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SymptomEntriesTable, SymptomEntry>(table),
                  $$SymptomEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$SymptomEntriesTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$SymptomEntriesTableReferences
                            ._petIdTable(db)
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

typedef $$SymptomEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $SymptomEntriesTable,
      SymptomEntry,
      $$SymptomEntriesTableFilterComposer,
      $$SymptomEntriesTableOrderingComposer,
      $$SymptomEntriesTableAnnotationComposer,
      $$SymptomEntriesTableCreateCompanionBuilder,
      $$SymptomEntriesTableUpdateCompanionBuilder,
      (SymptomEntry, $$SymptomEntriesTableReferences),
      SymptomEntry,
      PrefetchHooks Function({bool petId})
    >;
typedef $$TrainingGoalsTableCreateCompanionBuilder =
    TrainingGoalsCompanion Function({
      Value<int> id,
      required int petId,
      required String skill,
      Value<String> category,
      Value<String> targetLevel,
      Value<DateTime?> targetDate,
      Value<String> currentLevel,
      Value<bool> isActive,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$TrainingGoalsTableUpdateCompanionBuilder =
    TrainingGoalsCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<String> skill,
      Value<String> category,
      Value<String> targetLevel,
      Value<DateTime?> targetDate,
      Value<String> currentLevel,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$TrainingGoalsTableReferences
    extends
        BaseReferences<_$PawLogDatabase, $TrainingGoalsTable, TrainingGoal> {
  $$TrainingGoalsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('training_goals__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrainingGoalsTableFilterComposer
    extends Composer<_$PawLogDatabase, $TrainingGoalsTable> {
  $$TrainingGoalsTableFilterComposer({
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

  ColumnFilters<String> get skill => $composableBuilder(
    column: $table.skill,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetLevel => $composableBuilder(
    column: $table.targetLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentLevel => $composableBuilder(
    column: $table.currentLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrainingGoalsTableOrderingComposer
    extends Composer<_$PawLogDatabase, $TrainingGoalsTable> {
  $$TrainingGoalsTableOrderingComposer({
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

  ColumnOrderings<String> get skill => $composableBuilder(
    column: $table.skill,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetLevel => $composableBuilder(
    column: $table.targetLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentLevel => $composableBuilder(
    column: $table.currentLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrainingGoalsTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $TrainingGoalsTable> {
  $$TrainingGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get skill =>
      $composableBuilder(column: $table.skill, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get targetLevel => $composableBuilder(
    column: $table.targetLevel,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currentLevel => $composableBuilder(
    column: $table.currentLevel,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrainingGoalsTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $TrainingGoalsTable,
          TrainingGoal,
          $$TrainingGoalsTableFilterComposer,
          $$TrainingGoalsTableOrderingComposer,
          $$TrainingGoalsTableAnnotationComposer,
          $$TrainingGoalsTableCreateCompanionBuilder,
          $$TrainingGoalsTableUpdateCompanionBuilder,
          (TrainingGoal, $$TrainingGoalsTableReferences),
          TrainingGoal,
          PrefetchHooks Function({bool petId})
        > {
  $$TrainingGoalsTableTableManager(
    _$PawLogDatabase db,
    $TrainingGoalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrainingGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrainingGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrainingGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<String> skill = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> targetLevel = const Value.absent(),
                Value<DateTime?> targetDate = const Value.absent(),
                Value<String> currentLevel = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TrainingGoalsCompanion(
                id: id,
                petId: petId,
                skill: skill,
                category: category,
                targetLevel: targetLevel,
                targetDate: targetDate,
                currentLevel: currentLevel,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required String skill,
                Value<String> category = const Value.absent(),
                Value<String> targetLevel = const Value.absent(),
                Value<DateTime?> targetDate = const Value.absent(),
                Value<String> currentLevel = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => TrainingGoalsCompanion.insert(
                id: id,
                petId: petId,
                skill: skill,
                category: category,
                targetLevel: targetLevel,
                targetDate: targetDate,
                currentLevel: currentLevel,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrainingGoalsTable, TrainingGoal>(table),
                  $$TrainingGoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$TrainingGoalsTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$TrainingGoalsTableReferences
                            ._petIdTable(db)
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

typedef $$TrainingGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $TrainingGoalsTable,
      TrainingGoal,
      $$TrainingGoalsTableFilterComposer,
      $$TrainingGoalsTableOrderingComposer,
      $$TrainingGoalsTableAnnotationComposer,
      $$TrainingGoalsTableCreateCompanionBuilder,
      $$TrainingGoalsTableUpdateCompanionBuilder,
      (TrainingGoal, $$TrainingGoalsTableReferences),
      TrainingGoal,
      PrefetchHooks Function({bool petId})
    >;
typedef $$TrainingEntriesTableCreateCompanionBuilder =
    TrainingEntriesCompanion Function({
      Value<int> id,
      required int petId,
      required DateTime trainedAt,
      required String skill,
      Value<String> category,
      required int durationMinutes,
      Value<double> successRate,
      Value<bool> isMilestone,
      Value<String?> notes,
    });
typedef $$TrainingEntriesTableUpdateCompanionBuilder =
    TrainingEntriesCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<DateTime> trainedAt,
      Value<String> skill,
      Value<String> category,
      Value<int> durationMinutes,
      Value<double> successRate,
      Value<bool> isMilestone,
      Value<String?> notes,
    });

final class $$TrainingEntriesTableReferences
    extends
        BaseReferences<_$PawLogDatabase, $TrainingEntriesTable, TrainingEntry> {
  $$TrainingEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('training_entries__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrainingEntriesTableFilterComposer
    extends Composer<_$PawLogDatabase, $TrainingEntriesTable> {
  $$TrainingEntriesTableFilterComposer({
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

  ColumnFilters<DateTime> get trainedAt => $composableBuilder(
    column: $table.trainedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skill => $composableBuilder(
    column: $table.skill,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get successRate => $composableBuilder(
    column: $table.successRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMilestone => $composableBuilder(
    column: $table.isMilestone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrainingEntriesTableOrderingComposer
    extends Composer<_$PawLogDatabase, $TrainingEntriesTable> {
  $$TrainingEntriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get trainedAt => $composableBuilder(
    column: $table.trainedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skill => $composableBuilder(
    column: $table.skill,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get successRate => $composableBuilder(
    column: $table.successRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMilestone => $composableBuilder(
    column: $table.isMilestone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrainingEntriesTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $TrainingEntriesTable> {
  $$TrainingEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get trainedAt =>
      $composableBuilder(column: $table.trainedAt, builder: (column) => column);

  GeneratedColumn<String> get skill =>
      $composableBuilder(column: $table.skill, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get successRate => $composableBuilder(
    column: $table.successRate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMilestone => $composableBuilder(
    column: $table.isMilestone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrainingEntriesTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $TrainingEntriesTable,
          TrainingEntry,
          $$TrainingEntriesTableFilterComposer,
          $$TrainingEntriesTableOrderingComposer,
          $$TrainingEntriesTableAnnotationComposer,
          $$TrainingEntriesTableCreateCompanionBuilder,
          $$TrainingEntriesTableUpdateCompanionBuilder,
          (TrainingEntry, $$TrainingEntriesTableReferences),
          TrainingEntry,
          PrefetchHooks Function({bool petId})
        > {
  $$TrainingEntriesTableTableManager(
    _$PawLogDatabase db,
    $TrainingEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrainingEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrainingEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrainingEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<DateTime> trainedAt = const Value.absent(),
                Value<String> skill = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<double> successRate = const Value.absent(),
                Value<bool> isMilestone = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => TrainingEntriesCompanion(
                id: id,
                petId: petId,
                trainedAt: trainedAt,
                skill: skill,
                category: category,
                durationMinutes: durationMinutes,
                successRate: successRate,
                isMilestone: isMilestone,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required DateTime trainedAt,
                required String skill,
                Value<String> category = const Value.absent(),
                required int durationMinutes,
                Value<double> successRate = const Value.absent(),
                Value<bool> isMilestone = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => TrainingEntriesCompanion.insert(
                id: id,
                petId: petId,
                trainedAt: trainedAt,
                skill: skill,
                category: category,
                durationMinutes: durationMinutes,
                successRate: successRate,
                isMilestone: isMilestone,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrainingEntriesTable, TrainingEntry>(table),
                  $$TrainingEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$TrainingEntriesTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$TrainingEntriesTableReferences
                            ._petIdTable(db)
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

typedef $$TrainingEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $TrainingEntriesTable,
      TrainingEntry,
      $$TrainingEntriesTableFilterComposer,
      $$TrainingEntriesTableOrderingComposer,
      $$TrainingEntriesTableAnnotationComposer,
      $$TrainingEntriesTableCreateCompanionBuilder,
      $$TrainingEntriesTableUpdateCompanionBuilder,
      (TrainingEntry, $$TrainingEntriesTableReferences),
      TrainingEntry,
      PrefetchHooks Function({bool petId})
    >;
typedef $$PetDocumentsTableCreateCompanionBuilder =
    PetDocumentsCompanion Function({
      Value<int> id,
      required int petId,
      required String title,
      Value<String> category,
      Value<DateTime?> issuedAt,
      Value<DateTime?> expiresAt,
      Value<String?> referenceNumber,
      Value<String?> issuer,
      Value<String?> filePath,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$PetDocumentsTableUpdateCompanionBuilder =
    PetDocumentsCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<String> title,
      Value<String> category,
      Value<DateTime?> issuedAt,
      Value<DateTime?> expiresAt,
      Value<String?> referenceNumber,
      Value<String?> issuer,
      Value<String?> filePath,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$PetDocumentsTableReferences
    extends BaseReferences<_$PawLogDatabase, $PetDocumentsTable, PetDocument> {
  $$PetDocumentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('pet_documents__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PetDocumentsTableFilterComposer
    extends Composer<_$PawLogDatabase, $PetDocumentsTable> {
  $$PetDocumentsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get issuedAt => $composableBuilder(
    column: $table.issuedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get issuer => $composableBuilder(
    column: $table.issuer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PetDocumentsTableOrderingComposer
    extends Composer<_$PawLogDatabase, $PetDocumentsTable> {
  $$PetDocumentsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get issuedAt => $composableBuilder(
    column: $table.issuedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get issuer => $composableBuilder(
    column: $table.issuer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PetDocumentsTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $PetDocumentsTable> {
  $$PetDocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get issuedAt =>
      $composableBuilder(column: $table.issuedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get issuer =>
      $composableBuilder(column: $table.issuer, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PetDocumentsTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $PetDocumentsTable,
          PetDocument,
          $$PetDocumentsTableFilterComposer,
          $$PetDocumentsTableOrderingComposer,
          $$PetDocumentsTableAnnotationComposer,
          $$PetDocumentsTableCreateCompanionBuilder,
          $$PetDocumentsTableUpdateCompanionBuilder,
          (PetDocument, $$PetDocumentsTableReferences),
          PetDocument,
          PrefetchHooks Function({bool petId})
        > {
  $$PetDocumentsTableTableManager(_$PawLogDatabase db, $PetDocumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PetDocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PetDocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PetDocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<DateTime?> issuedAt = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<String?> referenceNumber = const Value.absent(),
                Value<String?> issuer = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PetDocumentsCompanion(
                id: id,
                petId: petId,
                title: title,
                category: category,
                issuedAt: issuedAt,
                expiresAt: expiresAt,
                referenceNumber: referenceNumber,
                issuer: issuer,
                filePath: filePath,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required String title,
                Value<String> category = const Value.absent(),
                Value<DateTime?> issuedAt = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<String?> referenceNumber = const Value.absent(),
                Value<String?> issuer = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => PetDocumentsCompanion.insert(
                id: id,
                petId: petId,
                title: title,
                category: category,
                issuedAt: issuedAt,
                expiresAt: expiresAt,
                referenceNumber: referenceNumber,
                issuer: issuer,
                filePath: filePath,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PetDocumentsTable, PetDocument>(table),
                  $$PetDocumentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$PetDocumentsTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$PetDocumentsTableReferences
                            ._petIdTable(db)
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

typedef $$PetDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $PetDocumentsTable,
      PetDocument,
      $$PetDocumentsTableFilterComposer,
      $$PetDocumentsTableOrderingComposer,
      $$PetDocumentsTableAnnotationComposer,
      $$PetDocumentsTableCreateCompanionBuilder,
      $$PetDocumentsTableUpdateCompanionBuilder,
      (PetDocument, $$PetDocumentsTableReferences),
      PetDocument,
      PrefetchHooks Function({bool petId})
    >;
typedef $$SavedFiltersTableCreateCompanionBuilder =
    SavedFiltersCompanion Function({
      Value<int> id,
      required String name,
      Value<String> query,
      Value<String?> species,
      Value<String> sortKey,
      Value<bool> onlyOverdue,
      Value<bool> includeArchived,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$SavedFiltersTableUpdateCompanionBuilder =
    SavedFiltersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> query,
      Value<String?> species,
      Value<String> sortKey,
      Value<bool> onlyOverdue,
      Value<bool> includeArchived,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$SavedFiltersTableFilterComposer
    extends Composer<_$PawLogDatabase, $SavedFiltersTable> {
  $$SavedFiltersTableFilterComposer({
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

  ColumnFilters<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sortKey => $composableBuilder(
    column: $table.sortKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onlyOverdue => $composableBuilder(
    column: $table.onlyOverdue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get includeArchived => $composableBuilder(
    column: $table.includeArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedFiltersTableOrderingComposer
    extends Composer<_$PawLogDatabase, $SavedFiltersTable> {
  $$SavedFiltersTableOrderingComposer({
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

  ColumnOrderings<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sortKey => $composableBuilder(
    column: $table.sortKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onlyOverdue => $composableBuilder(
    column: $table.onlyOverdue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get includeArchived => $composableBuilder(
    column: $table.includeArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedFiltersTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $SavedFiltersTable> {
  $$SavedFiltersTableAnnotationComposer({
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

  GeneratedColumn<String> get query =>
      $composableBuilder(column: $table.query, builder: (column) => column);

  GeneratedColumn<String> get species =>
      $composableBuilder(column: $table.species, builder: (column) => column);

  GeneratedColumn<String> get sortKey =>
      $composableBuilder(column: $table.sortKey, builder: (column) => column);

  GeneratedColumn<bool> get onlyOverdue => $composableBuilder(
    column: $table.onlyOverdue,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get includeArchived => $composableBuilder(
    column: $table.includeArchived,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SavedFiltersTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $SavedFiltersTable,
          SavedFilter,
          $$SavedFiltersTableFilterComposer,
          $$SavedFiltersTableOrderingComposer,
          $$SavedFiltersTableAnnotationComposer,
          $$SavedFiltersTableCreateCompanionBuilder,
          $$SavedFiltersTableUpdateCompanionBuilder,
          (
            SavedFilter,
            BaseReferences<_$PawLogDatabase, $SavedFiltersTable, SavedFilter>,
          ),
          SavedFilter,
          PrefetchHooks Function()
        > {
  $$SavedFiltersTableTableManager(_$PawLogDatabase db, $SavedFiltersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedFiltersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedFiltersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedFiltersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> query = const Value.absent(),
                Value<String?> species = const Value.absent(),
                Value<String> sortKey = const Value.absent(),
                Value<bool> onlyOverdue = const Value.absent(),
                Value<bool> includeArchived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SavedFiltersCompanion(
                id: id,
                name: name,
                query: query,
                species: species,
                sortKey: sortKey,
                onlyOverdue: onlyOverdue,
                includeArchived: includeArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> query = const Value.absent(),
                Value<String?> species = const Value.absent(),
                Value<String> sortKey = const Value.absent(),
                Value<bool> onlyOverdue = const Value.absent(),
                Value<bool> includeArchived = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => SavedFiltersCompanion.insert(
                id: id,
                name: name,
                query: query,
                species: species,
                sortKey: sortKey,
                onlyOverdue: onlyOverdue,
                includeArchived: includeArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedFiltersTable, SavedFilter>(table),
                  BaseReferences<
                    _$PawLogDatabase,
                    $SavedFiltersTable,
                    SavedFilter
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedFiltersTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $SavedFiltersTable,
      SavedFilter,
      $$SavedFiltersTableFilterComposer,
      $$SavedFiltersTableOrderingComposer,
      $$SavedFiltersTableAnnotationComposer,
      $$SavedFiltersTableCreateCompanionBuilder,
      $$SavedFiltersTableUpdateCompanionBuilder,
      (
        SavedFilter,
        BaseReferences<_$PawLogDatabase, $SavedFiltersTable, SavedFilter>,
      ),
      SavedFilter,
      PrefetchHooks Function()
    >;
typedef $$PhotoEntriesTableCreateCompanionBuilder =
    PhotoEntriesCompanion Function({
      Value<int> id,
      required int petId,
      required String photoPath,
      required DateTime takenAt,
      Value<String?> caption,
      Value<String?> milestone,
    });
typedef $$PhotoEntriesTableUpdateCompanionBuilder =
    PhotoEntriesCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<String> photoPath,
      Value<DateTime> takenAt,
      Value<String?> caption,
      Value<String?> milestone,
    });

final class $$PhotoEntriesTableReferences
    extends BaseReferences<_$PawLogDatabase, $PhotoEntriesTable, PhotoEntry> {
  $$PhotoEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('photo_entries__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PhotoEntriesTableFilterComposer
    extends Composer<_$PawLogDatabase, $PhotoEntriesTable> {
  $$PhotoEntriesTableFilterComposer({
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

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get milestone => $composableBuilder(
    column: $table.milestone,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhotoEntriesTableOrderingComposer
    extends Composer<_$PawLogDatabase, $PhotoEntriesTable> {
  $$PhotoEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get milestone => $composableBuilder(
    column: $table.milestone,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhotoEntriesTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $PhotoEntriesTable> {
  $$PhotoEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

  GeneratedColumn<String> get milestone =>
      $composableBuilder(column: $table.milestone, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhotoEntriesTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $PhotoEntriesTable,
          PhotoEntry,
          $$PhotoEntriesTableFilterComposer,
          $$PhotoEntriesTableOrderingComposer,
          $$PhotoEntriesTableAnnotationComposer,
          $$PhotoEntriesTableCreateCompanionBuilder,
          $$PhotoEntriesTableUpdateCompanionBuilder,
          (PhotoEntry, $$PhotoEntriesTableReferences),
          PhotoEntry,
          PrefetchHooks Function({bool petId})
        > {
  $$PhotoEntriesTableTableManager(_$PawLogDatabase db, $PhotoEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhotoEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhotoEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhotoEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<String> photoPath = const Value.absent(),
                Value<DateTime> takenAt = const Value.absent(),
                Value<String?> caption = const Value.absent(),
                Value<String?> milestone = const Value.absent(),
              }) => PhotoEntriesCompanion(
                id: id,
                petId: petId,
                photoPath: photoPath,
                takenAt: takenAt,
                caption: caption,
                milestone: milestone,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required String photoPath,
                required DateTime takenAt,
                Value<String?> caption = const Value.absent(),
                Value<String?> milestone = const Value.absent(),
              }) => PhotoEntriesCompanion.insert(
                id: id,
                petId: petId,
                photoPath: photoPath,
                takenAt: takenAt,
                caption: caption,
                milestone: milestone,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhotoEntriesTable, PhotoEntry>(table),
                  $$PhotoEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$PhotoEntriesTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$PhotoEntriesTableReferences
                            ._petIdTable(db)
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

typedef $$PhotoEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $PhotoEntriesTable,
      PhotoEntry,
      $$PhotoEntriesTableFilterComposer,
      $$PhotoEntriesTableOrderingComposer,
      $$PhotoEntriesTableAnnotationComposer,
      $$PhotoEntriesTableCreateCompanionBuilder,
      $$PhotoEntriesTableUpdateCompanionBuilder,
      (PhotoEntry, $$PhotoEntriesTableReferences),
      PhotoEntry,
      PrefetchHooks Function({bool petId})
    >;
typedef $$WeightGoalsTableCreateCompanionBuilder =
    WeightGoalsCompanion Function({
      Value<int> id,
      required int petId,
      required double targetWeightKg,
      Value<DateTime?> targetDate,
      required double startWeightKg,
      required DateTime createdAt,
      Value<bool> isActive,
    });
typedef $$WeightGoalsTableUpdateCompanionBuilder =
    WeightGoalsCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<double> targetWeightKg,
      Value<DateTime?> targetDate,
      Value<double> startWeightKg,
      Value<DateTime> createdAt,
      Value<bool> isActive,
    });

final class $$WeightGoalsTableReferences
    extends BaseReferences<_$PawLogDatabase, $WeightGoalsTable, WeightGoal> {
  $$WeightGoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('weight_goals__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WeightGoalsTableFilterComposer
    extends Composer<_$PawLogDatabase, $WeightGoalsTable> {
  $$WeightGoalsTableFilterComposer({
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

  ColumnFilters<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startWeightKg => $composableBuilder(
    column: $table.startWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WeightGoalsTableOrderingComposer
    extends Composer<_$PawLogDatabase, $WeightGoalsTable> {
  $$WeightGoalsTableOrderingComposer({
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

  ColumnOrderings<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startWeightKg => $composableBuilder(
    column: $table.startWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WeightGoalsTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $WeightGoalsTable> {
  $$WeightGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get startWeightKg => $composableBuilder(
    column: $table.startWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WeightGoalsTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $WeightGoalsTable,
          WeightGoal,
          $$WeightGoalsTableFilterComposer,
          $$WeightGoalsTableOrderingComposer,
          $$WeightGoalsTableAnnotationComposer,
          $$WeightGoalsTableCreateCompanionBuilder,
          $$WeightGoalsTableUpdateCompanionBuilder,
          (WeightGoal, $$WeightGoalsTableReferences),
          WeightGoal,
          PrefetchHooks Function({bool petId})
        > {
  $$WeightGoalsTableTableManager(_$PawLogDatabase db, $WeightGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<double> targetWeightKg = const Value.absent(),
                Value<DateTime?> targetDate = const Value.absent(),
                Value<double> startWeightKg = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
              }) => WeightGoalsCompanion(
                id: id,
                petId: petId,
                targetWeightKg: targetWeightKg,
                targetDate: targetDate,
                startWeightKg: startWeightKg,
                createdAt: createdAt,
                isActive: isActive,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required double targetWeightKg,
                Value<DateTime?> targetDate = const Value.absent(),
                required double startWeightKg,
                required DateTime createdAt,
                Value<bool> isActive = const Value.absent(),
              }) => WeightGoalsCompanion.insert(
                id: id,
                petId: petId,
                targetWeightKg: targetWeightKg,
                targetDate: targetDate,
                startWeightKg: startWeightKg,
                createdAt: createdAt,
                isActive: isActive,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeightGoalsTable, WeightGoal>(table),
                  $$WeightGoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$WeightGoalsTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$WeightGoalsTableReferences
                            ._petIdTable(db)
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

typedef $$WeightGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $WeightGoalsTable,
      WeightGoal,
      $$WeightGoalsTableFilterComposer,
      $$WeightGoalsTableOrderingComposer,
      $$WeightGoalsTableAnnotationComposer,
      $$WeightGoalsTableCreateCompanionBuilder,
      $$WeightGoalsTableUpdateCompanionBuilder,
      (WeightGoal, $$WeightGoalsTableReferences),
      WeightGoal,
      PrefetchHooks Function({bool petId})
    >;
typedef $$BodyConditionEntriesTableCreateCompanionBuilder =
    BodyConditionEntriesCompanion Function({
      Value<int> id,
      required int petId,
      required DateTime recordedAt,
      required int score,
      Value<String?> notes,
    });
typedef $$BodyConditionEntriesTableUpdateCompanionBuilder =
    BodyConditionEntriesCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<DateTime> recordedAt,
      Value<int> score,
      Value<String?> notes,
    });

final class $$BodyConditionEntriesTableReferences
    extends
        BaseReferences<
          _$PawLogDatabase,
          $BodyConditionEntriesTable,
          BodyConditionEntry
        > {
  $$BodyConditionEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetsTable _petIdTable(_$PawLogDatabase db) =>
      db.pets.createAlias('body_condition_entries__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BodyConditionEntriesTableFilterComposer
    extends Composer<_$PawLogDatabase, $BodyConditionEntriesTable> {
  $$BodyConditionEntriesTableFilterComposer({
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

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BodyConditionEntriesTableOrderingComposer
    extends Composer<_$PawLogDatabase, $BodyConditionEntriesTable> {
  $$BodyConditionEntriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BodyConditionEntriesTableAnnotationComposer
    extends Composer<_$PawLogDatabase, $BodyConditionEntriesTable> {
  $$BodyConditionEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BodyConditionEntriesTableTableManager
    extends
        RootTableManager<
          _$PawLogDatabase,
          $BodyConditionEntriesTable,
          BodyConditionEntry,
          $$BodyConditionEntriesTableFilterComposer,
          $$BodyConditionEntriesTableOrderingComposer,
          $$BodyConditionEntriesTableAnnotationComposer,
          $$BodyConditionEntriesTableCreateCompanionBuilder,
          $$BodyConditionEntriesTableUpdateCompanionBuilder,
          (BodyConditionEntry, $$BodyConditionEntriesTableReferences),
          BodyConditionEntry,
          PrefetchHooks Function({bool petId})
        > {
  $$BodyConditionEntriesTableTableManager(
    _$PawLogDatabase db,
    $BodyConditionEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyConditionEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyConditionEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BodyConditionEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => BodyConditionEntriesCompanion(
                id: id,
                petId: petId,
                recordedAt: recordedAt,
                score: score,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required DateTime recordedAt,
                required int score,
                Value<String?> notes = const Value.absent(),
              }) => BodyConditionEntriesCompanion.insert(
                id: id,
                petId: petId,
                recordedAt: recordedAt,
                score: score,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BodyConditionEntriesTable, BodyConditionEntry>(
                    table,
                  ),
                  $$BodyConditionEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$BodyConditionEntriesTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$BodyConditionEntriesTableReferences
                            ._petIdTable(db)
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

typedef $$BodyConditionEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$PawLogDatabase,
      $BodyConditionEntriesTable,
      BodyConditionEntry,
      $$BodyConditionEntriesTableFilterComposer,
      $$BodyConditionEntriesTableOrderingComposer,
      $$BodyConditionEntriesTableAnnotationComposer,
      $$BodyConditionEntriesTableCreateCompanionBuilder,
      $$BodyConditionEntriesTableUpdateCompanionBuilder,
      (BodyConditionEntry, $$BodyConditionEntriesTableReferences),
      BodyConditionEntry,
      PrefetchHooks Function({bool petId})
    >;

class $PawLogDatabaseManager {
  final _$PawLogDatabase _db;
  $PawLogDatabaseManager(this._db);
  $$PetsTableTableManager get pets => $$PetsTableTableManager(_db, _db.pets);
  $$CareSchedulesTableTableManager get careSchedules =>
      $$CareSchedulesTableTableManager(_db, _db.careSchedules);
  $$CareLogsTableTableManager get careLogs =>
      $$CareLogsTableTableManager(_db, _db.careLogs);
  $$WeightEntriesTableTableManager get weightEntries =>
      $$WeightEntriesTableTableManager(_db, _db.weightEntries);
  $$VetRecordsTableTableManager get vetRecords =>
      $$VetRecordsTableTableManager(_db, _db.vetRecords);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$MedicationPlansTableTableManager get medicationPlans =>
      $$MedicationPlansTableTableManager(_db, _db.medicationPlans);
  $$MedicationDosesTableTableManager get medicationDoses =>
      $$MedicationDosesTableTableManager(_db, _db.medicationDoses);
  $$FeedingPlansTableTableManager get feedingPlans =>
      $$FeedingPlansTableTableManager(_db, _db.feedingPlans);
  $$MealLogsTableTableManager get mealLogs =>
      $$MealLogsTableTableManager(_db, _db.mealLogs);
  $$WalkGoalsTableTableManager get walkGoals =>
      $$WalkGoalsTableTableManager(_db, _db.walkGoals);
  $$WalkLogsTableTableManager get walkLogs =>
      $$WalkLogsTableTableManager(_db, _db.walkLogs);
  $$GroomingPlansTableTableManager get groomingPlans =>
      $$GroomingPlansTableTableManager(_db, _db.groomingPlans);
  $$GroomingLogsTableTableManager get groomingLogs =>
      $$GroomingLogsTableTableManager(_db, _db.groomingLogs);
  $$VetAppointmentsTableTableManager get vetAppointments =>
      $$VetAppointmentsTableTableManager(_db, _db.vetAppointments);
  $$CostEntriesTableTableManager get costEntries =>
      $$CostEntriesTableTableManager(_db, _db.costEntries);
  $$SymptomEntriesTableTableManager get symptomEntries =>
      $$SymptomEntriesTableTableManager(_db, _db.symptomEntries);
  $$TrainingGoalsTableTableManager get trainingGoals =>
      $$TrainingGoalsTableTableManager(_db, _db.trainingGoals);
  $$TrainingEntriesTableTableManager get trainingEntries =>
      $$TrainingEntriesTableTableManager(_db, _db.trainingEntries);
  $$PetDocumentsTableTableManager get petDocuments =>
      $$PetDocumentsTableTableManager(_db, _db.petDocuments);
  $$SavedFiltersTableTableManager get savedFilters =>
      $$SavedFiltersTableTableManager(_db, _db.savedFilters);
  $$PhotoEntriesTableTableManager get photoEntries =>
      $$PhotoEntriesTableTableManager(_db, _db.photoEntries);
  $$WeightGoalsTableTableManager get weightGoals =>
      $$WeightGoalsTableTableManager(_db, _db.weightGoals);
  $$BodyConditionEntriesTableTableManager get bodyConditionEntries =>
      $$BodyConditionEntriesTableTableManager(_db, _db.bodyConditionEntries);
}
