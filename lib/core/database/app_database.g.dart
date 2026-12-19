// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TeamMembersTable extends TeamMembers
    with TableInfo<$TeamMembersTable, TeamMemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TeamMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TeamRole, String> role =
      GeneratedColumn<String>(
        'role',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TeamRole>($TeamMembersTable.$converterrole);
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
  static const VerificationMeta _legacyIdMeta = const VerificationMeta(
    'legacyId',
  );
  @override
  late final GeneratedColumn<String> legacyId = GeneratedColumn<String>(
    'legacy_id',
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
    fullName,
    role,
    isActive,
    legacyId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'team_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<TeamMemberRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('legacy_id')) {
      context.handle(
        _legacyIdMeta,
        legacyId.isAcceptableOrUnknown(data['legacy_id']!, _legacyIdMeta),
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
  TeamMemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TeamMemberRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      role: $TeamMembersTable.$converterrole.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}role'],
        )!,
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      legacyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}legacy_id'],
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
  $TeamMembersTable createAlias(String alias) {
    return $TeamMembersTable(attachedDatabase, alias);
  }

  static TypeConverter<TeamRole, String> $converterrole = teamRoleConverter;
}

class TeamMemberRow extends DataClass implements Insertable<TeamMemberRow> {
  /// UUID v4.
  final String id;
  final String fullName;
  final TeamRole role;
  final bool isActive;

  /// Identifier from the HTML prototype, kept for legacy-import traceability.
  final String? legacyId;
  final DateTime createdAt;
  final DateTime updatedAt;
  const TeamMemberRow({
    required this.id,
    required this.fullName,
    required this.role,
    required this.isActive,
    this.legacyId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['full_name'] = Variable<String>(fullName);
    {
      map['role'] = Variable<String>(
        $TeamMembersTable.$converterrole.toSql(role),
      );
    }
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || legacyId != null) {
      map['legacy_id'] = Variable<String>(legacyId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TeamMembersCompanion toCompanion(bool nullToAbsent) {
    return TeamMembersCompanion(
      id: Value(id),
      fullName: Value(fullName),
      role: Value(role),
      isActive: Value(isActive),
      legacyId: legacyId == null && nullToAbsent
          ? const Value.absent()
          : Value(legacyId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TeamMemberRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TeamMemberRow(
      id: serializer.fromJson<String>(json['id']),
      fullName: serializer.fromJson<String>(json['fullName']),
      role: serializer.fromJson<TeamRole>(json['role']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      legacyId: serializer.fromJson<String?>(json['legacyId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fullName': serializer.toJson<String>(fullName),
      'role': serializer.toJson<TeamRole>(role),
      'isActive': serializer.toJson<bool>(isActive),
      'legacyId': serializer.toJson<String?>(legacyId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TeamMemberRow copyWith({
    String? id,
    String? fullName,
    TeamRole? role,
    bool? isActive,
    Value<String?> legacyId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TeamMemberRow(
    id: id ?? this.id,
    fullName: fullName ?? this.fullName,
    role: role ?? this.role,
    isActive: isActive ?? this.isActive,
    legacyId: legacyId.present ? legacyId.value : this.legacyId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TeamMemberRow copyWithCompanion(TeamMembersCompanion data) {
    return TeamMemberRow(
      id: data.id.present ? data.id.value : this.id,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      role: data.role.present ? data.role.value : this.role,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      legacyId: data.legacyId.present ? data.legacyId.value : this.legacyId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TeamMemberRow(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('role: $role, ')
          ..write('isActive: $isActive, ')
          ..write('legacyId: $legacyId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, fullName, role, isActive, legacyId, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TeamMemberRow &&
          other.id == this.id &&
          other.fullName == this.fullName &&
          other.role == this.role &&
          other.isActive == this.isActive &&
          other.legacyId == this.legacyId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TeamMembersCompanion extends UpdateCompanion<TeamMemberRow> {
  final Value<String> id;
  final Value<String> fullName;
  final Value<TeamRole> role;
  final Value<bool> isActive;
  final Value<String?> legacyId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const TeamMembersCompanion({
    this.id = const Value.absent(),
    this.fullName = const Value.absent(),
    this.role = const Value.absent(),
    this.isActive = const Value.absent(),
    this.legacyId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TeamMembersCompanion.insert({
    required String id,
    required String fullName,
    required TeamRole role,
    this.isActive = const Value.absent(),
    this.legacyId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fullName = Value(fullName),
       role = Value(role),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TeamMemberRow> custom({
    Expression<String>? id,
    Expression<String>? fullName,
    Expression<String>? role,
    Expression<bool>? isActive,
    Expression<String>? legacyId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fullName != null) 'full_name': fullName,
      if (role != null) 'role': role,
      if (isActive != null) 'is_active': isActive,
      if (legacyId != null) 'legacy_id': legacyId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TeamMembersCompanion copyWith({
    Value<String>? id,
    Value<String>? fullName,
    Value<TeamRole>? role,
    Value<bool>? isActive,
    Value<String?>? legacyId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return TeamMembersCompanion(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      legacyId: legacyId ?? this.legacyId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(
        $TeamMembersTable.$converterrole.toSql(role.value),
      );
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (legacyId.present) {
      map['legacy_id'] = Variable<String>(legacyId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TeamMembersCompanion(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('role: $role, ')
          ..write('isActive: $isActive, ')
          ..write('legacyId: $legacyId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProsthesisTypesTable extends ProsthesisTypes
    with TableInfo<$ProsthesisTypesTable, ProsthesisTypeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProsthesisTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedLabelMeta = const VerificationMeta(
    'normalizedLabel',
  );
  @override
  late final GeneratedColumn<String> normalizedLabel = GeneratedColumn<String>(
    'normalized_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    label,
    normalizedLabel,
    isActive,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prosthesis_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProsthesisTypeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('normalized_label')) {
      context.handle(
        _normalizedLabelMeta,
        normalizedLabel.isAcceptableOrUnknown(
          data['normalized_label']!,
          _normalizedLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedLabelMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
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
  ProsthesisTypeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProsthesisTypeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      normalizedLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_label'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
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
  $ProsthesisTypesTable createAlias(String alias) {
    return $ProsthesisTypesTable(attachedDatabase, alias);
  }
}

class ProsthesisTypeRow extends DataClass
    implements Insertable<ProsthesisTypeRow> {
  /// UUID v4.
  final String id;

  /// Label as displayed (e.g. "PPA métallique (châssis)").
  final String label;

  /// Label without accents, case or punctuation: prevents near-duplicates
  /// such as "PPA Résine" / "ppa resine" (prototype `nrm()`).
  final String normalizedLabel;
  final bool isActive;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ProsthesisTypeRow({
    required this.id,
    required this.label,
    required this.normalizedLabel,
    required this.isActive,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['label'] = Variable<String>(label);
    map['normalized_label'] = Variable<String>(normalizedLabel);
    map['is_active'] = Variable<bool>(isActive);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProsthesisTypesCompanion toCompanion(bool nullToAbsent) {
    return ProsthesisTypesCompanion(
      id: Value(id),
      label: Value(label),
      normalizedLabel: Value(normalizedLabel),
      isActive: Value(isActive),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProsthesisTypeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProsthesisTypeRow(
      id: serializer.fromJson<String>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      normalizedLabel: serializer.fromJson<String>(json['normalizedLabel']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'label': serializer.toJson<String>(label),
      'normalizedLabel': serializer.toJson<String>(normalizedLabel),
      'isActive': serializer.toJson<bool>(isActive),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProsthesisTypeRow copyWith({
    String? id,
    String? label,
    String? normalizedLabel,
    bool? isActive,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ProsthesisTypeRow(
    id: id ?? this.id,
    label: label ?? this.label,
    normalizedLabel: normalizedLabel ?? this.normalizedLabel,
    isActive: isActive ?? this.isActive,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProsthesisTypeRow copyWithCompanion(ProsthesisTypesCompanion data) {
    return ProsthesisTypeRow(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      normalizedLabel: data.normalizedLabel.present
          ? data.normalizedLabel.value
          : this.normalizedLabel,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProsthesisTypeRow(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('normalizedLabel: $normalizedLabel, ')
          ..write('isActive: $isActive, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    label,
    normalizedLabel,
    isActive,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProsthesisTypeRow &&
          other.id == this.id &&
          other.label == this.label &&
          other.normalizedLabel == this.normalizedLabel &&
          other.isActive == this.isActive &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProsthesisTypesCompanion extends UpdateCompanion<ProsthesisTypeRow> {
  final Value<String> id;
  final Value<String> label;
  final Value<String> normalizedLabel;
  final Value<bool> isActive;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProsthesisTypesCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.normalizedLabel = const Value.absent(),
    this.isActive = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProsthesisTypesCompanion.insert({
    required String id,
    required String label,
    required String normalizedLabel,
    this.isActive = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       label = Value(label),
       normalizedLabel = Value(normalizedLabel),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ProsthesisTypeRow> custom({
    Expression<String>? id,
    Expression<String>? label,
    Expression<String>? normalizedLabel,
    Expression<bool>? isActive,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (normalizedLabel != null) 'normalized_label': normalizedLabel,
      if (isActive != null) 'is_active': isActive,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProsthesisTypesCompanion copyWith({
    Value<String>? id,
    Value<String>? label,
    Value<String>? normalizedLabel,
    Value<bool>? isActive,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProsthesisTypesCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      normalizedLabel: normalizedLabel ?? this.normalizedLabel,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (normalizedLabel.present) {
      map['normalized_label'] = Variable<String>(normalizedLabel.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProsthesisTypesCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('normalizedLabel: $normalizedLabel, ')
          ..write('isActive: $isActive, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JobsTable extends Jobs with TableInfo<$JobsTable, JobRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dossierNumberMeta = const VerificationMeta(
    'dossierNumber',
  );
  @override
  late final GeneratedColumn<String> dossierNumber = GeneratedColumn<String>(
    'dossier_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE COLLATE NOCASE',
    ),
  );
  static const VerificationMeta _previousDossierNumberMeta =
      const VerificationMeta('previousDossierNumber');
  @override
  late final GeneratedColumn<String> previousDossierNumber =
      GeneratedColumn<String>(
        'previous_dossier_number',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _patientReferenceMeta = const VerificationMeta(
    'patientReference',
  );
  @override
  late final GeneratedColumn<String> patientReference = GeneratedColumn<String>(
    'patient_reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _practitionerIdMeta = const VerificationMeta(
    'practitionerId',
  );
  @override
  late final GeneratedColumn<String> practitionerId = GeneratedColumn<String>(
    'practitioner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES team_members (id) ON UPDATE RESTRICT ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _prosthetistIdMeta = const VerificationMeta(
    'prosthetistId',
  );
  @override
  late final GeneratedColumn<String> prosthetistId = GeneratedColumn<String>(
    'prosthetist_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES team_members (id) ON UPDATE RESTRICT ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _upperTypeIdMeta = const VerificationMeta(
    'upperTypeId',
  );
  @override
  late final GeneratedColumn<String> upperTypeId = GeneratedColumn<String>(
    'upper_type_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES prosthesis_types (id) ON UPDATE RESTRICT ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _upperTypeLabelMeta = const VerificationMeta(
    'upperTypeLabel',
  );
  @override
  late final GeneratedColumn<String> upperTypeLabel = GeneratedColumn<String>(
    'upper_type_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _upperTeethCountMeta = const VerificationMeta(
    'upperTeethCount',
  );
  @override
  late final GeneratedColumn<int> upperTeethCount = GeneratedColumn<int>(
    'upper_teeth_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lowerTypeIdMeta = const VerificationMeta(
    'lowerTypeId',
  );
  @override
  late final GeneratedColumn<String> lowerTypeId = GeneratedColumn<String>(
    'lower_type_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES prosthesis_types (id) ON UPDATE RESTRICT ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _lowerTypeLabelMeta = const VerificationMeta(
    'lowerTypeLabel',
  );
  @override
  late final GeneratedColumn<String> lowerTypeLabel = GeneratedColumn<String>(
    'lower_type_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lowerTeethCountMeta = const VerificationMeta(
    'lowerTeethCount',
  );
  @override
  late final GeneratedColumn<int> lowerTeethCount = GeneratedColumn<int>(
    'lower_teeth_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<JobStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<JobStatus>($JobsTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> receivedDate =
      GeneratedColumn<String>(
        'received_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($JobsTable.$converterreceivedDate);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String>
  expectedDeliveryDate = GeneratedColumn<String>(
    'expected_delivery_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<LocalDate>($JobsTable.$converterexpectedDeliveryDate);
  static const VerificationMeta _needsReworkMeta = const VerificationMeta(
    'needsRework',
  );
  @override
  late final GeneratedColumn<bool> needsRework = GeneratedColumn<bool>(
    'needs_rework',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_rework" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reworkReasonMeta = const VerificationMeta(
    'reworkReason',
  );
  @override
  late final GeneratedColumn<String> reworkReason = GeneratedColumn<String>(
    'rework_reason',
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
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dossierNumber,
    previousDossierNumber,
    patientReference,
    practitionerId,
    prosthetistId,
    upperTypeId,
    upperTypeLabel,
    upperTeethCount,
    lowerTypeId,
    lowerTypeLabel,
    lowerTeethCount,
    status,
    receivedDate,
    expectedDeliveryDate,
    needsRework,
    reworkReason,
    createdAt,
    updatedAt,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<JobRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('dossier_number')) {
      context.handle(
        _dossierNumberMeta,
        dossierNumber.isAcceptableOrUnknown(
          data['dossier_number']!,
          _dossierNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dossierNumberMeta);
    }
    if (data.containsKey('previous_dossier_number')) {
      context.handle(
        _previousDossierNumberMeta,
        previousDossierNumber.isAcceptableOrUnknown(
          data['previous_dossier_number']!,
          _previousDossierNumberMeta,
        ),
      );
    }
    if (data.containsKey('patient_reference')) {
      context.handle(
        _patientReferenceMeta,
        patientReference.isAcceptableOrUnknown(
          data['patient_reference']!,
          _patientReferenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_patientReferenceMeta);
    }
    if (data.containsKey('practitioner_id')) {
      context.handle(
        _practitionerIdMeta,
        practitionerId.isAcceptableOrUnknown(
          data['practitioner_id']!,
          _practitionerIdMeta,
        ),
      );
    }
    if (data.containsKey('prosthetist_id')) {
      context.handle(
        _prosthetistIdMeta,
        prosthetistId.isAcceptableOrUnknown(
          data['prosthetist_id']!,
          _prosthetistIdMeta,
        ),
      );
    }
    if (data.containsKey('upper_type_id')) {
      context.handle(
        _upperTypeIdMeta,
        upperTypeId.isAcceptableOrUnknown(
          data['upper_type_id']!,
          _upperTypeIdMeta,
        ),
      );
    }
    if (data.containsKey('upper_type_label')) {
      context.handle(
        _upperTypeLabelMeta,
        upperTypeLabel.isAcceptableOrUnknown(
          data['upper_type_label']!,
          _upperTypeLabelMeta,
        ),
      );
    }
    if (data.containsKey('upper_teeth_count')) {
      context.handle(
        _upperTeethCountMeta,
        upperTeethCount.isAcceptableOrUnknown(
          data['upper_teeth_count']!,
          _upperTeethCountMeta,
        ),
      );
    }
    if (data.containsKey('lower_type_id')) {
      context.handle(
        _lowerTypeIdMeta,
        lowerTypeId.isAcceptableOrUnknown(
          data['lower_type_id']!,
          _lowerTypeIdMeta,
        ),
      );
    }
    if (data.containsKey('lower_type_label')) {
      context.handle(
        _lowerTypeLabelMeta,
        lowerTypeLabel.isAcceptableOrUnknown(
          data['lower_type_label']!,
          _lowerTypeLabelMeta,
        ),
      );
    }
    if (data.containsKey('lower_teeth_count')) {
      context.handle(
        _lowerTeethCountMeta,
        lowerTeethCount.isAcceptableOrUnknown(
          data['lower_teeth_count']!,
          _lowerTeethCountMeta,
        ),
      );
    }
    if (data.containsKey('needs_rework')) {
      context.handle(
        _needsReworkMeta,
        needsRework.isAcceptableOrUnknown(
          data['needs_rework']!,
          _needsReworkMeta,
        ),
      );
    }
    if (data.containsKey('rework_reason')) {
      context.handle(
        _reworkReasonMeta,
        reworkReason.isAcceptableOrUnknown(
          data['rework_reason']!,
          _reworkReasonMeta,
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
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JobRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JobRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dossierNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dossier_number'],
      )!,
      previousDossierNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_dossier_number'],
      ),
      patientReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_reference'],
      )!,
      practitionerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}practitioner_id'],
      ),
      prosthetistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prosthetist_id'],
      ),
      upperTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upper_type_id'],
      ),
      upperTypeLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upper_type_label'],
      ),
      upperTeethCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}upper_teeth_count'],
      )!,
      lowerTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lower_type_id'],
      ),
      lowerTypeLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lower_type_label'],
      ),
      lowerTeethCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lower_teeth_count'],
      )!,
      status: $JobsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      receivedDate: $JobsTable.$converterreceivedDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}received_date'],
        )!,
      ),
      expectedDeliveryDate: $JobsTable.$converterexpectedDeliveryDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}expected_delivery_date'],
        )!,
      ),
      needsRework: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_rework'],
      )!,
      reworkReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rework_reason'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
    );
  }

  @override
  $JobsTable createAlias(String alias) {
    return $JobsTable(attachedDatabase, alias);
  }

  static TypeConverter<JobStatus, String> $converterstatus = jobStatusConverter;
  static TypeConverter<LocalDate, String> $converterreceivedDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate, String> $converterexpectedDeliveryDate =
      const LocalDateConverter();
}

class JobRow extends DataClass implements Insertable<JobRow> {
  /// UUID v4.
  final String id;

  /// Unique, case-insensitive ("PPA-0001" and "ppa-0001" are the same).
  final String dossierNumber;

  /// Previous number of a renumbered dossier (prototype `ancienNum`).
  final String? previousDossierNumber;

  /// Patient initials or file number.
  final String patientReference;
  final String? practitionerId;
  final String? prosthetistId;
  final String? upperTypeId;
  final String? upperTypeLabel;
  final int upperTeethCount;
  final String? lowerTypeId;
  final String? lowerTypeLabel;
  final int lowerTeethCount;
  final JobStatus status;
  final LocalDate receivedDate;
  final LocalDate expectedDeliveryDate;
  final bool needsRework;

  /// Optional (Q3), as in the prototype.
  final String? reworkReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// `null` = active dossier.
  final DateTime? archivedAt;
  const JobRow({
    required this.id,
    required this.dossierNumber,
    this.previousDossierNumber,
    required this.patientReference,
    this.practitionerId,
    this.prosthetistId,
    this.upperTypeId,
    this.upperTypeLabel,
    required this.upperTeethCount,
    this.lowerTypeId,
    this.lowerTypeLabel,
    required this.lowerTeethCount,
    required this.status,
    required this.receivedDate,
    required this.expectedDeliveryDate,
    required this.needsRework,
    this.reworkReason,
    required this.createdAt,
    required this.updatedAt,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['dossier_number'] = Variable<String>(dossierNumber);
    if (!nullToAbsent || previousDossierNumber != null) {
      map['previous_dossier_number'] = Variable<String>(previousDossierNumber);
    }
    map['patient_reference'] = Variable<String>(patientReference);
    if (!nullToAbsent || practitionerId != null) {
      map['practitioner_id'] = Variable<String>(practitionerId);
    }
    if (!nullToAbsent || prosthetistId != null) {
      map['prosthetist_id'] = Variable<String>(prosthetistId);
    }
    if (!nullToAbsent || upperTypeId != null) {
      map['upper_type_id'] = Variable<String>(upperTypeId);
    }
    if (!nullToAbsent || upperTypeLabel != null) {
      map['upper_type_label'] = Variable<String>(upperTypeLabel);
    }
    map['upper_teeth_count'] = Variable<int>(upperTeethCount);
    if (!nullToAbsent || lowerTypeId != null) {
      map['lower_type_id'] = Variable<String>(lowerTypeId);
    }
    if (!nullToAbsent || lowerTypeLabel != null) {
      map['lower_type_label'] = Variable<String>(lowerTypeLabel);
    }
    map['lower_teeth_count'] = Variable<int>(lowerTeethCount);
    {
      map['status'] = Variable<String>(
        $JobsTable.$converterstatus.toSql(status),
      );
    }
    {
      map['received_date'] = Variable<String>(
        $JobsTable.$converterreceivedDate.toSql(receivedDate),
      );
    }
    {
      map['expected_delivery_date'] = Variable<String>(
        $JobsTable.$converterexpectedDeliveryDate.toSql(expectedDeliveryDate),
      );
    }
    map['needs_rework'] = Variable<bool>(needsRework);
    if (!nullToAbsent || reworkReason != null) {
      map['rework_reason'] = Variable<String>(reworkReason);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    return map;
  }

  JobsCompanion toCompanion(bool nullToAbsent) {
    return JobsCompanion(
      id: Value(id),
      dossierNumber: Value(dossierNumber),
      previousDossierNumber: previousDossierNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(previousDossierNumber),
      patientReference: Value(patientReference),
      practitionerId: practitionerId == null && nullToAbsent
          ? const Value.absent()
          : Value(practitionerId),
      prosthetistId: prosthetistId == null && nullToAbsent
          ? const Value.absent()
          : Value(prosthetistId),
      upperTypeId: upperTypeId == null && nullToAbsent
          ? const Value.absent()
          : Value(upperTypeId),
      upperTypeLabel: upperTypeLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(upperTypeLabel),
      upperTeethCount: Value(upperTeethCount),
      lowerTypeId: lowerTypeId == null && nullToAbsent
          ? const Value.absent()
          : Value(lowerTypeId),
      lowerTypeLabel: lowerTypeLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(lowerTypeLabel),
      lowerTeethCount: Value(lowerTeethCount),
      status: Value(status),
      receivedDate: Value(receivedDate),
      expectedDeliveryDate: Value(expectedDeliveryDate),
      needsRework: Value(needsRework),
      reworkReason: reworkReason == null && nullToAbsent
          ? const Value.absent()
          : Value(reworkReason),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
    );
  }

  factory JobRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JobRow(
      id: serializer.fromJson<String>(json['id']),
      dossierNumber: serializer.fromJson<String>(json['dossierNumber']),
      previousDossierNumber: serializer.fromJson<String?>(
        json['previousDossierNumber'],
      ),
      patientReference: serializer.fromJson<String>(json['patientReference']),
      practitionerId: serializer.fromJson<String?>(json['practitionerId']),
      prosthetistId: serializer.fromJson<String?>(json['prosthetistId']),
      upperTypeId: serializer.fromJson<String?>(json['upperTypeId']),
      upperTypeLabel: serializer.fromJson<String?>(json['upperTypeLabel']),
      upperTeethCount: serializer.fromJson<int>(json['upperTeethCount']),
      lowerTypeId: serializer.fromJson<String?>(json['lowerTypeId']),
      lowerTypeLabel: serializer.fromJson<String?>(json['lowerTypeLabel']),
      lowerTeethCount: serializer.fromJson<int>(json['lowerTeethCount']),
      status: serializer.fromJson<JobStatus>(json['status']),
      receivedDate: serializer.fromJson<LocalDate>(json['receivedDate']),
      expectedDeliveryDate: serializer.fromJson<LocalDate>(
        json['expectedDeliveryDate'],
      ),
      needsRework: serializer.fromJson<bool>(json['needsRework']),
      reworkReason: serializer.fromJson<String?>(json['reworkReason']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dossierNumber': serializer.toJson<String>(dossierNumber),
      'previousDossierNumber': serializer.toJson<String?>(
        previousDossierNumber,
      ),
      'patientReference': serializer.toJson<String>(patientReference),
      'practitionerId': serializer.toJson<String?>(practitionerId),
      'prosthetistId': serializer.toJson<String?>(prosthetistId),
      'upperTypeId': serializer.toJson<String?>(upperTypeId),
      'upperTypeLabel': serializer.toJson<String?>(upperTypeLabel),
      'upperTeethCount': serializer.toJson<int>(upperTeethCount),
      'lowerTypeId': serializer.toJson<String?>(lowerTypeId),
      'lowerTypeLabel': serializer.toJson<String?>(lowerTypeLabel),
      'lowerTeethCount': serializer.toJson<int>(lowerTeethCount),
      'status': serializer.toJson<JobStatus>(status),
      'receivedDate': serializer.toJson<LocalDate>(receivedDate),
      'expectedDeliveryDate': serializer.toJson<LocalDate>(
        expectedDeliveryDate,
      ),
      'needsRework': serializer.toJson<bool>(needsRework),
      'reworkReason': serializer.toJson<String?>(reworkReason),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
    };
  }

  JobRow copyWith({
    String? id,
    String? dossierNumber,
    Value<String?> previousDossierNumber = const Value.absent(),
    String? patientReference,
    Value<String?> practitionerId = const Value.absent(),
    Value<String?> prosthetistId = const Value.absent(),
    Value<String?> upperTypeId = const Value.absent(),
    Value<String?> upperTypeLabel = const Value.absent(),
    int? upperTeethCount,
    Value<String?> lowerTypeId = const Value.absent(),
    Value<String?> lowerTypeLabel = const Value.absent(),
    int? lowerTeethCount,
    JobStatus? status,
    LocalDate? receivedDate,
    LocalDate? expectedDeliveryDate,
    bool? needsRework,
    Value<String?> reworkReason = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> archivedAt = const Value.absent(),
  }) => JobRow(
    id: id ?? this.id,
    dossierNumber: dossierNumber ?? this.dossierNumber,
    previousDossierNumber: previousDossierNumber.present
        ? previousDossierNumber.value
        : this.previousDossierNumber,
    patientReference: patientReference ?? this.patientReference,
    practitionerId: practitionerId.present
        ? practitionerId.value
        : this.practitionerId,
    prosthetistId: prosthetistId.present
        ? prosthetistId.value
        : this.prosthetistId,
    upperTypeId: upperTypeId.present ? upperTypeId.value : this.upperTypeId,
    upperTypeLabel: upperTypeLabel.present
        ? upperTypeLabel.value
        : this.upperTypeLabel,
    upperTeethCount: upperTeethCount ?? this.upperTeethCount,
    lowerTypeId: lowerTypeId.present ? lowerTypeId.value : this.lowerTypeId,
    lowerTypeLabel: lowerTypeLabel.present
        ? lowerTypeLabel.value
        : this.lowerTypeLabel,
    lowerTeethCount: lowerTeethCount ?? this.lowerTeethCount,
    status: status ?? this.status,
    receivedDate: receivedDate ?? this.receivedDate,
    expectedDeliveryDate: expectedDeliveryDate ?? this.expectedDeliveryDate,
    needsRework: needsRework ?? this.needsRework,
    reworkReason: reworkReason.present ? reworkReason.value : this.reworkReason,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  JobRow copyWithCompanion(JobsCompanion data) {
    return JobRow(
      id: data.id.present ? data.id.value : this.id,
      dossierNumber: data.dossierNumber.present
          ? data.dossierNumber.value
          : this.dossierNumber,
      previousDossierNumber: data.previousDossierNumber.present
          ? data.previousDossierNumber.value
          : this.previousDossierNumber,
      patientReference: data.patientReference.present
          ? data.patientReference.value
          : this.patientReference,
      practitionerId: data.practitionerId.present
          ? data.practitionerId.value
          : this.practitionerId,
      prosthetistId: data.prosthetistId.present
          ? data.prosthetistId.value
          : this.prosthetistId,
      upperTypeId: data.upperTypeId.present
          ? data.upperTypeId.value
          : this.upperTypeId,
      upperTypeLabel: data.upperTypeLabel.present
          ? data.upperTypeLabel.value
          : this.upperTypeLabel,
      upperTeethCount: data.upperTeethCount.present
          ? data.upperTeethCount.value
          : this.upperTeethCount,
      lowerTypeId: data.lowerTypeId.present
          ? data.lowerTypeId.value
          : this.lowerTypeId,
      lowerTypeLabel: data.lowerTypeLabel.present
          ? data.lowerTypeLabel.value
          : this.lowerTypeLabel,
      lowerTeethCount: data.lowerTeethCount.present
          ? data.lowerTeethCount.value
          : this.lowerTeethCount,
      status: data.status.present ? data.status.value : this.status,
      receivedDate: data.receivedDate.present
          ? data.receivedDate.value
          : this.receivedDate,
      expectedDeliveryDate: data.expectedDeliveryDate.present
          ? data.expectedDeliveryDate.value
          : this.expectedDeliveryDate,
      needsRework: data.needsRework.present
          ? data.needsRework.value
          : this.needsRework,
      reworkReason: data.reworkReason.present
          ? data.reworkReason.value
          : this.reworkReason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JobRow(')
          ..write('id: $id, ')
          ..write('dossierNumber: $dossierNumber, ')
          ..write('previousDossierNumber: $previousDossierNumber, ')
          ..write('patientReference: $patientReference, ')
          ..write('practitionerId: $practitionerId, ')
          ..write('prosthetistId: $prosthetistId, ')
          ..write('upperTypeId: $upperTypeId, ')
          ..write('upperTypeLabel: $upperTypeLabel, ')
          ..write('upperTeethCount: $upperTeethCount, ')
          ..write('lowerTypeId: $lowerTypeId, ')
          ..write('lowerTypeLabel: $lowerTypeLabel, ')
          ..write('lowerTeethCount: $lowerTeethCount, ')
          ..write('status: $status, ')
          ..write('receivedDate: $receivedDate, ')
          ..write('expectedDeliveryDate: $expectedDeliveryDate, ')
          ..write('needsRework: $needsRework, ')
          ..write('reworkReason: $reworkReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dossierNumber,
    previousDossierNumber,
    patientReference,
    practitionerId,
    prosthetistId,
    upperTypeId,
    upperTypeLabel,
    upperTeethCount,
    lowerTypeId,
    lowerTypeLabel,
    lowerTeethCount,
    status,
    receivedDate,
    expectedDeliveryDate,
    needsRework,
    reworkReason,
    createdAt,
    updatedAt,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JobRow &&
          other.id == this.id &&
          other.dossierNumber == this.dossierNumber &&
          other.previousDossierNumber == this.previousDossierNumber &&
          other.patientReference == this.patientReference &&
          other.practitionerId == this.practitionerId &&
          other.prosthetistId == this.prosthetistId &&
          other.upperTypeId == this.upperTypeId &&
          other.upperTypeLabel == this.upperTypeLabel &&
          other.upperTeethCount == this.upperTeethCount &&
          other.lowerTypeId == this.lowerTypeId &&
          other.lowerTypeLabel == this.lowerTypeLabel &&
          other.lowerTeethCount == this.lowerTeethCount &&
          other.status == this.status &&
          other.receivedDate == this.receivedDate &&
          other.expectedDeliveryDate == this.expectedDeliveryDate &&
          other.needsRework == this.needsRework &&
          other.reworkReason == this.reworkReason &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.archivedAt == this.archivedAt);
}

class JobsCompanion extends UpdateCompanion<JobRow> {
  final Value<String> id;
  final Value<String> dossierNumber;
  final Value<String?> previousDossierNumber;
  final Value<String> patientReference;
  final Value<String?> practitionerId;
  final Value<String?> prosthetistId;
  final Value<String?> upperTypeId;
  final Value<String?> upperTypeLabel;
  final Value<int> upperTeethCount;
  final Value<String?> lowerTypeId;
  final Value<String?> lowerTypeLabel;
  final Value<int> lowerTeethCount;
  final Value<JobStatus> status;
  final Value<LocalDate> receivedDate;
  final Value<LocalDate> expectedDeliveryDate;
  final Value<bool> needsRework;
  final Value<String?> reworkReason;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> archivedAt;
  final Value<int> rowid;
  const JobsCompanion({
    this.id = const Value.absent(),
    this.dossierNumber = const Value.absent(),
    this.previousDossierNumber = const Value.absent(),
    this.patientReference = const Value.absent(),
    this.practitionerId = const Value.absent(),
    this.prosthetistId = const Value.absent(),
    this.upperTypeId = const Value.absent(),
    this.upperTypeLabel = const Value.absent(),
    this.upperTeethCount = const Value.absent(),
    this.lowerTypeId = const Value.absent(),
    this.lowerTypeLabel = const Value.absent(),
    this.lowerTeethCount = const Value.absent(),
    this.status = const Value.absent(),
    this.receivedDate = const Value.absent(),
    this.expectedDeliveryDate = const Value.absent(),
    this.needsRework = const Value.absent(),
    this.reworkReason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JobsCompanion.insert({
    required String id,
    required String dossierNumber,
    this.previousDossierNumber = const Value.absent(),
    required String patientReference,
    this.practitionerId = const Value.absent(),
    this.prosthetistId = const Value.absent(),
    this.upperTypeId = const Value.absent(),
    this.upperTypeLabel = const Value.absent(),
    this.upperTeethCount = const Value.absent(),
    this.lowerTypeId = const Value.absent(),
    this.lowerTypeLabel = const Value.absent(),
    this.lowerTeethCount = const Value.absent(),
    required JobStatus status,
    required LocalDate receivedDate,
    required LocalDate expectedDeliveryDate,
    this.needsRework = const Value.absent(),
    this.reworkReason = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dossierNumber = Value(dossierNumber),
       patientReference = Value(patientReference),
       status = Value(status),
       receivedDate = Value(receivedDate),
       expectedDeliveryDate = Value(expectedDeliveryDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<JobRow> custom({
    Expression<String>? id,
    Expression<String>? dossierNumber,
    Expression<String>? previousDossierNumber,
    Expression<String>? patientReference,
    Expression<String>? practitionerId,
    Expression<String>? prosthetistId,
    Expression<String>? upperTypeId,
    Expression<String>? upperTypeLabel,
    Expression<int>? upperTeethCount,
    Expression<String>? lowerTypeId,
    Expression<String>? lowerTypeLabel,
    Expression<int>? lowerTeethCount,
    Expression<String>? status,
    Expression<String>? receivedDate,
    Expression<String>? expectedDeliveryDate,
    Expression<bool>? needsRework,
    Expression<String>? reworkReason,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dossierNumber != null) 'dossier_number': dossierNumber,
      if (previousDossierNumber != null)
        'previous_dossier_number': previousDossierNumber,
      if (patientReference != null) 'patient_reference': patientReference,
      if (practitionerId != null) 'practitioner_id': practitionerId,
      if (prosthetistId != null) 'prosthetist_id': prosthetistId,
      if (upperTypeId != null) 'upper_type_id': upperTypeId,
      if (upperTypeLabel != null) 'upper_type_label': upperTypeLabel,
      if (upperTeethCount != null) 'upper_teeth_count': upperTeethCount,
      if (lowerTypeId != null) 'lower_type_id': lowerTypeId,
      if (lowerTypeLabel != null) 'lower_type_label': lowerTypeLabel,
      if (lowerTeethCount != null) 'lower_teeth_count': lowerTeethCount,
      if (status != null) 'status': status,
      if (receivedDate != null) 'received_date': receivedDate,
      if (expectedDeliveryDate != null)
        'expected_delivery_date': expectedDeliveryDate,
      if (needsRework != null) 'needs_rework': needsRework,
      if (reworkReason != null) 'rework_reason': reworkReason,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JobsCompanion copyWith({
    Value<String>? id,
    Value<String>? dossierNumber,
    Value<String?>? previousDossierNumber,
    Value<String>? patientReference,
    Value<String?>? practitionerId,
    Value<String?>? prosthetistId,
    Value<String?>? upperTypeId,
    Value<String?>? upperTypeLabel,
    Value<int>? upperTeethCount,
    Value<String?>? lowerTypeId,
    Value<String?>? lowerTypeLabel,
    Value<int>? lowerTeethCount,
    Value<JobStatus>? status,
    Value<LocalDate>? receivedDate,
    Value<LocalDate>? expectedDeliveryDate,
    Value<bool>? needsRework,
    Value<String?>? reworkReason,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? archivedAt,
    Value<int>? rowid,
  }) {
    return JobsCompanion(
      id: id ?? this.id,
      dossierNumber: dossierNumber ?? this.dossierNumber,
      previousDossierNumber:
          previousDossierNumber ?? this.previousDossierNumber,
      patientReference: patientReference ?? this.patientReference,
      practitionerId: practitionerId ?? this.practitionerId,
      prosthetistId: prosthetistId ?? this.prosthetistId,
      upperTypeId: upperTypeId ?? this.upperTypeId,
      upperTypeLabel: upperTypeLabel ?? this.upperTypeLabel,
      upperTeethCount: upperTeethCount ?? this.upperTeethCount,
      lowerTypeId: lowerTypeId ?? this.lowerTypeId,
      lowerTypeLabel: lowerTypeLabel ?? this.lowerTypeLabel,
      lowerTeethCount: lowerTeethCount ?? this.lowerTeethCount,
      status: status ?? this.status,
      receivedDate: receivedDate ?? this.receivedDate,
      expectedDeliveryDate: expectedDeliveryDate ?? this.expectedDeliveryDate,
      needsRework: needsRework ?? this.needsRework,
      reworkReason: reworkReason ?? this.reworkReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      archivedAt: archivedAt ?? this.archivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dossierNumber.present) {
      map['dossier_number'] = Variable<String>(dossierNumber.value);
    }
    if (previousDossierNumber.present) {
      map['previous_dossier_number'] = Variable<String>(
        previousDossierNumber.value,
      );
    }
    if (patientReference.present) {
      map['patient_reference'] = Variable<String>(patientReference.value);
    }
    if (practitionerId.present) {
      map['practitioner_id'] = Variable<String>(practitionerId.value);
    }
    if (prosthetistId.present) {
      map['prosthetist_id'] = Variable<String>(prosthetistId.value);
    }
    if (upperTypeId.present) {
      map['upper_type_id'] = Variable<String>(upperTypeId.value);
    }
    if (upperTypeLabel.present) {
      map['upper_type_label'] = Variable<String>(upperTypeLabel.value);
    }
    if (upperTeethCount.present) {
      map['upper_teeth_count'] = Variable<int>(upperTeethCount.value);
    }
    if (lowerTypeId.present) {
      map['lower_type_id'] = Variable<String>(lowerTypeId.value);
    }
    if (lowerTypeLabel.present) {
      map['lower_type_label'] = Variable<String>(lowerTypeLabel.value);
    }
    if (lowerTeethCount.present) {
      map['lower_teeth_count'] = Variable<int>(lowerTeethCount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $JobsTable.$converterstatus.toSql(status.value),
      );
    }
    if (receivedDate.present) {
      map['received_date'] = Variable<String>(
        $JobsTable.$converterreceivedDate.toSql(receivedDate.value),
      );
    }
    if (expectedDeliveryDate.present) {
      map['expected_delivery_date'] = Variable<String>(
        $JobsTable.$converterexpectedDeliveryDate.toSql(
          expectedDeliveryDate.value,
        ),
      );
    }
    if (needsRework.present) {
      map['needs_rework'] = Variable<bool>(needsRework.value);
    }
    if (reworkReason.present) {
      map['rework_reason'] = Variable<String>(reworkReason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JobsCompanion(')
          ..write('id: $id, ')
          ..write('dossierNumber: $dossierNumber, ')
          ..write('previousDossierNumber: $previousDossierNumber, ')
          ..write('patientReference: $patientReference, ')
          ..write('practitionerId: $practitionerId, ')
          ..write('prosthetistId: $prosthetistId, ')
          ..write('upperTypeId: $upperTypeId, ')
          ..write('upperTypeLabel: $upperTypeLabel, ')
          ..write('upperTeethCount: $upperTeethCount, ')
          ..write('lowerTypeId: $lowerTypeId, ')
          ..write('lowerTypeLabel: $lowerTypeLabel, ')
          ..write('lowerTeethCount: $lowerTeethCount, ')
          ..write('status: $status, ')
          ..write('receivedDate: $receivedDate, ')
          ..write('expectedDeliveryDate: $expectedDeliveryDate, ')
          ..write('needsRework: $needsRework, ')
          ..write('reworkReason: $reworkReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JobHistoryTable extends JobHistory
    with TableInfo<$JobHistoryTable, JobHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JobHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobIdMeta = const VerificationMeta('jobId');
  @override
  late final GeneratedColumn<String> jobId = GeneratedColumn<String>(
    'job_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES jobs (id) ON UPDATE RESTRICT ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorNameMeta = const VerificationMeta(
    'actorName',
  );
  @override
  late final GeneratedColumn<String> actorName = GeneratedColumn<String>(
    'actor_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorMemberIdMeta = const VerificationMeta(
    'actorMemberId',
  );
  @override
  late final GeneratedColumn<String> actorMemberId = GeneratedColumn<String>(
    'actor_member_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES team_members (id) ON UPDATE RESTRICT ON DELETE RESTRICT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<HistoryEventType, String>
  eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<HistoryEventType>($JobHistoryTable.$convertereventType);
  static const VerificationMeta _fieldNameMeta = const VerificationMeta(
    'fieldName',
  );
  @override
  late final GeneratedColumn<String> fieldName = GeneratedColumn<String>(
    'field_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oldValueMeta = const VerificationMeta(
    'oldValue',
  );
  @override
  late final GeneratedColumn<String> oldValue = GeneratedColumn<String>(
    'old_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _newValueMeta = const VerificationMeta(
    'newValue',
  );
  @override
  late final GeneratedColumn<String> newValue = GeneratedColumn<String>(
    'new_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    jobId,
    occurredAt,
    actorName,
    actorMemberId,
    eventType,
    fieldName,
    oldValue,
    newValue,
    message,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'job_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<JobHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('job_id')) {
      context.handle(
        _jobIdMeta,
        jobId.isAcceptableOrUnknown(data['job_id']!, _jobIdMeta),
      );
    } else if (isInserting) {
      context.missing(_jobIdMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('actor_name')) {
      context.handle(
        _actorNameMeta,
        actorName.isAcceptableOrUnknown(data['actor_name']!, _actorNameMeta),
      );
    } else if (isInserting) {
      context.missing(_actorNameMeta);
    }
    if (data.containsKey('actor_member_id')) {
      context.handle(
        _actorMemberIdMeta,
        actorMemberId.isAcceptableOrUnknown(
          data['actor_member_id']!,
          _actorMemberIdMeta,
        ),
      );
    }
    if (data.containsKey('field_name')) {
      context.handle(
        _fieldNameMeta,
        fieldName.isAcceptableOrUnknown(data['field_name']!, _fieldNameMeta),
      );
    }
    if (data.containsKey('old_value')) {
      context.handle(
        _oldValueMeta,
        oldValue.isAcceptableOrUnknown(data['old_value']!, _oldValueMeta),
      );
    }
    if (data.containsKey('new_value')) {
      context.handle(
        _newValueMeta,
        newValue.isAcceptableOrUnknown(data['new_value']!, _newValueMeta),
      );
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JobHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JobHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      jobId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job_id'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      actorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_name'],
      )!,
      actorMemberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_member_id'],
      ),
      eventType: $JobHistoryTable.$convertereventType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}event_type'],
        )!,
      ),
      fieldName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_name'],
      ),
      oldValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}old_value'],
      ),
      newValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}new_value'],
      ),
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
    );
  }

  @override
  $JobHistoryTable createAlias(String alias) {
    return $JobHistoryTable(attachedDatabase, alias);
  }

  static TypeConverter<HistoryEventType, String> $convertereventType =
      historyEventTypeConverter;
}

class JobHistoryRow extends DataClass implements Insertable<JobHistoryRow> {
  /// UUID v4.
  final String id;
  final String jobId;
  final DateTime occurredAt;

  /// Operator name at the time of the change (snapshot).
  final String actorName;
  final String? actorMemberId;
  final HistoryEventType eventType;
  final String? fieldName;
  final String? oldValue;
  final String? newValue;

  /// French text as displayed (e.g. "Statut : Reçu → En cours").
  final String message;
  const JobHistoryRow({
    required this.id,
    required this.jobId,
    required this.occurredAt,
    required this.actorName,
    this.actorMemberId,
    required this.eventType,
    this.fieldName,
    this.oldValue,
    this.newValue,
    required this.message,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['job_id'] = Variable<String>(jobId);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['actor_name'] = Variable<String>(actorName);
    if (!nullToAbsent || actorMemberId != null) {
      map['actor_member_id'] = Variable<String>(actorMemberId);
    }
    {
      map['event_type'] = Variable<String>(
        $JobHistoryTable.$convertereventType.toSql(eventType),
      );
    }
    if (!nullToAbsent || fieldName != null) {
      map['field_name'] = Variable<String>(fieldName);
    }
    if (!nullToAbsent || oldValue != null) {
      map['old_value'] = Variable<String>(oldValue);
    }
    if (!nullToAbsent || newValue != null) {
      map['new_value'] = Variable<String>(newValue);
    }
    map['message'] = Variable<String>(message);
    return map;
  }

  JobHistoryCompanion toCompanion(bool nullToAbsent) {
    return JobHistoryCompanion(
      id: Value(id),
      jobId: Value(jobId),
      occurredAt: Value(occurredAt),
      actorName: Value(actorName),
      actorMemberId: actorMemberId == null && nullToAbsent
          ? const Value.absent()
          : Value(actorMemberId),
      eventType: Value(eventType),
      fieldName: fieldName == null && nullToAbsent
          ? const Value.absent()
          : Value(fieldName),
      oldValue: oldValue == null && nullToAbsent
          ? const Value.absent()
          : Value(oldValue),
      newValue: newValue == null && nullToAbsent
          ? const Value.absent()
          : Value(newValue),
      message: Value(message),
    );
  }

  factory JobHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JobHistoryRow(
      id: serializer.fromJson<String>(json['id']),
      jobId: serializer.fromJson<String>(json['jobId']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      actorName: serializer.fromJson<String>(json['actorName']),
      actorMemberId: serializer.fromJson<String?>(json['actorMemberId']),
      eventType: serializer.fromJson<HistoryEventType>(json['eventType']),
      fieldName: serializer.fromJson<String?>(json['fieldName']),
      oldValue: serializer.fromJson<String?>(json['oldValue']),
      newValue: serializer.fromJson<String?>(json['newValue']),
      message: serializer.fromJson<String>(json['message']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'jobId': serializer.toJson<String>(jobId),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'actorName': serializer.toJson<String>(actorName),
      'actorMemberId': serializer.toJson<String?>(actorMemberId),
      'eventType': serializer.toJson<HistoryEventType>(eventType),
      'fieldName': serializer.toJson<String?>(fieldName),
      'oldValue': serializer.toJson<String?>(oldValue),
      'newValue': serializer.toJson<String?>(newValue),
      'message': serializer.toJson<String>(message),
    };
  }

  JobHistoryRow copyWith({
    String? id,
    String? jobId,
    DateTime? occurredAt,
    String? actorName,
    Value<String?> actorMemberId = const Value.absent(),
    HistoryEventType? eventType,
    Value<String?> fieldName = const Value.absent(),
    Value<String?> oldValue = const Value.absent(),
    Value<String?> newValue = const Value.absent(),
    String? message,
  }) => JobHistoryRow(
    id: id ?? this.id,
    jobId: jobId ?? this.jobId,
    occurredAt: occurredAt ?? this.occurredAt,
    actorName: actorName ?? this.actorName,
    actorMemberId: actorMemberId.present
        ? actorMemberId.value
        : this.actorMemberId,
    eventType: eventType ?? this.eventType,
    fieldName: fieldName.present ? fieldName.value : this.fieldName,
    oldValue: oldValue.present ? oldValue.value : this.oldValue,
    newValue: newValue.present ? newValue.value : this.newValue,
    message: message ?? this.message,
  );
  JobHistoryRow copyWithCompanion(JobHistoryCompanion data) {
    return JobHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      jobId: data.jobId.present ? data.jobId.value : this.jobId,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      actorName: data.actorName.present ? data.actorName.value : this.actorName,
      actorMemberId: data.actorMemberId.present
          ? data.actorMemberId.value
          : this.actorMemberId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      fieldName: data.fieldName.present ? data.fieldName.value : this.fieldName,
      oldValue: data.oldValue.present ? data.oldValue.value : this.oldValue,
      newValue: data.newValue.present ? data.newValue.value : this.newValue,
      message: data.message.present ? data.message.value : this.message,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JobHistoryRow(')
          ..write('id: $id, ')
          ..write('jobId: $jobId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('actorName: $actorName, ')
          ..write('actorMemberId: $actorMemberId, ')
          ..write('eventType: $eventType, ')
          ..write('fieldName: $fieldName, ')
          ..write('oldValue: $oldValue, ')
          ..write('newValue: $newValue, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    jobId,
    occurredAt,
    actorName,
    actorMemberId,
    eventType,
    fieldName,
    oldValue,
    newValue,
    message,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JobHistoryRow &&
          other.id == this.id &&
          other.jobId == this.jobId &&
          other.occurredAt == this.occurredAt &&
          other.actorName == this.actorName &&
          other.actorMemberId == this.actorMemberId &&
          other.eventType == this.eventType &&
          other.fieldName == this.fieldName &&
          other.oldValue == this.oldValue &&
          other.newValue == this.newValue &&
          other.message == this.message);
}

class JobHistoryCompanion extends UpdateCompanion<JobHistoryRow> {
  final Value<String> id;
  final Value<String> jobId;
  final Value<DateTime> occurredAt;
  final Value<String> actorName;
  final Value<String?> actorMemberId;
  final Value<HistoryEventType> eventType;
  final Value<String?> fieldName;
  final Value<String?> oldValue;
  final Value<String?> newValue;
  final Value<String> message;
  final Value<int> rowid;
  const JobHistoryCompanion({
    this.id = const Value.absent(),
    this.jobId = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.actorName = const Value.absent(),
    this.actorMemberId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.fieldName = const Value.absent(),
    this.oldValue = const Value.absent(),
    this.newValue = const Value.absent(),
    this.message = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JobHistoryCompanion.insert({
    required String id,
    required String jobId,
    required DateTime occurredAt,
    required String actorName,
    this.actorMemberId = const Value.absent(),
    required HistoryEventType eventType,
    this.fieldName = const Value.absent(),
    this.oldValue = const Value.absent(),
    this.newValue = const Value.absent(),
    required String message,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       jobId = Value(jobId),
       occurredAt = Value(occurredAt),
       actorName = Value(actorName),
       eventType = Value(eventType),
       message = Value(message);
  static Insertable<JobHistoryRow> custom({
    Expression<String>? id,
    Expression<String>? jobId,
    Expression<DateTime>? occurredAt,
    Expression<String>? actorName,
    Expression<String>? actorMemberId,
    Expression<String>? eventType,
    Expression<String>? fieldName,
    Expression<String>? oldValue,
    Expression<String>? newValue,
    Expression<String>? message,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (jobId != null) 'job_id': jobId,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (actorName != null) 'actor_name': actorName,
      if (actorMemberId != null) 'actor_member_id': actorMemberId,
      if (eventType != null) 'event_type': eventType,
      if (fieldName != null) 'field_name': fieldName,
      if (oldValue != null) 'old_value': oldValue,
      if (newValue != null) 'new_value': newValue,
      if (message != null) 'message': message,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JobHistoryCompanion copyWith({
    Value<String>? id,
    Value<String>? jobId,
    Value<DateTime>? occurredAt,
    Value<String>? actorName,
    Value<String?>? actorMemberId,
    Value<HistoryEventType>? eventType,
    Value<String?>? fieldName,
    Value<String?>? oldValue,
    Value<String?>? newValue,
    Value<String>? message,
    Value<int>? rowid,
  }) {
    return JobHistoryCompanion(
      id: id ?? this.id,
      jobId: jobId ?? this.jobId,
      occurredAt: occurredAt ?? this.occurredAt,
      actorName: actorName ?? this.actorName,
      actorMemberId: actorMemberId ?? this.actorMemberId,
      eventType: eventType ?? this.eventType,
      fieldName: fieldName ?? this.fieldName,
      oldValue: oldValue ?? this.oldValue,
      newValue: newValue ?? this.newValue,
      message: message ?? this.message,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (jobId.present) {
      map['job_id'] = Variable<String>(jobId.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (actorName.present) {
      map['actor_name'] = Variable<String>(actorName.value);
    }
    if (actorMemberId.present) {
      map['actor_member_id'] = Variable<String>(actorMemberId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(
        $JobHistoryTable.$convertereventType.toSql(eventType.value),
      );
    }
    if (fieldName.present) {
      map['field_name'] = Variable<String>(fieldName.value);
    }
    if (oldValue.present) {
      map['old_value'] = Variable<String>(oldValue.value);
    }
    if (newValue.present) {
      map['new_value'] = Variable<String>(newValue.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JobHistoryCompanion(')
          ..write('id: $id, ')
          ..write('jobId: $jobId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('actorName: $actorName, ')
          ..write('actorMemberId: $actorMemberId, ')
          ..write('eventType: $eventType, ')
          ..write('fieldName: $fieldName, ')
          ..write('oldValue: $oldValue, ')
          ..write('newValue: $newValue, ')
          ..write('message: $message, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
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
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const AppSettingRow({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppSettingRow copyWith({String? key, String? value, DateTime? updatedAt}) =>
      AppSettingRow(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $TeamMembersTable teamMembers = $TeamMembersTable(this);
  late final $ProsthesisTypesTable prosthesisTypes = $ProsthesisTypesTable(
    this,
  );
  late final $JobsTable jobs = $JobsTable(this);
  late final $JobHistoryTable jobHistory = $JobHistoryTable(this);
  late final Trigger jobHistoryNoUpdate = Trigger(
    'CREATE TRIGGER job_history_no_update BEFORE UPDATE ON job_history BEGIN SELECT RAISE (ABORT, \'job_history is append-only\'); END',
    'job_history_no_update',
  );
  late final Trigger jobHistoryNoDelete = Trigger(
    'CREATE TRIGGER job_history_no_delete BEFORE DELETE ON job_history BEGIN SELECT RAISE (ABORT, \'job_history is append-only\'); END',
    'job_history_no_delete',
  );
  late final Index idxJobHistoryJobOccurred = Index(
    'idx_job_history_job_occurred',
    'CREATE INDEX idx_job_history_job_occurred ON job_history (job_id, occurred_at)',
  );
  late final Index idxJobHistoryOccurred = Index(
    'idx_job_history_occurred',
    'CREATE INDEX idx_job_history_occurred ON job_history (occurred_at)',
  );
  late final Index idxJobHistoryEventType = Index(
    'idx_job_history_event_type',
    'CREATE INDEX idx_job_history_event_type ON job_history (event_type)',
  );
  late final Index idxTeamMembersRoleActiveName = Index(
    'idx_team_members_role_active_name',
    'CREATE INDEX idx_team_members_role_active_name ON team_members (role, is_active, full_name)',
  );
  late final Index idxJobsStatus = Index(
    'idx_jobs_status',
    'CREATE INDEX idx_jobs_status ON jobs (status)',
  );
  late final Index idxJobsPractitioner = Index(
    'idx_jobs_practitioner',
    'CREATE INDEX idx_jobs_practitioner ON jobs (practitioner_id)',
  );
  late final Index idxJobsProsthetist = Index(
    'idx_jobs_prosthetist',
    'CREATE INDEX idx_jobs_prosthetist ON jobs (prosthetist_id)',
  );
  late final Index idxJobsReceivedDate = Index(
    'idx_jobs_received_date',
    'CREATE INDEX idx_jobs_received_date ON jobs (received_date)',
  );
  late final Index idxJobsExpectedDeliveryDate = Index(
    'idx_jobs_expected_delivery_date',
    'CREATE INDEX idx_jobs_expected_delivery_date ON jobs (expected_delivery_date)',
  );
  late final Index idxJobsArchivedAt = Index(
    'idx_jobs_archived_at',
    'CREATE INDEX idx_jobs_archived_at ON jobs (archived_at)',
  );
  late final Index idxJobsNeedsRework = Index(
    'idx_jobs_needs_rework',
    'CREATE INDEX idx_jobs_needs_rework ON jobs (needs_rework)',
  );
  late final Index idxProsthesisTypesActiveOrder = Index(
    'idx_prosthesis_types_active_order',
    'CREATE INDEX idx_prosthesis_types_active_order ON prosthesis_types (is_active, sort_order)',
  );
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    teamMembers,
    prosthesisTypes,
    jobs,
    jobHistory,
    jobHistoryNoUpdate,
    jobHistoryNoDelete,
    idxJobHistoryJobOccurred,
    idxJobHistoryOccurred,
    idxJobHistoryEventType,
    idxTeamMembersRoleActiveName,
    idxJobsStatus,
    idxJobsPractitioner,
    idxJobsProsthetist,
    idxJobsReceivedDate,
    idxJobsExpectedDeliveryDate,
    idxJobsArchivedAt,
    idxJobsNeedsRework,
    idxProsthesisTypesActiveOrder,
    appSettings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'job_history',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'job_history',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}
