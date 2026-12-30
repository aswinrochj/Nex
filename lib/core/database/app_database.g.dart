// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $OpportunitiesTable extends Opportunities
    with TableInfo<$OpportunitiesTable, Opportunity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OpportunitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($OpportunitiesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($OpportunitiesTable.$converterupdatedAt);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizerMeta = const VerificationMeta(
    'organizer',
  );
  @override
  late final GeneratedColumn<String> organizer = GeneratedColumn<String>(
    'organizer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OpportunityCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<OpportunityCategory>($OpportunitiesTable.$convertercategory);
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _registrationUrlMeta = const VerificationMeta(
    'registrationUrl',
  );
  @override
  late final GeneratedColumn<String> registrationUrl = GeneratedColumn<String>(
    'registration_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _websiteUrlMeta = const VerificationMeta(
    'websiteUrl',
  );
  @override
  late final GeneratedColumn<String> websiteUrl = GeneratedColumn<String>(
    'website_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> registeredOn =
      GeneratedColumn<String>(
        'registered_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($OpportunitiesTable.$converterregisteredOnn);
  @override
  late final GeneratedColumnWithTypeConverter<ParticipationType, String>
  participationType =
      GeneratedColumn<String>(
        'participation_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ParticipationType>(
        $OpportunitiesTable.$converterparticipationType,
      );
  static const VerificationMeta _teamNameMeta = const VerificationMeta(
    'teamName',
  );
  @override
  late final GeneratedColumn<String> teamName = GeneratedColumn<String>(
    'team_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _projectTitleMeta = const VerificationMeta(
    'projectTitle',
  );
  @override
  late final GeneratedColumn<String> projectTitle = GeneratedColumn<String>(
    'project_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _projectDescriptionMeta =
      const VerificationMeta('projectDescription');
  @override
  late final GeneratedColumn<String> projectDescription =
      GeneratedColumn<String>(
        'project_description',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<OpportunityStatus, String>
  status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<OpportunityStatus>($OpportunitiesTable.$converterstatus);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    name,
    organizer,
    category,
    description,
    registrationUrl,
    websiteUrl,
    registeredOn,
    participationType,
    teamName,
    projectTitle,
    projectDescription,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'opportunities';
  @override
  VerificationContext validateIntegrity(
    Insertable<Opportunity> instance, {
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
    if (data.containsKey('organizer')) {
      context.handle(
        _organizerMeta,
        organizer.isAcceptableOrUnknown(data['organizer']!, _organizerMeta),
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
    if (data.containsKey('registration_url')) {
      context.handle(
        _registrationUrlMeta,
        registrationUrl.isAcceptableOrUnknown(
          data['registration_url']!,
          _registrationUrlMeta,
        ),
      );
    }
    if (data.containsKey('website_url')) {
      context.handle(
        _websiteUrlMeta,
        websiteUrl.isAcceptableOrUnknown(data['website_url']!, _websiteUrlMeta),
      );
    }
    if (data.containsKey('team_name')) {
      context.handle(
        _teamNameMeta,
        teamName.isAcceptableOrUnknown(data['team_name']!, _teamNameMeta),
      );
    }
    if (data.containsKey('project_title')) {
      context.handle(
        _projectTitleMeta,
        projectTitle.isAcceptableOrUnknown(
          data['project_title']!,
          _projectTitleMeta,
        ),
      );
    }
    if (data.containsKey('project_description')) {
      context.handle(
        _projectDescriptionMeta,
        projectDescription.isAcceptableOrUnknown(
          data['project_description']!,
          _projectDescriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Opportunity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Opportunity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $OpportunitiesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $OpportunitiesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      organizer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organizer'],
      ),
      category: $OpportunitiesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      registrationUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registration_url'],
      ),
      websiteUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}website_url'],
      ),
      registeredOn: $OpportunitiesTable.$converterregisteredOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}registered_on'],
        ),
      ),
      participationType: $OpportunitiesTable.$converterparticipationType
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}participation_type'],
            )!,
          ),
      teamName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}team_name'],
      ),
      projectTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_title'],
      ),
      projectDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_description'],
      ),
      status: $OpportunitiesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
    );
  }

  @override
  $OpportunitiesTable createAlias(String alias) {
    return $OpportunitiesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const InstantConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const InstantConverter();
  static JsonTypeConverter2<OpportunityCategory, String, String>
  $convertercategory = const EnumNameConverter<OpportunityCategory>(
    OpportunityCategory.values,
  );
  static TypeConverter<LocalDate, String> $converterregisteredOn =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterregisteredOnn =
      NullAwareTypeConverter.wrap($converterregisteredOn);
  static JsonTypeConverter2<ParticipationType, String, String>
  $converterparticipationType = const EnumNameConverter<ParticipationType>(
    ParticipationType.values,
  );
  static JsonTypeConverter2<OpportunityStatus, String, String>
  $converterstatus = const EnumNameConverter<OpportunityStatus>(
    OpportunityStatus.values,
  );
}

class Opportunity extends DataClass implements Insertable<Opportunity> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String name;
  final String? organizer;
  final OpportunityCategory category;
  final String? description;
  final String? registrationUrl;
  final String? websiteUrl;
  final LocalDate? registeredOn;
  final ParticipationType participationType;
  final String? teamName;
  final String? projectTitle;
  final String? projectDescription;
  final OpportunityStatus status;
  const Opportunity({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    this.organizer,
    required this.category,
    this.description,
    this.registrationUrl,
    this.websiteUrl,
    this.registeredOn,
    required this.participationType,
    this.teamName,
    this.projectTitle,
    this.projectDescription,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $OpportunitiesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $OpportunitiesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || organizer != null) {
      map['organizer'] = Variable<String>(organizer);
    }
    {
      map['category'] = Variable<String>(
        $OpportunitiesTable.$convertercategory.toSql(category),
      );
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || registrationUrl != null) {
      map['registration_url'] = Variable<String>(registrationUrl);
    }
    if (!nullToAbsent || websiteUrl != null) {
      map['website_url'] = Variable<String>(websiteUrl);
    }
    if (!nullToAbsent || registeredOn != null) {
      map['registered_on'] = Variable<String>(
        $OpportunitiesTable.$converterregisteredOnn.toSql(registeredOn),
      );
    }
    {
      map['participation_type'] = Variable<String>(
        $OpportunitiesTable.$converterparticipationType.toSql(
          participationType,
        ),
      );
    }
    if (!nullToAbsent || teamName != null) {
      map['team_name'] = Variable<String>(teamName);
    }
    if (!nullToAbsent || projectTitle != null) {
      map['project_title'] = Variable<String>(projectTitle);
    }
    if (!nullToAbsent || projectDescription != null) {
      map['project_description'] = Variable<String>(projectDescription);
    }
    {
      map['status'] = Variable<String>(
        $OpportunitiesTable.$converterstatus.toSql(status),
      );
    }
    return map;
  }

  OpportunitiesCompanion toCompanion(bool nullToAbsent) {
    return OpportunitiesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      name: Value(name),
      organizer: organizer == null && nullToAbsent
          ? const Value.absent()
          : Value(organizer),
      category: Value(category),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      registrationUrl: registrationUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(registrationUrl),
      websiteUrl: websiteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(websiteUrl),
      registeredOn: registeredOn == null && nullToAbsent
          ? const Value.absent()
          : Value(registeredOn),
      participationType: Value(participationType),
      teamName: teamName == null && nullToAbsent
          ? const Value.absent()
          : Value(teamName),
      projectTitle: projectTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(projectTitle),
      projectDescription: projectDescription == null && nullToAbsent
          ? const Value.absent()
          : Value(projectDescription),
      status: Value(status),
    );
  }

  factory Opportunity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Opportunity(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
      organizer: serializer.fromJson<String?>(json['organizer']),
      category: $OpportunitiesTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      description: serializer.fromJson<String?>(json['description']),
      registrationUrl: serializer.fromJson<String?>(json['registrationUrl']),
      websiteUrl: serializer.fromJson<String?>(json['websiteUrl']),
      registeredOn: serializer.fromJson<LocalDate?>(json['registeredOn']),
      participationType: $OpportunitiesTable.$converterparticipationType
          .fromJson(serializer.fromJson<String>(json['participationType'])),
      teamName: serializer.fromJson<String?>(json['teamName']),
      projectTitle: serializer.fromJson<String?>(json['projectTitle']),
      projectDescription: serializer.fromJson<String?>(
        json['projectDescription'],
      ),
      status: $OpportunitiesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'name': serializer.toJson<String>(name),
      'organizer': serializer.toJson<String?>(organizer),
      'category': serializer.toJson<String>(
        $OpportunitiesTable.$convertercategory.toJson(category),
      ),
      'description': serializer.toJson<String?>(description),
      'registrationUrl': serializer.toJson<String?>(registrationUrl),
      'websiteUrl': serializer.toJson<String?>(websiteUrl),
      'registeredOn': serializer.toJson<LocalDate?>(registeredOn),
      'participationType': serializer.toJson<String>(
        $OpportunitiesTable.$converterparticipationType.toJson(
          participationType,
        ),
      ),
      'teamName': serializer.toJson<String?>(teamName),
      'projectTitle': serializer.toJson<String?>(projectTitle),
      'projectDescription': serializer.toJson<String?>(projectDescription),
      'status': serializer.toJson<String>(
        $OpportunitiesTable.$converterstatus.toJson(status),
      ),
    };
  }

  Opportunity copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    Value<String?> organizer = const Value.absent(),
    OpportunityCategory? category,
    Value<String?> description = const Value.absent(),
    Value<String?> registrationUrl = const Value.absent(),
    Value<String?> websiteUrl = const Value.absent(),
    Value<LocalDate?> registeredOn = const Value.absent(),
    ParticipationType? participationType,
    Value<String?> teamName = const Value.absent(),
    Value<String?> projectTitle = const Value.absent(),
    Value<String?> projectDescription = const Value.absent(),
    OpportunityStatus? status,
  }) => Opportunity(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    name: name ?? this.name,
    organizer: organizer.present ? organizer.value : this.organizer,
    category: category ?? this.category,
    description: description.present ? description.value : this.description,
    registrationUrl: registrationUrl.present
        ? registrationUrl.value
        : this.registrationUrl,
    websiteUrl: websiteUrl.present ? websiteUrl.value : this.websiteUrl,
    registeredOn: registeredOn.present ? registeredOn.value : this.registeredOn,
    participationType: participationType ?? this.participationType,
    teamName: teamName.present ? teamName.value : this.teamName,
    projectTitle: projectTitle.present ? projectTitle.value : this.projectTitle,
    projectDescription: projectDescription.present
        ? projectDescription.value
        : this.projectDescription,
    status: status ?? this.status,
  );
  Opportunity copyWithCompanion(OpportunitiesCompanion data) {
    return Opportunity(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
      organizer: data.organizer.present ? data.organizer.value : this.organizer,
      category: data.category.present ? data.category.value : this.category,
      description: data.description.present
          ? data.description.value
          : this.description,
      registrationUrl: data.registrationUrl.present
          ? data.registrationUrl.value
          : this.registrationUrl,
      websiteUrl: data.websiteUrl.present
          ? data.websiteUrl.value
          : this.websiteUrl,
      registeredOn: data.registeredOn.present
          ? data.registeredOn.value
          : this.registeredOn,
      participationType: data.participationType.present
          ? data.participationType.value
          : this.participationType,
      teamName: data.teamName.present ? data.teamName.value : this.teamName,
      projectTitle: data.projectTitle.present
          ? data.projectTitle.value
          : this.projectTitle,
      projectDescription: data.projectDescription.present
          ? data.projectDescription.value
          : this.projectDescription,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Opportunity(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('organizer: $organizer, ')
          ..write('category: $category, ')
          ..write('description: $description, ')
          ..write('registrationUrl: $registrationUrl, ')
          ..write('websiteUrl: $websiteUrl, ')
          ..write('registeredOn: $registeredOn, ')
          ..write('participationType: $participationType, ')
          ..write('teamName: $teamName, ')
          ..write('projectTitle: $projectTitle, ')
          ..write('projectDescription: $projectDescription, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    name,
    organizer,
    category,
    description,
    registrationUrl,
    websiteUrl,
    registeredOn,
    participationType,
    teamName,
    projectTitle,
    projectDescription,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Opportunity &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name &&
          other.organizer == this.organizer &&
          other.category == this.category &&
          other.description == this.description &&
          other.registrationUrl == this.registrationUrl &&
          other.websiteUrl == this.websiteUrl &&
          other.registeredOn == this.registeredOn &&
          other.participationType == this.participationType &&
          other.teamName == this.teamName &&
          other.projectTitle == this.projectTitle &&
          other.projectDescription == this.projectDescription &&
          other.status == this.status);
}

class OpportunitiesCompanion extends UpdateCompanion<Opportunity> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> name;
  final Value<String?> organizer;
  final Value<OpportunityCategory> category;
  final Value<String?> description;
  final Value<String?> registrationUrl;
  final Value<String?> websiteUrl;
  final Value<LocalDate?> registeredOn;
  final Value<ParticipationType> participationType;
  final Value<String?> teamName;
  final Value<String?> projectTitle;
  final Value<String?> projectDescription;
  final Value<OpportunityStatus> status;
  final Value<int> rowid;
  const OpportunitiesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.organizer = const Value.absent(),
    this.category = const Value.absent(),
    this.description = const Value.absent(),
    this.registrationUrl = const Value.absent(),
    this.websiteUrl = const Value.absent(),
    this.registeredOn = const Value.absent(),
    this.participationType = const Value.absent(),
    this.teamName = const Value.absent(),
    this.projectTitle = const Value.absent(),
    this.projectDescription = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OpportunitiesCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String name,
    this.organizer = const Value.absent(),
    required OpportunityCategory category,
    this.description = const Value.absent(),
    this.registrationUrl = const Value.absent(),
    this.websiteUrl = const Value.absent(),
    this.registeredOn = const Value.absent(),
    required ParticipationType participationType,
    this.teamName = const Value.absent(),
    this.projectTitle = const Value.absent(),
    this.projectDescription = const Value.absent(),
    required OpportunityStatus status,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       name = Value(name),
       category = Value(category),
       participationType = Value(participationType),
       status = Value(status);
  static Insertable<Opportunity> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? name,
    Expression<String>? organizer,
    Expression<String>? category,
    Expression<String>? description,
    Expression<String>? registrationUrl,
    Expression<String>? websiteUrl,
    Expression<String>? registeredOn,
    Expression<String>? participationType,
    Expression<String>? teamName,
    Expression<String>? projectTitle,
    Expression<String>? projectDescription,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (organizer != null) 'organizer': organizer,
      if (category != null) 'category': category,
      if (description != null) 'description': description,
      if (registrationUrl != null) 'registration_url': registrationUrl,
      if (websiteUrl != null) 'website_url': websiteUrl,
      if (registeredOn != null) 'registered_on': registeredOn,
      if (participationType != null) 'participation_type': participationType,
      if (teamName != null) 'team_name': teamName,
      if (projectTitle != null) 'project_title': projectTitle,
      if (projectDescription != null) 'project_description': projectDescription,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OpportunitiesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? name,
    Value<String?>? organizer,
    Value<OpportunityCategory>? category,
    Value<String?>? description,
    Value<String?>? registrationUrl,
    Value<String?>? websiteUrl,
    Value<LocalDate?>? registeredOn,
    Value<ParticipationType>? participationType,
    Value<String?>? teamName,
    Value<String?>? projectTitle,
    Value<String?>? projectDescription,
    Value<OpportunityStatus>? status,
    Value<int>? rowid,
  }) {
    return OpportunitiesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      organizer: organizer ?? this.organizer,
      category: category ?? this.category,
      description: description ?? this.description,
      registrationUrl: registrationUrl ?? this.registrationUrl,
      websiteUrl: websiteUrl ?? this.websiteUrl,
      registeredOn: registeredOn ?? this.registeredOn,
      participationType: participationType ?? this.participationType,
      teamName: teamName ?? this.teamName,
      projectTitle: projectTitle ?? this.projectTitle,
      projectDescription: projectDescription ?? this.projectDescription,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $OpportunitiesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $OpportunitiesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (organizer.present) {
      map['organizer'] = Variable<String>(organizer.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $OpportunitiesTable.$convertercategory.toSql(category.value),
      );
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (registrationUrl.present) {
      map['registration_url'] = Variable<String>(registrationUrl.value);
    }
    if (websiteUrl.present) {
      map['website_url'] = Variable<String>(websiteUrl.value);
    }
    if (registeredOn.present) {
      map['registered_on'] = Variable<String>(
        $OpportunitiesTable.$converterregisteredOnn.toSql(registeredOn.value),
      );
    }
    if (participationType.present) {
      map['participation_type'] = Variable<String>(
        $OpportunitiesTable.$converterparticipationType.toSql(
          participationType.value,
        ),
      );
    }
    if (teamName.present) {
      map['team_name'] = Variable<String>(teamName.value);
    }
    if (projectTitle.present) {
      map['project_title'] = Variable<String>(projectTitle.value);
    }
    if (projectDescription.present) {
      map['project_description'] = Variable<String>(projectDescription.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $OpportunitiesTable.$converterstatus.toSql(status.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OpportunitiesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('organizer: $organizer, ')
          ..write('category: $category, ')
          ..write('description: $description, ')
          ..write('registrationUrl: $registrationUrl, ')
          ..write('websiteUrl: $websiteUrl, ')
          ..write('registeredOn: $registeredOn, ')
          ..write('participationType: $participationType, ')
          ..write('teamName: $teamName, ')
          ..write('projectTitle: $projectTitle, ')
          ..write('projectDescription: $projectDescription, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TeamMembersTable extends TeamMembers
    with TableInfo<$TeamMembersTable, TeamMember> {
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
  static const VerificationMeta _opportunityIdMeta = const VerificationMeta(
    'opportunityId',
  );
  @override
  late final GeneratedColumn<String> opportunityId = GeneratedColumn<String>(
    'opportunity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES opportunities (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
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
  List<GeneratedColumn> get $columns => [id, opportunityId, name, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'team_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<TeamMember> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('opportunity_id')) {
      context.handle(
        _opportunityIdMeta,
        opportunityId.isAcceptableOrUnknown(
          data['opportunity_id']!,
          _opportunityIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_opportunityIdMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TeamMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TeamMember(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      opportunityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opportunity_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $TeamMembersTable createAlias(String alias) {
    return $TeamMembersTable(attachedDatabase, alias);
  }
}

class TeamMember extends DataClass implements Insertable<TeamMember> {
  final String id;
  final String opportunityId;
  final String name;
  final int position;
  const TeamMember({
    required this.id,
    required this.opportunityId,
    required this.name,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['opportunity_id'] = Variable<String>(opportunityId);
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    return map;
  }

  TeamMembersCompanion toCompanion(bool nullToAbsent) {
    return TeamMembersCompanion(
      id: Value(id),
      opportunityId: Value(opportunityId),
      name: Value(name),
      position: Value(position),
    );
  }

  factory TeamMember.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TeamMember(
      id: serializer.fromJson<String>(json['id']),
      opportunityId: serializer.fromJson<String>(json['opportunityId']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'opportunityId': serializer.toJson<String>(opportunityId),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
    };
  }

  TeamMember copyWith({
    String? id,
    String? opportunityId,
    String? name,
    int? position,
  }) => TeamMember(
    id: id ?? this.id,
    opportunityId: opportunityId ?? this.opportunityId,
    name: name ?? this.name,
    position: position ?? this.position,
  );
  TeamMember copyWithCompanion(TeamMembersCompanion data) {
    return TeamMember(
      id: data.id.present ? data.id.value : this.id,
      opportunityId: data.opportunityId.present
          ? data.opportunityId.value
          : this.opportunityId,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TeamMember(')
          ..write('id: $id, ')
          ..write('opportunityId: $opportunityId, ')
          ..write('name: $name, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, opportunityId, name, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TeamMember &&
          other.id == this.id &&
          other.opportunityId == this.opportunityId &&
          other.name == this.name &&
          other.position == this.position);
}

class TeamMembersCompanion extends UpdateCompanion<TeamMember> {
  final Value<String> id;
  final Value<String> opportunityId;
  final Value<String> name;
  final Value<int> position;
  final Value<int> rowid;
  const TeamMembersCompanion({
    this.id = const Value.absent(),
    this.opportunityId = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TeamMembersCompanion.insert({
    required String id,
    required String opportunityId,
    required String name,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       opportunityId = Value(opportunityId),
       name = Value(name),
       position = Value(position);
  static Insertable<TeamMember> custom({
    Expression<String>? id,
    Expression<String>? opportunityId,
    Expression<String>? name,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (opportunityId != null) 'opportunity_id': opportunityId,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TeamMembersCompanion copyWith({
    Value<String>? id,
    Value<String>? opportunityId,
    Value<String>? name,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return TeamMembersCompanion(
      id: id ?? this.id,
      opportunityId: opportunityId ?? this.opportunityId,
      name: name ?? this.name,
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
    if (opportunityId.present) {
      map['opportunity_id'] = Variable<String>(opportunityId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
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
    return (StringBuffer('TeamMembersCompanion(')
          ..write('id: $id, ')
          ..write('opportunityId: $opportunityId, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MilestonesTable extends Milestones
    with TableInfo<$MilestonesTable, Milestone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MilestonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MilestonesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MilestonesTable.$converterupdatedAt);
  static const VerificationMeta _opportunityIdMeta = const VerificationMeta(
    'opportunityId',
  );
  @override
  late final GeneratedColumn<String> opportunityId = GeneratedColumn<String>(
    'opportunity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES opportunities (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MilestoneCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<MilestoneCategory>($MilestonesTable.$convertercategory);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($MilestonesTable.$converterdate);
  @override
  late final GeneratedColumnWithTypeConverter<LocalTime?, String> time =
      GeneratedColumn<String>(
        'time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalTime?>($MilestonesTable.$convertertimen);
  @override
  late final GeneratedColumnWithTypeConverter<MilestoneState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MilestoneState>($MilestonesTable.$converterstate);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> completedAt =
      GeneratedColumn<int>(
        'completed_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($MilestonesTable.$convertercompletedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    opportunityId,
    title,
    description,
    category,
    date,
    time,
    state,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'milestones';
  @override
  VerificationContext validateIntegrity(
    Insertable<Milestone> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('opportunity_id')) {
      context.handle(
        _opportunityIdMeta,
        opportunityId.isAcceptableOrUnknown(
          data['opportunity_id']!,
          _opportunityIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_opportunityIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Milestone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Milestone(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $MilestonesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $MilestonesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      opportunityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opportunity_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      category: $MilestonesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      date: $MilestonesTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      time: $MilestonesTable.$convertertimen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}time'],
        ),
      ),
      state: $MilestonesTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
      completedAt: $MilestonesTable.$convertercompletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}completed_at'],
        ),
      ),
    );
  }

  @override
  $MilestonesTable createAlias(String alias) {
    return $MilestonesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const InstantConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const InstantConverter();
  static JsonTypeConverter2<MilestoneCategory, String, String>
  $convertercategory = const EnumNameConverter<MilestoneCategory>(
    MilestoneCategory.values,
  );
  static TypeConverter<LocalDate, String> $converterdate =
      const LocalDateConverter();
  static TypeConverter<LocalTime, String> $convertertime =
      const LocalTimeConverter();
  static TypeConverter<LocalTime?, String?> $convertertimen =
      NullAwareTypeConverter.wrap($convertertime);
  static JsonTypeConverter2<MilestoneState, String, String> $converterstate =
      const EnumNameConverter<MilestoneState>(MilestoneState.values);
  static TypeConverter<DateTime, int> $convertercompletedAt =
      const InstantConverter();
  static TypeConverter<DateTime?, int?> $convertercompletedAtn =
      NullAwareTypeConverter.wrap($convertercompletedAt);
}

class Milestone extends DataClass implements Insertable<Milestone> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String opportunityId;
  final String title;
  final String? description;
  final MilestoneCategory category;
  final LocalDate date;
  final LocalTime? time;
  final MilestoneState state;
  final DateTime? completedAt;
  const Milestone({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.opportunityId,
    required this.title,
    this.description,
    required this.category,
    required this.date,
    this.time,
    required this.state,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $MilestonesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $MilestonesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['opportunity_id'] = Variable<String>(opportunityId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    {
      map['category'] = Variable<String>(
        $MilestonesTable.$convertercategory.toSql(category),
      );
    }
    {
      map['date'] = Variable<String>(
        $MilestonesTable.$converterdate.toSql(date),
      );
    }
    if (!nullToAbsent || time != null) {
      map['time'] = Variable<String>(
        $MilestonesTable.$convertertimen.toSql(time),
      );
    }
    {
      map['state'] = Variable<String>(
        $MilestonesTable.$converterstate.toSql(state),
      );
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(
        $MilestonesTable.$convertercompletedAtn.toSql(completedAt),
      );
    }
    return map;
  }

  MilestonesCompanion toCompanion(bool nullToAbsent) {
    return MilestonesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      opportunityId: Value(opportunityId),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      category: Value(category),
      date: Value(date),
      time: time == null && nullToAbsent ? const Value.absent() : Value(time),
      state: Value(state),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory Milestone.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Milestone(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      opportunityId: serializer.fromJson<String>(json['opportunityId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      category: $MilestonesTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      date: serializer.fromJson<LocalDate>(json['date']),
      time: serializer.fromJson<LocalTime?>(json['time']),
      state: $MilestonesTable.$converterstate.fromJson(
        serializer.fromJson<String>(json['state']),
      ),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'opportunityId': serializer.toJson<String>(opportunityId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'category': serializer.toJson<String>(
        $MilestonesTable.$convertercategory.toJson(category),
      ),
      'date': serializer.toJson<LocalDate>(date),
      'time': serializer.toJson<LocalTime?>(time),
      'state': serializer.toJson<String>(
        $MilestonesTable.$converterstate.toJson(state),
      ),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  Milestone copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? opportunityId,
    String? title,
    Value<String?> description = const Value.absent(),
    MilestoneCategory? category,
    LocalDate? date,
    Value<LocalTime?> time = const Value.absent(),
    MilestoneState? state,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => Milestone(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    opportunityId: opportunityId ?? this.opportunityId,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    category: category ?? this.category,
    date: date ?? this.date,
    time: time.present ? time.value : this.time,
    state: state ?? this.state,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  Milestone copyWithCompanion(MilestonesCompanion data) {
    return Milestone(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      opportunityId: data.opportunityId.present
          ? data.opportunityId.value
          : this.opportunityId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      date: data.date.present ? data.date.value : this.date,
      time: data.time.present ? data.time.value : this.time,
      state: data.state.present ? data.state.value : this.state,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Milestone(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('opportunityId: $opportunityId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('time: $time, ')
          ..write('state: $state, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    opportunityId,
    title,
    description,
    category,
    date,
    time,
    state,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Milestone &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.opportunityId == this.opportunityId &&
          other.title == this.title &&
          other.description == this.description &&
          other.category == this.category &&
          other.date == this.date &&
          other.time == this.time &&
          other.state == this.state &&
          other.completedAt == this.completedAt);
}

class MilestonesCompanion extends UpdateCompanion<Milestone> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> opportunityId;
  final Value<String> title;
  final Value<String?> description;
  final Value<MilestoneCategory> category;
  final Value<LocalDate> date;
  final Value<LocalTime?> time;
  final Value<MilestoneState> state;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const MilestonesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.opportunityId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.date = const Value.absent(),
    this.time = const Value.absent(),
    this.state = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MilestonesCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String opportunityId,
    required String title,
    this.description = const Value.absent(),
    required MilestoneCategory category,
    required LocalDate date,
    this.time = const Value.absent(),
    required MilestoneState state,
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       opportunityId = Value(opportunityId),
       title = Value(title),
       category = Value(category),
       date = Value(date),
       state = Value(state);
  static Insertable<Milestone> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? opportunityId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? date,
    Expression<String>? time,
    Expression<String>? state,
    Expression<int>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (opportunityId != null) 'opportunity_id': opportunityId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (date != null) 'date': date,
      if (time != null) 'time': time,
      if (state != null) 'state': state,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MilestonesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? opportunityId,
    Value<String>? title,
    Value<String?>? description,
    Value<MilestoneCategory>? category,
    Value<LocalDate>? date,
    Value<LocalTime?>? time,
    Value<MilestoneState>? state,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return MilestonesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      opportunityId: opportunityId ?? this.opportunityId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      date: date ?? this.date,
      time: time ?? this.time,
      state: state ?? this.state,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $MilestonesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $MilestonesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (opportunityId.present) {
      map['opportunity_id'] = Variable<String>(opportunityId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $MilestonesTable.$convertercategory.toSql(category.value),
      );
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $MilestonesTable.$converterdate.toSql(date.value),
      );
    }
    if (time.present) {
      map['time'] = Variable<String>(
        $MilestonesTable.$convertertimen.toSql(time.value),
      );
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $MilestonesTable.$converterstate.toSql(state.value),
      );
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(
        $MilestonesTable.$convertercompletedAtn.toSql(completedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MilestonesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('opportunityId: $opportunityId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('time: $time, ')
          ..write('state: $state, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OpportunityStatusHistoryTable extends OpportunityStatusHistory
    with TableInfo<$OpportunityStatusHistoryTable, OpportunityStatusChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OpportunityStatusHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opportunityIdMeta = const VerificationMeta(
    'opportunityId',
  );
  @override
  late final GeneratedColumn<String> opportunityId = GeneratedColumn<String>(
    'opportunity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES opportunities (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<OpportunityStatus, String>
  status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OpportunityStatus>(
        $OpportunityStatusHistoryTable.$converterstatus,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> changedAt =
      GeneratedColumn<int>(
        'changed_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $OpportunityStatusHistoryTable.$converterchangedAt,
      );
  @override
  List<GeneratedColumn> get $columns => [id, opportunityId, status, changedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'opportunity_status_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<OpportunityStatusChange> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('opportunity_id')) {
      context.handle(
        _opportunityIdMeta,
        opportunityId.isAcceptableOrUnknown(
          data['opportunity_id']!,
          _opportunityIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_opportunityIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OpportunityStatusChange map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OpportunityStatusChange(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      opportunityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opportunity_id'],
      )!,
      status: $OpportunityStatusHistoryTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      changedAt: $OpportunityStatusHistoryTable.$converterchangedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}changed_at'],
        )!,
      ),
    );
  }

  @override
  $OpportunityStatusHistoryTable createAlias(String alias) {
    return $OpportunityStatusHistoryTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OpportunityStatus, String, String>
  $converterstatus = const EnumNameConverter<OpportunityStatus>(
    OpportunityStatus.values,
  );
  static TypeConverter<DateTime, int> $converterchangedAt =
      const InstantConverter();
}

class OpportunityStatusChange extends DataClass
    implements Insertable<OpportunityStatusChange> {
  final String id;
  final String opportunityId;
  final OpportunityStatus status;
  final DateTime changedAt;
  const OpportunityStatusChange({
    required this.id,
    required this.opportunityId,
    required this.status,
    required this.changedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['opportunity_id'] = Variable<String>(opportunityId);
    {
      map['status'] = Variable<String>(
        $OpportunityStatusHistoryTable.$converterstatus.toSql(status),
      );
    }
    {
      map['changed_at'] = Variable<int>(
        $OpportunityStatusHistoryTable.$converterchangedAt.toSql(changedAt),
      );
    }
    return map;
  }

  OpportunityStatusHistoryCompanion toCompanion(bool nullToAbsent) {
    return OpportunityStatusHistoryCompanion(
      id: Value(id),
      opportunityId: Value(opportunityId),
      status: Value(status),
      changedAt: Value(changedAt),
    );
  }

  factory OpportunityStatusChange.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OpportunityStatusChange(
      id: serializer.fromJson<String>(json['id']),
      opportunityId: serializer.fromJson<String>(json['opportunityId']),
      status: $OpportunityStatusHistoryTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      changedAt: serializer.fromJson<DateTime>(json['changedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'opportunityId': serializer.toJson<String>(opportunityId),
      'status': serializer.toJson<String>(
        $OpportunityStatusHistoryTable.$converterstatus.toJson(status),
      ),
      'changedAt': serializer.toJson<DateTime>(changedAt),
    };
  }

  OpportunityStatusChange copyWith({
    String? id,
    String? opportunityId,
    OpportunityStatus? status,
    DateTime? changedAt,
  }) => OpportunityStatusChange(
    id: id ?? this.id,
    opportunityId: opportunityId ?? this.opportunityId,
    status: status ?? this.status,
    changedAt: changedAt ?? this.changedAt,
  );
  OpportunityStatusChange copyWithCompanion(
    OpportunityStatusHistoryCompanion data,
  ) {
    return OpportunityStatusChange(
      id: data.id.present ? data.id.value : this.id,
      opportunityId: data.opportunityId.present
          ? data.opportunityId.value
          : this.opportunityId,
      status: data.status.present ? data.status.value : this.status,
      changedAt: data.changedAt.present ? data.changedAt.value : this.changedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OpportunityStatusChange(')
          ..write('id: $id, ')
          ..write('opportunityId: $opportunityId, ')
          ..write('status: $status, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, opportunityId, status, changedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OpportunityStatusChange &&
          other.id == this.id &&
          other.opportunityId == this.opportunityId &&
          other.status == this.status &&
          other.changedAt == this.changedAt);
}

class OpportunityStatusHistoryCompanion
    extends UpdateCompanion<OpportunityStatusChange> {
  final Value<String> id;
  final Value<String> opportunityId;
  final Value<OpportunityStatus> status;
  final Value<DateTime> changedAt;
  final Value<int> rowid;
  const OpportunityStatusHistoryCompanion({
    this.id = const Value.absent(),
    this.opportunityId = const Value.absent(),
    this.status = const Value.absent(),
    this.changedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OpportunityStatusHistoryCompanion.insert({
    required String id,
    required String opportunityId,
    required OpportunityStatus status,
    required DateTime changedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       opportunityId = Value(opportunityId),
       status = Value(status),
       changedAt = Value(changedAt);
  static Insertable<OpportunityStatusChange> custom({
    Expression<String>? id,
    Expression<String>? opportunityId,
    Expression<String>? status,
    Expression<int>? changedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (opportunityId != null) 'opportunity_id': opportunityId,
      if (status != null) 'status': status,
      if (changedAt != null) 'changed_at': changedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OpportunityStatusHistoryCompanion copyWith({
    Value<String>? id,
    Value<String>? opportunityId,
    Value<OpportunityStatus>? status,
    Value<DateTime>? changedAt,
    Value<int>? rowid,
  }) {
    return OpportunityStatusHistoryCompanion(
      id: id ?? this.id,
      opportunityId: opportunityId ?? this.opportunityId,
      status: status ?? this.status,
      changedAt: changedAt ?? this.changedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (opportunityId.present) {
      map['opportunity_id'] = Variable<String>(opportunityId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $OpportunityStatusHistoryTable.$converterstatus.toSql(status.value),
      );
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<int>(
        $OpportunityStatusHistoryTable.$converterchangedAt.toSql(
          changedAt.value,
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
    return (StringBuffer('OpportunityStatusHistoryCompanion(')
          ..write('id: $id, ')
          ..write('opportunityId: $opportunityId, ')
          ..write('status: $status, ')
          ..write('changedAt: $changedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InterviewsTable extends Interviews
    with TableInfo<$InterviewsTable, Interview> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InterviewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($InterviewsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($InterviewsTable.$converterupdatedAt);
  static const VerificationMeta _companyMeta = const VerificationMeta(
    'company',
  );
  @override
  late final GeneratedColumn<String> company = GeneratedColumn<String>(
    'company',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobTitleMeta = const VerificationMeta(
    'jobTitle',
  );
  @override
  late final GeneratedColumn<String> jobTitle = GeneratedColumn<String>(
    'job_title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<JobType, String> jobType =
      GeneratedColumn<String>(
        'job_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<JobType>($InterviewsTable.$converterjobType);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> appliedOn =
      GeneratedColumn<String>(
        'applied_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($InterviewsTable.$converterappliedOnn);
  @override
  late final GeneratedColumnWithTypeConverter<InterviewStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<InterviewStatus>($InterviewsTable.$converterstatus);
  static const VerificationMeta _recruiterContactMeta = const VerificationMeta(
    'recruiterContact',
  );
  @override
  late final GeneratedColumn<String> recruiterContact = GeneratedColumn<String>(
    'recruiter_contact',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preparationNotesMeta = const VerificationMeta(
    'preparationNotes',
  );
  @override
  late final GeneratedColumn<String> preparationNotes = GeneratedColumn<String>(
    'preparation_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> followUpOn =
      GeneratedColumn<String>(
        'follow_up_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($InterviewsTable.$converterfollowUpOnn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    company,
    jobTitle,
    jobType,
    appliedOn,
    status,
    recruiterContact,
    preparationNotes,
    followUpOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'interviews';
  @override
  VerificationContext validateIntegrity(
    Insertable<Interview> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('company')) {
      context.handle(
        _companyMeta,
        company.isAcceptableOrUnknown(data['company']!, _companyMeta),
      );
    } else if (isInserting) {
      context.missing(_companyMeta);
    }
    if (data.containsKey('job_title')) {
      context.handle(
        _jobTitleMeta,
        jobTitle.isAcceptableOrUnknown(data['job_title']!, _jobTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_jobTitleMeta);
    }
    if (data.containsKey('recruiter_contact')) {
      context.handle(
        _recruiterContactMeta,
        recruiterContact.isAcceptableOrUnknown(
          data['recruiter_contact']!,
          _recruiterContactMeta,
        ),
      );
    }
    if (data.containsKey('preparation_notes')) {
      context.handle(
        _preparationNotesMeta,
        preparationNotes.isAcceptableOrUnknown(
          data['preparation_notes']!,
          _preparationNotesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Interview map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Interview(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $InterviewsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $InterviewsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      company: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company'],
      )!,
      jobTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job_title'],
      )!,
      jobType: $InterviewsTable.$converterjobType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}job_type'],
        )!,
      ),
      appliedOn: $InterviewsTable.$converterappliedOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}applied_on'],
        ),
      ),
      status: $InterviewsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      recruiterContact: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recruiter_contact'],
      ),
      preparationNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preparation_notes'],
      ),
      followUpOn: $InterviewsTable.$converterfollowUpOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}follow_up_on'],
        ),
      ),
    );
  }

  @override
  $InterviewsTable createAlias(String alias) {
    return $InterviewsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const InstantConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const InstantConverter();
  static JsonTypeConverter2<JobType, String, String> $converterjobType =
      const EnumNameConverter<JobType>(JobType.values);
  static TypeConverter<LocalDate, String> $converterappliedOn =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterappliedOnn =
      NullAwareTypeConverter.wrap($converterappliedOn);
  static JsonTypeConverter2<InterviewStatus, String, String> $converterstatus =
      const EnumNameConverter<InterviewStatus>(InterviewStatus.values);
  static TypeConverter<LocalDate, String> $converterfollowUpOn =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterfollowUpOnn =
      NullAwareTypeConverter.wrap($converterfollowUpOn);
}

class Interview extends DataClass implements Insertable<Interview> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String company;
  final String jobTitle;
  final JobType jobType;
  final LocalDate? appliedOn;
  final InterviewStatus status;
  final String? recruiterContact;
  final String? preparationNotes;
  final LocalDate? followUpOn;
  const Interview({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.company,
    required this.jobTitle,
    required this.jobType,
    this.appliedOn,
    required this.status,
    this.recruiterContact,
    this.preparationNotes,
    this.followUpOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $InterviewsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $InterviewsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['company'] = Variable<String>(company);
    map['job_title'] = Variable<String>(jobTitle);
    {
      map['job_type'] = Variable<String>(
        $InterviewsTable.$converterjobType.toSql(jobType),
      );
    }
    if (!nullToAbsent || appliedOn != null) {
      map['applied_on'] = Variable<String>(
        $InterviewsTable.$converterappliedOnn.toSql(appliedOn),
      );
    }
    {
      map['status'] = Variable<String>(
        $InterviewsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || recruiterContact != null) {
      map['recruiter_contact'] = Variable<String>(recruiterContact);
    }
    if (!nullToAbsent || preparationNotes != null) {
      map['preparation_notes'] = Variable<String>(preparationNotes);
    }
    if (!nullToAbsent || followUpOn != null) {
      map['follow_up_on'] = Variable<String>(
        $InterviewsTable.$converterfollowUpOnn.toSql(followUpOn),
      );
    }
    return map;
  }

  InterviewsCompanion toCompanion(bool nullToAbsent) {
    return InterviewsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      company: Value(company),
      jobTitle: Value(jobTitle),
      jobType: Value(jobType),
      appliedOn: appliedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(appliedOn),
      status: Value(status),
      recruiterContact: recruiterContact == null && nullToAbsent
          ? const Value.absent()
          : Value(recruiterContact),
      preparationNotes: preparationNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(preparationNotes),
      followUpOn: followUpOn == null && nullToAbsent
          ? const Value.absent()
          : Value(followUpOn),
    );
  }

  factory Interview.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Interview(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      company: serializer.fromJson<String>(json['company']),
      jobTitle: serializer.fromJson<String>(json['jobTitle']),
      jobType: $InterviewsTable.$converterjobType.fromJson(
        serializer.fromJson<String>(json['jobType']),
      ),
      appliedOn: serializer.fromJson<LocalDate?>(json['appliedOn']),
      status: $InterviewsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      recruiterContact: serializer.fromJson<String?>(json['recruiterContact']),
      preparationNotes: serializer.fromJson<String?>(json['preparationNotes']),
      followUpOn: serializer.fromJson<LocalDate?>(json['followUpOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'company': serializer.toJson<String>(company),
      'jobTitle': serializer.toJson<String>(jobTitle),
      'jobType': serializer.toJson<String>(
        $InterviewsTable.$converterjobType.toJson(jobType),
      ),
      'appliedOn': serializer.toJson<LocalDate?>(appliedOn),
      'status': serializer.toJson<String>(
        $InterviewsTable.$converterstatus.toJson(status),
      ),
      'recruiterContact': serializer.toJson<String?>(recruiterContact),
      'preparationNotes': serializer.toJson<String?>(preparationNotes),
      'followUpOn': serializer.toJson<LocalDate?>(followUpOn),
    };
  }

  Interview copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? company,
    String? jobTitle,
    JobType? jobType,
    Value<LocalDate?> appliedOn = const Value.absent(),
    InterviewStatus? status,
    Value<String?> recruiterContact = const Value.absent(),
    Value<String?> preparationNotes = const Value.absent(),
    Value<LocalDate?> followUpOn = const Value.absent(),
  }) => Interview(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    company: company ?? this.company,
    jobTitle: jobTitle ?? this.jobTitle,
    jobType: jobType ?? this.jobType,
    appliedOn: appliedOn.present ? appliedOn.value : this.appliedOn,
    status: status ?? this.status,
    recruiterContact: recruiterContact.present
        ? recruiterContact.value
        : this.recruiterContact,
    preparationNotes: preparationNotes.present
        ? preparationNotes.value
        : this.preparationNotes,
    followUpOn: followUpOn.present ? followUpOn.value : this.followUpOn,
  );
  Interview copyWithCompanion(InterviewsCompanion data) {
    return Interview(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      company: data.company.present ? data.company.value : this.company,
      jobTitle: data.jobTitle.present ? data.jobTitle.value : this.jobTitle,
      jobType: data.jobType.present ? data.jobType.value : this.jobType,
      appliedOn: data.appliedOn.present ? data.appliedOn.value : this.appliedOn,
      status: data.status.present ? data.status.value : this.status,
      recruiterContact: data.recruiterContact.present
          ? data.recruiterContact.value
          : this.recruiterContact,
      preparationNotes: data.preparationNotes.present
          ? data.preparationNotes.value
          : this.preparationNotes,
      followUpOn: data.followUpOn.present
          ? data.followUpOn.value
          : this.followUpOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Interview(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('company: $company, ')
          ..write('jobTitle: $jobTitle, ')
          ..write('jobType: $jobType, ')
          ..write('appliedOn: $appliedOn, ')
          ..write('status: $status, ')
          ..write('recruiterContact: $recruiterContact, ')
          ..write('preparationNotes: $preparationNotes, ')
          ..write('followUpOn: $followUpOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    company,
    jobTitle,
    jobType,
    appliedOn,
    status,
    recruiterContact,
    preparationNotes,
    followUpOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Interview &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.company == this.company &&
          other.jobTitle == this.jobTitle &&
          other.jobType == this.jobType &&
          other.appliedOn == this.appliedOn &&
          other.status == this.status &&
          other.recruiterContact == this.recruiterContact &&
          other.preparationNotes == this.preparationNotes &&
          other.followUpOn == this.followUpOn);
}

class InterviewsCompanion extends UpdateCompanion<Interview> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> company;
  final Value<String> jobTitle;
  final Value<JobType> jobType;
  final Value<LocalDate?> appliedOn;
  final Value<InterviewStatus> status;
  final Value<String?> recruiterContact;
  final Value<String?> preparationNotes;
  final Value<LocalDate?> followUpOn;
  final Value<int> rowid;
  const InterviewsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.company = const Value.absent(),
    this.jobTitle = const Value.absent(),
    this.jobType = const Value.absent(),
    this.appliedOn = const Value.absent(),
    this.status = const Value.absent(),
    this.recruiterContact = const Value.absent(),
    this.preparationNotes = const Value.absent(),
    this.followUpOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InterviewsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String company,
    required String jobTitle,
    required JobType jobType,
    this.appliedOn = const Value.absent(),
    required InterviewStatus status,
    this.recruiterContact = const Value.absent(),
    this.preparationNotes = const Value.absent(),
    this.followUpOn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       company = Value(company),
       jobTitle = Value(jobTitle),
       jobType = Value(jobType),
       status = Value(status);
  static Insertable<Interview> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? company,
    Expression<String>? jobTitle,
    Expression<String>? jobType,
    Expression<String>? appliedOn,
    Expression<String>? status,
    Expression<String>? recruiterContact,
    Expression<String>? preparationNotes,
    Expression<String>? followUpOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (company != null) 'company': company,
      if (jobTitle != null) 'job_title': jobTitle,
      if (jobType != null) 'job_type': jobType,
      if (appliedOn != null) 'applied_on': appliedOn,
      if (status != null) 'status': status,
      if (recruiterContact != null) 'recruiter_contact': recruiterContact,
      if (preparationNotes != null) 'preparation_notes': preparationNotes,
      if (followUpOn != null) 'follow_up_on': followUpOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InterviewsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? company,
    Value<String>? jobTitle,
    Value<JobType>? jobType,
    Value<LocalDate?>? appliedOn,
    Value<InterviewStatus>? status,
    Value<String?>? recruiterContact,
    Value<String?>? preparationNotes,
    Value<LocalDate?>? followUpOn,
    Value<int>? rowid,
  }) {
    return InterviewsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      company: company ?? this.company,
      jobTitle: jobTitle ?? this.jobTitle,
      jobType: jobType ?? this.jobType,
      appliedOn: appliedOn ?? this.appliedOn,
      status: status ?? this.status,
      recruiterContact: recruiterContact ?? this.recruiterContact,
      preparationNotes: preparationNotes ?? this.preparationNotes,
      followUpOn: followUpOn ?? this.followUpOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $InterviewsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $InterviewsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (company.present) {
      map['company'] = Variable<String>(company.value);
    }
    if (jobTitle.present) {
      map['job_title'] = Variable<String>(jobTitle.value);
    }
    if (jobType.present) {
      map['job_type'] = Variable<String>(
        $InterviewsTable.$converterjobType.toSql(jobType.value),
      );
    }
    if (appliedOn.present) {
      map['applied_on'] = Variable<String>(
        $InterviewsTable.$converterappliedOnn.toSql(appliedOn.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $InterviewsTable.$converterstatus.toSql(status.value),
      );
    }
    if (recruiterContact.present) {
      map['recruiter_contact'] = Variable<String>(recruiterContact.value);
    }
    if (preparationNotes.present) {
      map['preparation_notes'] = Variable<String>(preparationNotes.value);
    }
    if (followUpOn.present) {
      map['follow_up_on'] = Variable<String>(
        $InterviewsTable.$converterfollowUpOnn.toSql(followUpOn.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InterviewsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('company: $company, ')
          ..write('jobTitle: $jobTitle, ')
          ..write('jobType: $jobType, ')
          ..write('appliedOn: $appliedOn, ')
          ..write('status: $status, ')
          ..write('recruiterContact: $recruiterContact, ')
          ..write('preparationNotes: $preparationNotes, ')
          ..write('followUpOn: $followUpOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InterviewRoundsTable extends InterviewRounds
    with TableInfo<$InterviewRoundsTable, InterviewRound> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InterviewRoundsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($InterviewRoundsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($InterviewRoundsTable.$converterupdatedAt);
  static const VerificationMeta _interviewIdMeta = const VerificationMeta(
    'interviewId',
  );
  @override
  late final GeneratedColumn<String> interviewId = GeneratedColumn<String>(
    'interview_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES interviews (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RoundKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RoundKind>($InterviewRoundsTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($InterviewRoundsTable.$converterdate);
  @override
  late final GeneratedColumnWithTypeConverter<LocalTime?, String> time =
      GeneratedColumn<String>(
        'time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalTime?>($InterviewRoundsTable.$convertertimen);
  @override
  late final GeneratedColumnWithTypeConverter<InterviewMode, String> mode =
      GeneratedColumn<String>(
        'mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<InterviewMode>($InterviewRoundsTable.$convertermode);
  static const VerificationMeta _meetingUrlMeta = const VerificationMeta(
    'meetingUrl',
  );
  @override
  late final GeneratedColumn<String> meetingUrl = GeneratedColumn<String>(
    'meeting_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _venueMeta = const VerificationMeta('venue');
  @override
  late final GeneratedColumn<String> venue = GeneratedColumn<String>(
    'venue',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RoundState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RoundState>($InterviewRoundsTable.$converterstate);
  @override
  late final GeneratedColumnWithTypeConverter<RoundOutcome, String> outcome =
      GeneratedColumn<String>(
        'outcome',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RoundOutcome>($InterviewRoundsTable.$converteroutcome);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    interviewId,
    title,
    kind,
    date,
    time,
    mode,
    meetingUrl,
    venue,
    state,
    outcome,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'interview_rounds';
  @override
  VerificationContext validateIntegrity(
    Insertable<InterviewRound> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('interview_id')) {
      context.handle(
        _interviewIdMeta,
        interviewId.isAcceptableOrUnknown(
          data['interview_id']!,
          _interviewIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_interviewIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('meeting_url')) {
      context.handle(
        _meetingUrlMeta,
        meetingUrl.isAcceptableOrUnknown(data['meeting_url']!, _meetingUrlMeta),
      );
    }
    if (data.containsKey('venue')) {
      context.handle(
        _venueMeta,
        venue.isAcceptableOrUnknown(data['venue']!, _venueMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InterviewRound map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InterviewRound(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $InterviewRoundsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $InterviewRoundsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      interviewId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interview_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      kind: $InterviewRoundsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      date: $InterviewRoundsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      time: $InterviewRoundsTable.$convertertimen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}time'],
        ),
      ),
      mode: $InterviewRoundsTable.$convertermode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mode'],
        )!,
      ),
      meetingUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meeting_url'],
      ),
      venue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}venue'],
      ),
      state: $InterviewRoundsTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
      outcome: $InterviewRoundsTable.$converteroutcome.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        )!,
      ),
    );
  }

  @override
  $InterviewRoundsTable createAlias(String alias) {
    return $InterviewRoundsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const InstantConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const InstantConverter();
  static JsonTypeConverter2<RoundKind, String, String> $converterkind =
      const EnumNameConverter<RoundKind>(RoundKind.values);
  static TypeConverter<LocalDate, String> $converterdate =
      const LocalDateConverter();
  static TypeConverter<LocalTime, String> $convertertime =
      const LocalTimeConverter();
  static TypeConverter<LocalTime?, String?> $convertertimen =
      NullAwareTypeConverter.wrap($convertertime);
  static JsonTypeConverter2<InterviewMode, String, String> $convertermode =
      const EnumNameConverter<InterviewMode>(InterviewMode.values);
  static JsonTypeConverter2<RoundState, String, String> $converterstate =
      const EnumNameConverter<RoundState>(RoundState.values);
  static JsonTypeConverter2<RoundOutcome, String, String> $converteroutcome =
      const EnumNameConverter<RoundOutcome>(RoundOutcome.values);
}

class InterviewRound extends DataClass implements Insertable<InterviewRound> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String interviewId;
  final String title;
  final RoundKind kind;
  final LocalDate date;
  final LocalTime? time;
  final InterviewMode mode;
  final String? meetingUrl;
  final String? venue;
  final RoundState state;
  final RoundOutcome outcome;
  const InterviewRound({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.interviewId,
    required this.title,
    required this.kind,
    required this.date,
    this.time,
    required this.mode,
    this.meetingUrl,
    this.venue,
    required this.state,
    required this.outcome,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $InterviewRoundsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $InterviewRoundsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['interview_id'] = Variable<String>(interviewId);
    map['title'] = Variable<String>(title);
    {
      map['kind'] = Variable<String>(
        $InterviewRoundsTable.$converterkind.toSql(kind),
      );
    }
    {
      map['date'] = Variable<String>(
        $InterviewRoundsTable.$converterdate.toSql(date),
      );
    }
    if (!nullToAbsent || time != null) {
      map['time'] = Variable<String>(
        $InterviewRoundsTable.$convertertimen.toSql(time),
      );
    }
    {
      map['mode'] = Variable<String>(
        $InterviewRoundsTable.$convertermode.toSql(mode),
      );
    }
    if (!nullToAbsent || meetingUrl != null) {
      map['meeting_url'] = Variable<String>(meetingUrl);
    }
    if (!nullToAbsent || venue != null) {
      map['venue'] = Variable<String>(venue);
    }
    {
      map['state'] = Variable<String>(
        $InterviewRoundsTable.$converterstate.toSql(state),
      );
    }
    {
      map['outcome'] = Variable<String>(
        $InterviewRoundsTable.$converteroutcome.toSql(outcome),
      );
    }
    return map;
  }

  InterviewRoundsCompanion toCompanion(bool nullToAbsent) {
    return InterviewRoundsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      interviewId: Value(interviewId),
      title: Value(title),
      kind: Value(kind),
      date: Value(date),
      time: time == null && nullToAbsent ? const Value.absent() : Value(time),
      mode: Value(mode),
      meetingUrl: meetingUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(meetingUrl),
      venue: venue == null && nullToAbsent
          ? const Value.absent()
          : Value(venue),
      state: Value(state),
      outcome: Value(outcome),
    );
  }

  factory InterviewRound.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InterviewRound(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      interviewId: serializer.fromJson<String>(json['interviewId']),
      title: serializer.fromJson<String>(json['title']),
      kind: $InterviewRoundsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      date: serializer.fromJson<LocalDate>(json['date']),
      time: serializer.fromJson<LocalTime?>(json['time']),
      mode: $InterviewRoundsTable.$convertermode.fromJson(
        serializer.fromJson<String>(json['mode']),
      ),
      meetingUrl: serializer.fromJson<String?>(json['meetingUrl']),
      venue: serializer.fromJson<String?>(json['venue']),
      state: $InterviewRoundsTable.$converterstate.fromJson(
        serializer.fromJson<String>(json['state']),
      ),
      outcome: $InterviewRoundsTable.$converteroutcome.fromJson(
        serializer.fromJson<String>(json['outcome']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'interviewId': serializer.toJson<String>(interviewId),
      'title': serializer.toJson<String>(title),
      'kind': serializer.toJson<String>(
        $InterviewRoundsTable.$converterkind.toJson(kind),
      ),
      'date': serializer.toJson<LocalDate>(date),
      'time': serializer.toJson<LocalTime?>(time),
      'mode': serializer.toJson<String>(
        $InterviewRoundsTable.$convertermode.toJson(mode),
      ),
      'meetingUrl': serializer.toJson<String?>(meetingUrl),
      'venue': serializer.toJson<String?>(venue),
      'state': serializer.toJson<String>(
        $InterviewRoundsTable.$converterstate.toJson(state),
      ),
      'outcome': serializer.toJson<String>(
        $InterviewRoundsTable.$converteroutcome.toJson(outcome),
      ),
    };
  }

  InterviewRound copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? interviewId,
    String? title,
    RoundKind? kind,
    LocalDate? date,
    Value<LocalTime?> time = const Value.absent(),
    InterviewMode? mode,
    Value<String?> meetingUrl = const Value.absent(),
    Value<String?> venue = const Value.absent(),
    RoundState? state,
    RoundOutcome? outcome,
  }) => InterviewRound(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    interviewId: interviewId ?? this.interviewId,
    title: title ?? this.title,
    kind: kind ?? this.kind,
    date: date ?? this.date,
    time: time.present ? time.value : this.time,
    mode: mode ?? this.mode,
    meetingUrl: meetingUrl.present ? meetingUrl.value : this.meetingUrl,
    venue: venue.present ? venue.value : this.venue,
    state: state ?? this.state,
    outcome: outcome ?? this.outcome,
  );
  InterviewRound copyWithCompanion(InterviewRoundsCompanion data) {
    return InterviewRound(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      interviewId: data.interviewId.present
          ? data.interviewId.value
          : this.interviewId,
      title: data.title.present ? data.title.value : this.title,
      kind: data.kind.present ? data.kind.value : this.kind,
      date: data.date.present ? data.date.value : this.date,
      time: data.time.present ? data.time.value : this.time,
      mode: data.mode.present ? data.mode.value : this.mode,
      meetingUrl: data.meetingUrl.present
          ? data.meetingUrl.value
          : this.meetingUrl,
      venue: data.venue.present ? data.venue.value : this.venue,
      state: data.state.present ? data.state.value : this.state,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InterviewRound(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('interviewId: $interviewId, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('date: $date, ')
          ..write('time: $time, ')
          ..write('mode: $mode, ')
          ..write('meetingUrl: $meetingUrl, ')
          ..write('venue: $venue, ')
          ..write('state: $state, ')
          ..write('outcome: $outcome')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    interviewId,
    title,
    kind,
    date,
    time,
    mode,
    meetingUrl,
    venue,
    state,
    outcome,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InterviewRound &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.interviewId == this.interviewId &&
          other.title == this.title &&
          other.kind == this.kind &&
          other.date == this.date &&
          other.time == this.time &&
          other.mode == this.mode &&
          other.meetingUrl == this.meetingUrl &&
          other.venue == this.venue &&
          other.state == this.state &&
          other.outcome == this.outcome);
}

class InterviewRoundsCompanion extends UpdateCompanion<InterviewRound> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> interviewId;
  final Value<String> title;
  final Value<RoundKind> kind;
  final Value<LocalDate> date;
  final Value<LocalTime?> time;
  final Value<InterviewMode> mode;
  final Value<String?> meetingUrl;
  final Value<String?> venue;
  final Value<RoundState> state;
  final Value<RoundOutcome> outcome;
  final Value<int> rowid;
  const InterviewRoundsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.interviewId = const Value.absent(),
    this.title = const Value.absent(),
    this.kind = const Value.absent(),
    this.date = const Value.absent(),
    this.time = const Value.absent(),
    this.mode = const Value.absent(),
    this.meetingUrl = const Value.absent(),
    this.venue = const Value.absent(),
    this.state = const Value.absent(),
    this.outcome = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InterviewRoundsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String interviewId,
    required String title,
    required RoundKind kind,
    required LocalDate date,
    this.time = const Value.absent(),
    required InterviewMode mode,
    this.meetingUrl = const Value.absent(),
    this.venue = const Value.absent(),
    required RoundState state,
    required RoundOutcome outcome,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       interviewId = Value(interviewId),
       title = Value(title),
       kind = Value(kind),
       date = Value(date),
       mode = Value(mode),
       state = Value(state),
       outcome = Value(outcome);
  static Insertable<InterviewRound> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? interviewId,
    Expression<String>? title,
    Expression<String>? kind,
    Expression<String>? date,
    Expression<String>? time,
    Expression<String>? mode,
    Expression<String>? meetingUrl,
    Expression<String>? venue,
    Expression<String>? state,
    Expression<String>? outcome,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (interviewId != null) 'interview_id': interviewId,
      if (title != null) 'title': title,
      if (kind != null) 'kind': kind,
      if (date != null) 'date': date,
      if (time != null) 'time': time,
      if (mode != null) 'mode': mode,
      if (meetingUrl != null) 'meeting_url': meetingUrl,
      if (venue != null) 'venue': venue,
      if (state != null) 'state': state,
      if (outcome != null) 'outcome': outcome,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InterviewRoundsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? interviewId,
    Value<String>? title,
    Value<RoundKind>? kind,
    Value<LocalDate>? date,
    Value<LocalTime?>? time,
    Value<InterviewMode>? mode,
    Value<String?>? meetingUrl,
    Value<String?>? venue,
    Value<RoundState>? state,
    Value<RoundOutcome>? outcome,
    Value<int>? rowid,
  }) {
    return InterviewRoundsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      interviewId: interviewId ?? this.interviewId,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      date: date ?? this.date,
      time: time ?? this.time,
      mode: mode ?? this.mode,
      meetingUrl: meetingUrl ?? this.meetingUrl,
      venue: venue ?? this.venue,
      state: state ?? this.state,
      outcome: outcome ?? this.outcome,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $InterviewRoundsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $InterviewRoundsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (interviewId.present) {
      map['interview_id'] = Variable<String>(interviewId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $InterviewRoundsTable.$converterkind.toSql(kind.value),
      );
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $InterviewRoundsTable.$converterdate.toSql(date.value),
      );
    }
    if (time.present) {
      map['time'] = Variable<String>(
        $InterviewRoundsTable.$convertertimen.toSql(time.value),
      );
    }
    if (mode.present) {
      map['mode'] = Variable<String>(
        $InterviewRoundsTable.$convertermode.toSql(mode.value),
      );
    }
    if (meetingUrl.present) {
      map['meeting_url'] = Variable<String>(meetingUrl.value);
    }
    if (venue.present) {
      map['venue'] = Variable<String>(venue.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $InterviewRoundsTable.$converterstate.toSql(state.value),
      );
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $InterviewRoundsTable.$converteroutcome.toSql(outcome.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InterviewRoundsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('interviewId: $interviewId, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('date: $date, ')
          ..write('time: $time, ')
          ..write('mode: $mode, ')
          ..write('meetingUrl: $meetingUrl, ')
          ..write('venue: $venue, ')
          ..write('state: $state, ')
          ..write('outcome: $outcome, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InterviewChecklistItemsTable extends InterviewChecklistItems
    with TableInfo<$InterviewChecklistItemsTable, ChecklistItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InterviewChecklistItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _interviewIdMeta = const VerificationMeta(
    'interviewId',
  );
  @override
  late final GeneratedColumn<String> interviewId = GeneratedColumn<String>(
    'interview_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES interviews (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ChecklistKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ChecklistKind>(
        $InterviewChecklistItemsTable.$converterkind,
      );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDoneMeta = const VerificationMeta('isDone');
  @override
  late final GeneratedColumn<bool> isDone = GeneratedColumn<bool>(
    'is_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_done" IN (0, 1))',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    interviewId,
    kind,
    label,
    isDone,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'interview_checklist_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChecklistItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('interview_id')) {
      context.handle(
        _interviewIdMeta,
        interviewId.isAcceptableOrUnknown(
          data['interview_id']!,
          _interviewIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_interviewIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('is_done')) {
      context.handle(
        _isDoneMeta,
        isDone.isAcceptableOrUnknown(data['is_done']!, _isDoneMeta),
      );
    } else if (isInserting) {
      context.missing(_isDoneMeta);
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
  ChecklistItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChecklistItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      interviewId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interview_id'],
      )!,
      kind: $InterviewChecklistItemsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      isDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_done'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $InterviewChecklistItemsTable createAlias(String alias) {
    return $InterviewChecklistItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ChecklistKind, String, String> $converterkind =
      const EnumNameConverter<ChecklistKind>(ChecklistKind.values);
}

class ChecklistItem extends DataClass implements Insertable<ChecklistItem> {
  final String id;
  final String interviewId;
  final ChecklistKind kind;
  final String label;
  final bool isDone;
  final int position;
  const ChecklistItem({
    required this.id,
    required this.interviewId,
    required this.kind,
    required this.label,
    required this.isDone,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['interview_id'] = Variable<String>(interviewId);
    {
      map['kind'] = Variable<String>(
        $InterviewChecklistItemsTable.$converterkind.toSql(kind),
      );
    }
    map['label'] = Variable<String>(label);
    map['is_done'] = Variable<bool>(isDone);
    map['position'] = Variable<int>(position);
    return map;
  }

  InterviewChecklistItemsCompanion toCompanion(bool nullToAbsent) {
    return InterviewChecklistItemsCompanion(
      id: Value(id),
      interviewId: Value(interviewId),
      kind: Value(kind),
      label: Value(label),
      isDone: Value(isDone),
      position: Value(position),
    );
  }

  factory ChecklistItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChecklistItem(
      id: serializer.fromJson<String>(json['id']),
      interviewId: serializer.fromJson<String>(json['interviewId']),
      kind: $InterviewChecklistItemsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      label: serializer.fromJson<String>(json['label']),
      isDone: serializer.fromJson<bool>(json['isDone']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'interviewId': serializer.toJson<String>(interviewId),
      'kind': serializer.toJson<String>(
        $InterviewChecklistItemsTable.$converterkind.toJson(kind),
      ),
      'label': serializer.toJson<String>(label),
      'isDone': serializer.toJson<bool>(isDone),
      'position': serializer.toJson<int>(position),
    };
  }

  ChecklistItem copyWith({
    String? id,
    String? interviewId,
    ChecklistKind? kind,
    String? label,
    bool? isDone,
    int? position,
  }) => ChecklistItem(
    id: id ?? this.id,
    interviewId: interviewId ?? this.interviewId,
    kind: kind ?? this.kind,
    label: label ?? this.label,
    isDone: isDone ?? this.isDone,
    position: position ?? this.position,
  );
  ChecklistItem copyWithCompanion(InterviewChecklistItemsCompanion data) {
    return ChecklistItem(
      id: data.id.present ? data.id.value : this.id,
      interviewId: data.interviewId.present
          ? data.interviewId.value
          : this.interviewId,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
      isDone: data.isDone.present ? data.isDone.value : this.isDone,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistItem(')
          ..write('id: $id, ')
          ..write('interviewId: $interviewId, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('isDone: $isDone, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, interviewId, kind, label, isDone, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChecklistItem &&
          other.id == this.id &&
          other.interviewId == this.interviewId &&
          other.kind == this.kind &&
          other.label == this.label &&
          other.isDone == this.isDone &&
          other.position == this.position);
}

class InterviewChecklistItemsCompanion extends UpdateCompanion<ChecklistItem> {
  final Value<String> id;
  final Value<String> interviewId;
  final Value<ChecklistKind> kind;
  final Value<String> label;
  final Value<bool> isDone;
  final Value<int> position;
  final Value<int> rowid;
  const InterviewChecklistItemsCompanion({
    this.id = const Value.absent(),
    this.interviewId = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.isDone = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InterviewChecklistItemsCompanion.insert({
    required String id,
    required String interviewId,
    required ChecklistKind kind,
    required String label,
    required bool isDone,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       interviewId = Value(interviewId),
       kind = Value(kind),
       label = Value(label),
       isDone = Value(isDone),
       position = Value(position);
  static Insertable<ChecklistItem> custom({
    Expression<String>? id,
    Expression<String>? interviewId,
    Expression<String>? kind,
    Expression<String>? label,
    Expression<bool>? isDone,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (interviewId != null) 'interview_id': interviewId,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
      if (isDone != null) 'is_done': isDone,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InterviewChecklistItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? interviewId,
    Value<ChecklistKind>? kind,
    Value<String>? label,
    Value<bool>? isDone,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return InterviewChecklistItemsCompanion(
      id: id ?? this.id,
      interviewId: interviewId ?? this.interviewId,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      isDone: isDone ?? this.isDone,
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
    if (interviewId.present) {
      map['interview_id'] = Variable<String>(interviewId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $InterviewChecklistItemsTable.$converterkind.toSql(kind.value),
      );
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (isDone.present) {
      map['is_done'] = Variable<bool>(isDone.value);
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
    return (StringBuffer('InterviewChecklistItemsCompanion(')
          ..write('id: $id, ')
          ..write('interviewId: $interviewId, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('isDone: $isDone, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InterviewStatusHistoryTable extends InterviewStatusHistory
    with TableInfo<$InterviewStatusHistoryTable, InterviewStatusChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InterviewStatusHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _interviewIdMeta = const VerificationMeta(
    'interviewId',
  );
  @override
  late final GeneratedColumn<String> interviewId = GeneratedColumn<String>(
    'interview_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES interviews (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<InterviewStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<InterviewStatus>(
        $InterviewStatusHistoryTable.$converterstatus,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> changedAt =
      GeneratedColumn<int>(
        'changed_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $InterviewStatusHistoryTable.$converterchangedAt,
      );
  @override
  List<GeneratedColumn> get $columns => [id, interviewId, status, changedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'interview_status_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<InterviewStatusChange> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('interview_id')) {
      context.handle(
        _interviewIdMeta,
        interviewId.isAcceptableOrUnknown(
          data['interview_id']!,
          _interviewIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_interviewIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InterviewStatusChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InterviewStatusChange(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      interviewId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interview_id'],
      )!,
      status: $InterviewStatusHistoryTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      changedAt: $InterviewStatusHistoryTable.$converterchangedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}changed_at'],
        )!,
      ),
    );
  }

  @override
  $InterviewStatusHistoryTable createAlias(String alias) {
    return $InterviewStatusHistoryTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<InterviewStatus, String, String> $converterstatus =
      const EnumNameConverter<InterviewStatus>(InterviewStatus.values);
  static TypeConverter<DateTime, int> $converterchangedAt =
      const InstantConverter();
}

class InterviewStatusChange extends DataClass
    implements Insertable<InterviewStatusChange> {
  final String id;
  final String interviewId;
  final InterviewStatus status;
  final DateTime changedAt;
  const InterviewStatusChange({
    required this.id,
    required this.interviewId,
    required this.status,
    required this.changedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['interview_id'] = Variable<String>(interviewId);
    {
      map['status'] = Variable<String>(
        $InterviewStatusHistoryTable.$converterstatus.toSql(status),
      );
    }
    {
      map['changed_at'] = Variable<int>(
        $InterviewStatusHistoryTable.$converterchangedAt.toSql(changedAt),
      );
    }
    return map;
  }

  InterviewStatusHistoryCompanion toCompanion(bool nullToAbsent) {
    return InterviewStatusHistoryCompanion(
      id: Value(id),
      interviewId: Value(interviewId),
      status: Value(status),
      changedAt: Value(changedAt),
    );
  }

  factory InterviewStatusChange.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InterviewStatusChange(
      id: serializer.fromJson<String>(json['id']),
      interviewId: serializer.fromJson<String>(json['interviewId']),
      status: $InterviewStatusHistoryTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      changedAt: serializer.fromJson<DateTime>(json['changedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'interviewId': serializer.toJson<String>(interviewId),
      'status': serializer.toJson<String>(
        $InterviewStatusHistoryTable.$converterstatus.toJson(status),
      ),
      'changedAt': serializer.toJson<DateTime>(changedAt),
    };
  }

  InterviewStatusChange copyWith({
    String? id,
    String? interviewId,
    InterviewStatus? status,
    DateTime? changedAt,
  }) => InterviewStatusChange(
    id: id ?? this.id,
    interviewId: interviewId ?? this.interviewId,
    status: status ?? this.status,
    changedAt: changedAt ?? this.changedAt,
  );
  InterviewStatusChange copyWithCompanion(
    InterviewStatusHistoryCompanion data,
  ) {
    return InterviewStatusChange(
      id: data.id.present ? data.id.value : this.id,
      interviewId: data.interviewId.present
          ? data.interviewId.value
          : this.interviewId,
      status: data.status.present ? data.status.value : this.status,
      changedAt: data.changedAt.present ? data.changedAt.value : this.changedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InterviewStatusChange(')
          ..write('id: $id, ')
          ..write('interviewId: $interviewId, ')
          ..write('status: $status, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, interviewId, status, changedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InterviewStatusChange &&
          other.id == this.id &&
          other.interviewId == this.interviewId &&
          other.status == this.status &&
          other.changedAt == this.changedAt);
}

class InterviewStatusHistoryCompanion
    extends UpdateCompanion<InterviewStatusChange> {
  final Value<String> id;
  final Value<String> interviewId;
  final Value<InterviewStatus> status;
  final Value<DateTime> changedAt;
  final Value<int> rowid;
  const InterviewStatusHistoryCompanion({
    this.id = const Value.absent(),
    this.interviewId = const Value.absent(),
    this.status = const Value.absent(),
    this.changedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InterviewStatusHistoryCompanion.insert({
    required String id,
    required String interviewId,
    required InterviewStatus status,
    required DateTime changedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       interviewId = Value(interviewId),
       status = Value(status),
       changedAt = Value(changedAt);
  static Insertable<InterviewStatusChange> custom({
    Expression<String>? id,
    Expression<String>? interviewId,
    Expression<String>? status,
    Expression<int>? changedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (interviewId != null) 'interview_id': interviewId,
      if (status != null) 'status': status,
      if (changedAt != null) 'changed_at': changedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InterviewStatusHistoryCompanion copyWith({
    Value<String>? id,
    Value<String>? interviewId,
    Value<InterviewStatus>? status,
    Value<DateTime>? changedAt,
    Value<int>? rowid,
  }) {
    return InterviewStatusHistoryCompanion(
      id: id ?? this.id,
      interviewId: interviewId ?? this.interviewId,
      status: status ?? this.status,
      changedAt: changedAt ?? this.changedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (interviewId.present) {
      map['interview_id'] = Variable<String>(interviewId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $InterviewStatusHistoryTable.$converterstatus.toSql(status.value),
      );
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<int>(
        $InterviewStatusHistoryTable.$converterchangedAt.toSql(changedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InterviewStatusHistoryCompanion(')
          ..write('id: $id, ')
          ..write('interviewId: $interviewId, ')
          ..write('status: $status, ')
          ..write('changedAt: $changedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventsTable extends Events with TableInfo<$EventsTable, Event> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EventsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EventsTable.$converterupdatedAt);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EventCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EventCategory>($EventsTable.$convertercategory);
  static const VerificationMeta _personOrOrganizerMeta = const VerificationMeta(
    'personOrOrganizer',
  );
  @override
  late final GeneratedColumn<String> personOrOrganizer =
      GeneratedColumn<String>(
        'person_or_organizer',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($EventsTable.$converterdate);
  @override
  late final GeneratedColumnWithTypeConverter<LocalTime?, String> startTime =
      GeneratedColumn<String>(
        'start_time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalTime?>($EventsTable.$converterstartTimen);
  @override
  late final GeneratedColumnWithTypeConverter<LocalTime?, String> endTime =
      GeneratedColumn<String>(
        'end_time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalTime?>($EventsTable.$converterendTimen);
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Recurrence, String> recurrence =
      GeneratedColumn<String>(
        'recurrence',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Recurrence>($EventsTable.$converterrecurrence);
  static const VerificationMeta _recurrenceIntervalMeta =
      const VerificationMeta('recurrenceInterval');
  @override
  late final GeneratedColumn<int> recurrenceInterval = GeneratedColumn<int>(
    'recurrence_interval',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recurrenceWeekdaysMeta =
      const VerificationMeta('recurrenceWeekdays');
  @override
  late final GeneratedColumn<int> recurrenceWeekdays = GeneratedColumn<int>(
    'recurrence_weekdays',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String>
  recurrenceUntil = GeneratedColumn<String>(
    'recurrence_until',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<LocalDate?>($EventsTable.$converterrecurrenceUntiln);
  @override
  late final GeneratedColumnWithTypeConverter<LeapDayRule, String> leapDayRule =
      GeneratedColumn<String>(
        'leap_day_rule',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LeapDayRule>($EventsTable.$converterleapDayRule);
  static const VerificationMeta _linkMeta = const VerificationMeta('link');
  @override
  late final GeneratedColumn<String> link = GeneratedColumn<String>(
    'link',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    name,
    category,
    personOrOrganizer,
    date,
    startTime,
    endTime,
    location,
    description,
    recurrence,
    recurrenceInterval,
    recurrenceWeekdays,
    recurrenceUntil,
    leapDayRule,
    link,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<Event> instance, {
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
    if (data.containsKey('person_or_organizer')) {
      context.handle(
        _personOrOrganizerMeta,
        personOrOrganizer.isAcceptableOrUnknown(
          data['person_or_organizer']!,
          _personOrOrganizerMeta,
        ),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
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
    if (data.containsKey('recurrence_interval')) {
      context.handle(
        _recurrenceIntervalMeta,
        recurrenceInterval.isAcceptableOrUnknown(
          data['recurrence_interval']!,
          _recurrenceIntervalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recurrenceIntervalMeta);
    }
    if (data.containsKey('recurrence_weekdays')) {
      context.handle(
        _recurrenceWeekdaysMeta,
        recurrenceWeekdays.isAcceptableOrUnknown(
          data['recurrence_weekdays']!,
          _recurrenceWeekdaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recurrenceWeekdaysMeta);
    }
    if (data.containsKey('link')) {
      context.handle(
        _linkMeta,
        link.isAcceptableOrUnknown(data['link']!, _linkMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Event map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Event(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $EventsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $EventsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: $EventsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      personOrOrganizer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_or_organizer'],
      ),
      date: $EventsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      startTime: $EventsTable.$converterstartTimen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}start_time'],
        ),
      ),
      endTime: $EventsTable.$converterendTimen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}end_time'],
        ),
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      recurrence: $EventsTable.$converterrecurrence.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}recurrence'],
        )!,
      ),
      recurrenceInterval: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurrence_interval'],
      )!,
      recurrenceWeekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurrence_weekdays'],
      )!,
      recurrenceUntil: $EventsTable.$converterrecurrenceUntiln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}recurrence_until'],
        ),
      ),
      leapDayRule: $EventsTable.$converterleapDayRule.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}leap_day_rule'],
        )!,
      ),
      link: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link'],
      ),
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const InstantConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const InstantConverter();
  static JsonTypeConverter2<EventCategory, String, String> $convertercategory =
      const EnumNameConverter<EventCategory>(EventCategory.values);
  static TypeConverter<LocalDate, String> $converterdate =
      const LocalDateConverter();
  static TypeConverter<LocalTime, String> $converterstartTime =
      const LocalTimeConverter();
  static TypeConverter<LocalTime?, String?> $converterstartTimen =
      NullAwareTypeConverter.wrap($converterstartTime);
  static TypeConverter<LocalTime, String> $converterendTime =
      const LocalTimeConverter();
  static TypeConverter<LocalTime?, String?> $converterendTimen =
      NullAwareTypeConverter.wrap($converterendTime);
  static JsonTypeConverter2<Recurrence, String, String> $converterrecurrence =
      const EnumNameConverter<Recurrence>(Recurrence.values);
  static TypeConverter<LocalDate, String> $converterrecurrenceUntil =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterrecurrenceUntiln =
      NullAwareTypeConverter.wrap($converterrecurrenceUntil);
  static JsonTypeConverter2<LeapDayRule, String, String> $converterleapDayRule =
      const EnumNameConverter<LeapDayRule>(LeapDayRule.values);
}

class Event extends DataClass implements Insertable<Event> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String name;
  final EventCategory category;
  final String? personOrOrganizer;
  final LocalDate date;
  final LocalTime? startTime;
  final LocalTime? endTime;
  final String? location;
  final String? description;
  final Recurrence recurrence;
  final int recurrenceInterval;
  final int recurrenceWeekdays;
  final LocalDate? recurrenceUntil;
  final LeapDayRule leapDayRule;

  /// Added in version 3.
  final String? link;
  const Event({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.category,
    this.personOrOrganizer,
    required this.date,
    this.startTime,
    this.endTime,
    this.location,
    this.description,
    required this.recurrence,
    required this.recurrenceInterval,
    required this.recurrenceWeekdays,
    this.recurrenceUntil,
    required this.leapDayRule,
    this.link,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $EventsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $EventsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['name'] = Variable<String>(name);
    {
      map['category'] = Variable<String>(
        $EventsTable.$convertercategory.toSql(category),
      );
    }
    if (!nullToAbsent || personOrOrganizer != null) {
      map['person_or_organizer'] = Variable<String>(personOrOrganizer);
    }
    {
      map['date'] = Variable<String>($EventsTable.$converterdate.toSql(date));
    }
    if (!nullToAbsent || startTime != null) {
      map['start_time'] = Variable<String>(
        $EventsTable.$converterstartTimen.toSql(startTime),
      );
    }
    if (!nullToAbsent || endTime != null) {
      map['end_time'] = Variable<String>(
        $EventsTable.$converterendTimen.toSql(endTime),
      );
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    {
      map['recurrence'] = Variable<String>(
        $EventsTable.$converterrecurrence.toSql(recurrence),
      );
    }
    map['recurrence_interval'] = Variable<int>(recurrenceInterval);
    map['recurrence_weekdays'] = Variable<int>(recurrenceWeekdays);
    if (!nullToAbsent || recurrenceUntil != null) {
      map['recurrence_until'] = Variable<String>(
        $EventsTable.$converterrecurrenceUntiln.toSql(recurrenceUntil),
      );
    }
    {
      map['leap_day_rule'] = Variable<String>(
        $EventsTable.$converterleapDayRule.toSql(leapDayRule),
      );
    }
    if (!nullToAbsent || link != null) {
      map['link'] = Variable<String>(link);
    }
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      name: Value(name),
      category: Value(category),
      personOrOrganizer: personOrOrganizer == null && nullToAbsent
          ? const Value.absent()
          : Value(personOrOrganizer),
      date: Value(date),
      startTime: startTime == null && nullToAbsent
          ? const Value.absent()
          : Value(startTime),
      endTime: endTime == null && nullToAbsent
          ? const Value.absent()
          : Value(endTime),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      recurrence: Value(recurrence),
      recurrenceInterval: Value(recurrenceInterval),
      recurrenceWeekdays: Value(recurrenceWeekdays),
      recurrenceUntil: recurrenceUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceUntil),
      leapDayRule: Value(leapDayRule),
      link: link == null && nullToAbsent ? const Value.absent() : Value(link),
    );
  }

  factory Event.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Event(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
      category: $EventsTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      personOrOrganizer: serializer.fromJson<String?>(
        json['personOrOrganizer'],
      ),
      date: serializer.fromJson<LocalDate>(json['date']),
      startTime: serializer.fromJson<LocalTime?>(json['startTime']),
      endTime: serializer.fromJson<LocalTime?>(json['endTime']),
      location: serializer.fromJson<String?>(json['location']),
      description: serializer.fromJson<String?>(json['description']),
      recurrence: $EventsTable.$converterrecurrence.fromJson(
        serializer.fromJson<String>(json['recurrence']),
      ),
      recurrenceInterval: serializer.fromJson<int>(json['recurrenceInterval']),
      recurrenceWeekdays: serializer.fromJson<int>(json['recurrenceWeekdays']),
      recurrenceUntil: serializer.fromJson<LocalDate?>(json['recurrenceUntil']),
      leapDayRule: $EventsTable.$converterleapDayRule.fromJson(
        serializer.fromJson<String>(json['leapDayRule']),
      ),
      link: serializer.fromJson<String?>(json['link']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(
        $EventsTable.$convertercategory.toJson(category),
      ),
      'personOrOrganizer': serializer.toJson<String?>(personOrOrganizer),
      'date': serializer.toJson<LocalDate>(date),
      'startTime': serializer.toJson<LocalTime?>(startTime),
      'endTime': serializer.toJson<LocalTime?>(endTime),
      'location': serializer.toJson<String?>(location),
      'description': serializer.toJson<String?>(description),
      'recurrence': serializer.toJson<String>(
        $EventsTable.$converterrecurrence.toJson(recurrence),
      ),
      'recurrenceInterval': serializer.toJson<int>(recurrenceInterval),
      'recurrenceWeekdays': serializer.toJson<int>(recurrenceWeekdays),
      'recurrenceUntil': serializer.toJson<LocalDate?>(recurrenceUntil),
      'leapDayRule': serializer.toJson<String>(
        $EventsTable.$converterleapDayRule.toJson(leapDayRule),
      ),
      'link': serializer.toJson<String?>(link),
    };
  }

  Event copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    EventCategory? category,
    Value<String?> personOrOrganizer = const Value.absent(),
    LocalDate? date,
    Value<LocalTime?> startTime = const Value.absent(),
    Value<LocalTime?> endTime = const Value.absent(),
    Value<String?> location = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Recurrence? recurrence,
    int? recurrenceInterval,
    int? recurrenceWeekdays,
    Value<LocalDate?> recurrenceUntil = const Value.absent(),
    LeapDayRule? leapDayRule,
    Value<String?> link = const Value.absent(),
  }) => Event(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    name: name ?? this.name,
    category: category ?? this.category,
    personOrOrganizer: personOrOrganizer.present
        ? personOrOrganizer.value
        : this.personOrOrganizer,
    date: date ?? this.date,
    startTime: startTime.present ? startTime.value : this.startTime,
    endTime: endTime.present ? endTime.value : this.endTime,
    location: location.present ? location.value : this.location,
    description: description.present ? description.value : this.description,
    recurrence: recurrence ?? this.recurrence,
    recurrenceInterval: recurrenceInterval ?? this.recurrenceInterval,
    recurrenceWeekdays: recurrenceWeekdays ?? this.recurrenceWeekdays,
    recurrenceUntil: recurrenceUntil.present
        ? recurrenceUntil.value
        : this.recurrenceUntil,
    leapDayRule: leapDayRule ?? this.leapDayRule,
    link: link.present ? link.value : this.link,
  );
  Event copyWithCompanion(EventsCompanion data) {
    return Event(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      personOrOrganizer: data.personOrOrganizer.present
          ? data.personOrOrganizer.value
          : this.personOrOrganizer,
      date: data.date.present ? data.date.value : this.date,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      location: data.location.present ? data.location.value : this.location,
      description: data.description.present
          ? data.description.value
          : this.description,
      recurrence: data.recurrence.present
          ? data.recurrence.value
          : this.recurrence,
      recurrenceInterval: data.recurrenceInterval.present
          ? data.recurrenceInterval.value
          : this.recurrenceInterval,
      recurrenceWeekdays: data.recurrenceWeekdays.present
          ? data.recurrenceWeekdays.value
          : this.recurrenceWeekdays,
      recurrenceUntil: data.recurrenceUntil.present
          ? data.recurrenceUntil.value
          : this.recurrenceUntil,
      leapDayRule: data.leapDayRule.present
          ? data.leapDayRule.value
          : this.leapDayRule,
      link: data.link.present ? data.link.value : this.link,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Event(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('personOrOrganizer: $personOrOrganizer, ')
          ..write('date: $date, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('location: $location, ')
          ..write('description: $description, ')
          ..write('recurrence: $recurrence, ')
          ..write('recurrenceInterval: $recurrenceInterval, ')
          ..write('recurrenceWeekdays: $recurrenceWeekdays, ')
          ..write('recurrenceUntil: $recurrenceUntil, ')
          ..write('leapDayRule: $leapDayRule, ')
          ..write('link: $link')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    name,
    category,
    personOrOrganizer,
    date,
    startTime,
    endTime,
    location,
    description,
    recurrence,
    recurrenceInterval,
    recurrenceWeekdays,
    recurrenceUntil,
    leapDayRule,
    link,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Event &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name &&
          other.category == this.category &&
          other.personOrOrganizer == this.personOrOrganizer &&
          other.date == this.date &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.location == this.location &&
          other.description == this.description &&
          other.recurrence == this.recurrence &&
          other.recurrenceInterval == this.recurrenceInterval &&
          other.recurrenceWeekdays == this.recurrenceWeekdays &&
          other.recurrenceUntil == this.recurrenceUntil &&
          other.leapDayRule == this.leapDayRule &&
          other.link == this.link);
}

class EventsCompanion extends UpdateCompanion<Event> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> name;
  final Value<EventCategory> category;
  final Value<String?> personOrOrganizer;
  final Value<LocalDate> date;
  final Value<LocalTime?> startTime;
  final Value<LocalTime?> endTime;
  final Value<String?> location;
  final Value<String?> description;
  final Value<Recurrence> recurrence;
  final Value<int> recurrenceInterval;
  final Value<int> recurrenceWeekdays;
  final Value<LocalDate?> recurrenceUntil;
  final Value<LeapDayRule> leapDayRule;
  final Value<String?> link;
  final Value<int> rowid;
  const EventsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.personOrOrganizer = const Value.absent(),
    this.date = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.location = const Value.absent(),
    this.description = const Value.absent(),
    this.recurrence = const Value.absent(),
    this.recurrenceInterval = const Value.absent(),
    this.recurrenceWeekdays = const Value.absent(),
    this.recurrenceUntil = const Value.absent(),
    this.leapDayRule = const Value.absent(),
    this.link = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String name,
    required EventCategory category,
    this.personOrOrganizer = const Value.absent(),
    required LocalDate date,
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.location = const Value.absent(),
    this.description = const Value.absent(),
    required Recurrence recurrence,
    required int recurrenceInterval,
    required int recurrenceWeekdays,
    this.recurrenceUntil = const Value.absent(),
    required LeapDayRule leapDayRule,
    this.link = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       name = Value(name),
       category = Value(category),
       date = Value(date),
       recurrence = Value(recurrence),
       recurrenceInterval = Value(recurrenceInterval),
       recurrenceWeekdays = Value(recurrenceWeekdays),
       leapDayRule = Value(leapDayRule);
  static Insertable<Event> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? personOrOrganizer,
    Expression<String>? date,
    Expression<String>? startTime,
    Expression<String>? endTime,
    Expression<String>? location,
    Expression<String>? description,
    Expression<String>? recurrence,
    Expression<int>? recurrenceInterval,
    Expression<int>? recurrenceWeekdays,
    Expression<String>? recurrenceUntil,
    Expression<String>? leapDayRule,
    Expression<String>? link,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (personOrOrganizer != null) 'person_or_organizer': personOrOrganizer,
      if (date != null) 'date': date,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (location != null) 'location': location,
      if (description != null) 'description': description,
      if (recurrence != null) 'recurrence': recurrence,
      if (recurrenceInterval != null) 'recurrence_interval': recurrenceInterval,
      if (recurrenceWeekdays != null) 'recurrence_weekdays': recurrenceWeekdays,
      if (recurrenceUntil != null) 'recurrence_until': recurrenceUntil,
      if (leapDayRule != null) 'leap_day_rule': leapDayRule,
      if (link != null) 'link': link,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? name,
    Value<EventCategory>? category,
    Value<String?>? personOrOrganizer,
    Value<LocalDate>? date,
    Value<LocalTime?>? startTime,
    Value<LocalTime?>? endTime,
    Value<String?>? location,
    Value<String?>? description,
    Value<Recurrence>? recurrence,
    Value<int>? recurrenceInterval,
    Value<int>? recurrenceWeekdays,
    Value<LocalDate?>? recurrenceUntil,
    Value<LeapDayRule>? leapDayRule,
    Value<String?>? link,
    Value<int>? rowid,
  }) {
    return EventsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      category: category ?? this.category,
      personOrOrganizer: personOrOrganizer ?? this.personOrOrganizer,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      location: location ?? this.location,
      description: description ?? this.description,
      recurrence: recurrence ?? this.recurrence,
      recurrenceInterval: recurrenceInterval ?? this.recurrenceInterval,
      recurrenceWeekdays: recurrenceWeekdays ?? this.recurrenceWeekdays,
      recurrenceUntil: recurrenceUntil ?? this.recurrenceUntil,
      leapDayRule: leapDayRule ?? this.leapDayRule,
      link: link ?? this.link,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $EventsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $EventsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $EventsTable.$convertercategory.toSql(category.value),
      );
    }
    if (personOrOrganizer.present) {
      map['person_or_organizer'] = Variable<String>(personOrOrganizer.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $EventsTable.$converterdate.toSql(date.value),
      );
    }
    if (startTime.present) {
      map['start_time'] = Variable<String>(
        $EventsTable.$converterstartTimen.toSql(startTime.value),
      );
    }
    if (endTime.present) {
      map['end_time'] = Variable<String>(
        $EventsTable.$converterendTimen.toSql(endTime.value),
      );
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (recurrence.present) {
      map['recurrence'] = Variable<String>(
        $EventsTable.$converterrecurrence.toSql(recurrence.value),
      );
    }
    if (recurrenceInterval.present) {
      map['recurrence_interval'] = Variable<int>(recurrenceInterval.value);
    }
    if (recurrenceWeekdays.present) {
      map['recurrence_weekdays'] = Variable<int>(recurrenceWeekdays.value);
    }
    if (recurrenceUntil.present) {
      map['recurrence_until'] = Variable<String>(
        $EventsTable.$converterrecurrenceUntiln.toSql(recurrenceUntil.value),
      );
    }
    if (leapDayRule.present) {
      map['leap_day_rule'] = Variable<String>(
        $EventsTable.$converterleapDayRule.toSql(leapDayRule.value),
      );
    }
    if (link.present) {
      map['link'] = Variable<String>(link.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('personOrOrganizer: $personOrOrganizer, ')
          ..write('date: $date, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('location: $location, ')
          ..write('description: $description, ')
          ..write('recurrence: $recurrence, ')
          ..write('recurrenceInterval: $recurrenceInterval, ')
          ..write('recurrenceWeekdays: $recurrenceWeekdays, ')
          ..write('recurrenceUntil: $recurrenceUntil, ')
          ..write('leapDayRule: $leapDayRule, ')
          ..write('link: $link, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeadlinesTable extends Deadlines
    with TableInfo<$DeadlinesTable, Deadline> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeadlinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DeadlinesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DeadlinesTable.$converterupdatedAt);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DeadlineCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<DeadlineCategory>($DeadlinesTable.$convertercategory);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($DeadlinesTable.$converterdate);
  @override
  late final GeneratedColumnWithTypeConverter<LocalTime?, String> time =
      GeneratedColumn<String>(
        'time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalTime?>($DeadlinesTable.$convertertimen);
  @override
  late final GeneratedColumnWithTypeConverter<Priority, String> priority =
      GeneratedColumn<String>(
        'priority',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Priority>($DeadlinesTable.$converterpriority);
  @override
  late final GeneratedColumnWithTypeConverter<DeadlineStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DeadlineStatus>($DeadlinesTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> completedAt =
      GeneratedColumn<int>(
        'completed_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($DeadlinesTable.$convertercompletedAtn);
  static const VerificationMeta _linkMeta = const VerificationMeta('link');
  @override
  late final GeneratedColumn<String> link = GeneratedColumn<String>(
    'link',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    title,
    description,
    category,
    date,
    time,
    priority,
    status,
    completedAt,
    link,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deadlines';
  @override
  VerificationContext validateIntegrity(
    Insertable<Deadline> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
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
    if (data.containsKey('link')) {
      context.handle(
        _linkMeta,
        link.isAcceptableOrUnknown(data['link']!, _linkMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Deadline map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Deadline(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $DeadlinesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $DeadlinesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      category: $DeadlinesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      date: $DeadlinesTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      time: $DeadlinesTable.$convertertimen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}time'],
        ),
      ),
      priority: $DeadlinesTable.$converterpriority.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}priority'],
        )!,
      ),
      status: $DeadlinesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      completedAt: $DeadlinesTable.$convertercompletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}completed_at'],
        ),
      ),
      link: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link'],
      ),
    );
  }

  @override
  $DeadlinesTable createAlias(String alias) {
    return $DeadlinesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const InstantConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const InstantConverter();
  static JsonTypeConverter2<DeadlineCategory, String, String>
  $convertercategory = const EnumNameConverter<DeadlineCategory>(
    DeadlineCategory.values,
  );
  static TypeConverter<LocalDate, String> $converterdate =
      const LocalDateConverter();
  static TypeConverter<LocalTime, String> $convertertime =
      const LocalTimeConverter();
  static TypeConverter<LocalTime?, String?> $convertertimen =
      NullAwareTypeConverter.wrap($convertertime);
  static JsonTypeConverter2<Priority, String, String> $converterpriority =
      const EnumNameConverter<Priority>(Priority.values);
  static JsonTypeConverter2<DeadlineStatus, String, String> $converterstatus =
      const EnumNameConverter<DeadlineStatus>(DeadlineStatus.values);
  static TypeConverter<DateTime, int> $convertercompletedAt =
      const InstantConverter();
  static TypeConverter<DateTime?, int?> $convertercompletedAtn =
      NullAwareTypeConverter.wrap($convertercompletedAt);
}

class Deadline extends DataClass implements Insertable<Deadline> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String title;
  final String? description;
  final DeadlineCategory category;
  final LocalDate date;
  final LocalTime? time;
  final Priority priority;
  final DeadlineStatus status;
  final DateTime? completedAt;

  /// Added in version 3.
  final String? link;
  const Deadline({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.title,
    this.description,
    required this.category,
    required this.date,
    this.time,
    required this.priority,
    required this.status,
    this.completedAt,
    this.link,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $DeadlinesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $DeadlinesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    {
      map['category'] = Variable<String>(
        $DeadlinesTable.$convertercategory.toSql(category),
      );
    }
    {
      map['date'] = Variable<String>(
        $DeadlinesTable.$converterdate.toSql(date),
      );
    }
    if (!nullToAbsent || time != null) {
      map['time'] = Variable<String>(
        $DeadlinesTable.$convertertimen.toSql(time),
      );
    }
    {
      map['priority'] = Variable<String>(
        $DeadlinesTable.$converterpriority.toSql(priority),
      );
    }
    {
      map['status'] = Variable<String>(
        $DeadlinesTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(
        $DeadlinesTable.$convertercompletedAtn.toSql(completedAt),
      );
    }
    if (!nullToAbsent || link != null) {
      map['link'] = Variable<String>(link);
    }
    return map;
  }

  DeadlinesCompanion toCompanion(bool nullToAbsent) {
    return DeadlinesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      category: Value(category),
      date: Value(date),
      time: time == null && nullToAbsent ? const Value.absent() : Value(time),
      priority: Value(priority),
      status: Value(status),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      link: link == null && nullToAbsent ? const Value.absent() : Value(link),
    );
  }

  factory Deadline.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Deadline(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      category: $DeadlinesTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      date: serializer.fromJson<LocalDate>(json['date']),
      time: serializer.fromJson<LocalTime?>(json['time']),
      priority: $DeadlinesTable.$converterpriority.fromJson(
        serializer.fromJson<String>(json['priority']),
      ),
      status: $DeadlinesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      link: serializer.fromJson<String?>(json['link']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'category': serializer.toJson<String>(
        $DeadlinesTable.$convertercategory.toJson(category),
      ),
      'date': serializer.toJson<LocalDate>(date),
      'time': serializer.toJson<LocalTime?>(time),
      'priority': serializer.toJson<String>(
        $DeadlinesTable.$converterpriority.toJson(priority),
      ),
      'status': serializer.toJson<String>(
        $DeadlinesTable.$converterstatus.toJson(status),
      ),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'link': serializer.toJson<String?>(link),
    };
  }

  Deadline copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? title,
    Value<String?> description = const Value.absent(),
    DeadlineCategory? category,
    LocalDate? date,
    Value<LocalTime?> time = const Value.absent(),
    Priority? priority,
    DeadlineStatus? status,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<String?> link = const Value.absent(),
  }) => Deadline(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    category: category ?? this.category,
    date: date ?? this.date,
    time: time.present ? time.value : this.time,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    link: link.present ? link.value : this.link,
  );
  Deadline copyWithCompanion(DeadlinesCompanion data) {
    return Deadline(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      date: data.date.present ? data.date.value : this.date,
      time: data.time.present ? data.time.value : this.time,
      priority: data.priority.present ? data.priority.value : this.priority,
      status: data.status.present ? data.status.value : this.status,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      link: data.link.present ? data.link.value : this.link,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Deadline(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('time: $time, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('link: $link')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    title,
    description,
    category,
    date,
    time,
    priority,
    status,
    completedAt,
    link,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Deadline &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.title == this.title &&
          other.description == this.description &&
          other.category == this.category &&
          other.date == this.date &&
          other.time == this.time &&
          other.priority == this.priority &&
          other.status == this.status &&
          other.completedAt == this.completedAt &&
          other.link == this.link);
}

class DeadlinesCompanion extends UpdateCompanion<Deadline> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> title;
  final Value<String?> description;
  final Value<DeadlineCategory> category;
  final Value<LocalDate> date;
  final Value<LocalTime?> time;
  final Value<Priority> priority;
  final Value<DeadlineStatus> status;
  final Value<DateTime?> completedAt;
  final Value<String?> link;
  final Value<int> rowid;
  const DeadlinesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.date = const Value.absent(),
    this.time = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.link = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeadlinesCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String title,
    this.description = const Value.absent(),
    required DeadlineCategory category,
    required LocalDate date,
    this.time = const Value.absent(),
    required Priority priority,
    required DeadlineStatus status,
    this.completedAt = const Value.absent(),
    this.link = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       title = Value(title),
       category = Value(category),
       date = Value(date),
       priority = Value(priority),
       status = Value(status);
  static Insertable<Deadline> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? date,
    Expression<String>? time,
    Expression<String>? priority,
    Expression<String>? status,
    Expression<int>? completedAt,
    Expression<String>? link,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (date != null) 'date': date,
      if (time != null) 'time': time,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (completedAt != null) 'completed_at': completedAt,
      if (link != null) 'link': link,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeadlinesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? title,
    Value<String?>? description,
    Value<DeadlineCategory>? category,
    Value<LocalDate>? date,
    Value<LocalTime?>? time,
    Value<Priority>? priority,
    Value<DeadlineStatus>? status,
    Value<DateTime?>? completedAt,
    Value<String?>? link,
    Value<int>? rowid,
  }) {
    return DeadlinesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      date: date ?? this.date,
      time: time ?? this.time,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      link: link ?? this.link,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $DeadlinesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $DeadlinesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $DeadlinesTable.$convertercategory.toSql(category.value),
      );
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $DeadlinesTable.$converterdate.toSql(date.value),
      );
    }
    if (time.present) {
      map['time'] = Variable<String>(
        $DeadlinesTable.$convertertimen.toSql(time.value),
      );
    }
    if (priority.present) {
      map['priority'] = Variable<String>(
        $DeadlinesTable.$converterpriority.toSql(priority.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $DeadlinesTable.$converterstatus.toSql(status.value),
      );
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(
        $DeadlinesTable.$convertercompletedAtn.toSql(completedAt.value),
      );
    }
    if (link.present) {
      map['link'] = Variable<String>(link.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeadlinesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('time: $time, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('link: $link, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotesTable extends Notes with TableInfo<$NotesTable, Note> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($NotesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($NotesTable.$converterupdatedAt);
  static const VerificationMeta _opportunityIdMeta = const VerificationMeta(
    'opportunityId',
  );
  @override
  late final GeneratedColumn<String> opportunityId = GeneratedColumn<String>(
    'opportunity_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES opportunities (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _milestoneIdMeta = const VerificationMeta(
    'milestoneId',
  );
  @override
  late final GeneratedColumn<String> milestoneId = GeneratedColumn<String>(
    'milestone_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES milestones (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _interviewIdMeta = const VerificationMeta(
    'interviewId',
  );
  @override
  late final GeneratedColumn<String> interviewId = GeneratedColumn<String>(
    'interview_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES interviews (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _roundIdMeta = const VerificationMeta(
    'roundId',
  );
  @override
  late final GeneratedColumn<String> roundId = GeneratedColumn<String>(
    'round_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES interview_rounds (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES events (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _deadlineIdMeta = const VerificationMeta(
    'deadlineId',
  );
  @override
  late final GeneratedColumn<String> deadlineId = GeneratedColumn<String>(
    'deadline_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES deadlines (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    opportunityId,
    milestoneId,
    interviewId,
    roundId,
    eventId,
    deadlineId,
    body,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Note> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('opportunity_id')) {
      context.handle(
        _opportunityIdMeta,
        opportunityId.isAcceptableOrUnknown(
          data['opportunity_id']!,
          _opportunityIdMeta,
        ),
      );
    }
    if (data.containsKey('milestone_id')) {
      context.handle(
        _milestoneIdMeta,
        milestoneId.isAcceptableOrUnknown(
          data['milestone_id']!,
          _milestoneIdMeta,
        ),
      );
    }
    if (data.containsKey('interview_id')) {
      context.handle(
        _interviewIdMeta,
        interviewId.isAcceptableOrUnknown(
          data['interview_id']!,
          _interviewIdMeta,
        ),
      );
    }
    if (data.containsKey('round_id')) {
      context.handle(
        _roundIdMeta,
        roundId.isAcceptableOrUnknown(data['round_id']!, _roundIdMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    if (data.containsKey('deadline_id')) {
      context.handle(
        _deadlineIdMeta,
        deadlineId.isAcceptableOrUnknown(data['deadline_id']!, _deadlineIdMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Note map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Note(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $NotesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $NotesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      opportunityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opportunity_id'],
      ),
      milestoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}milestone_id'],
      ),
      interviewId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interview_id'],
      ),
      roundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}round_id'],
      ),
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
      deadlineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deadline_id'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const InstantConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const InstantConverter();
}

class Note extends DataClass implements Insertable<Note> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? opportunityId;
  final String? milestoneId;
  final String? interviewId;
  final String? roundId;
  final String? eventId;
  final String? deadlineId;
  final String body;
  const Note({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.opportunityId,
    this.milestoneId,
    this.interviewId,
    this.roundId,
    this.eventId,
    this.deadlineId,
    required this.body,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $NotesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $NotesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || opportunityId != null) {
      map['opportunity_id'] = Variable<String>(opportunityId);
    }
    if (!nullToAbsent || milestoneId != null) {
      map['milestone_id'] = Variable<String>(milestoneId);
    }
    if (!nullToAbsent || interviewId != null) {
      map['interview_id'] = Variable<String>(interviewId);
    }
    if (!nullToAbsent || roundId != null) {
      map['round_id'] = Variable<String>(roundId);
    }
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    if (!nullToAbsent || deadlineId != null) {
      map['deadline_id'] = Variable<String>(deadlineId);
    }
    map['body'] = Variable<String>(body);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      opportunityId: opportunityId == null && nullToAbsent
          ? const Value.absent()
          : Value(opportunityId),
      milestoneId: milestoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(milestoneId),
      interviewId: interviewId == null && nullToAbsent
          ? const Value.absent()
          : Value(interviewId),
      roundId: roundId == null && nullToAbsent
          ? const Value.absent()
          : Value(roundId),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
      deadlineId: deadlineId == null && nullToAbsent
          ? const Value.absent()
          : Value(deadlineId),
      body: Value(body),
    );
  }

  factory Note.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Note(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      opportunityId: serializer.fromJson<String?>(json['opportunityId']),
      milestoneId: serializer.fromJson<String?>(json['milestoneId']),
      interviewId: serializer.fromJson<String?>(json['interviewId']),
      roundId: serializer.fromJson<String?>(json['roundId']),
      eventId: serializer.fromJson<String?>(json['eventId']),
      deadlineId: serializer.fromJson<String?>(json['deadlineId']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'opportunityId': serializer.toJson<String?>(opportunityId),
      'milestoneId': serializer.toJson<String?>(milestoneId),
      'interviewId': serializer.toJson<String?>(interviewId),
      'roundId': serializer.toJson<String?>(roundId),
      'eventId': serializer.toJson<String?>(eventId),
      'deadlineId': serializer.toJson<String?>(deadlineId),
      'body': serializer.toJson<String>(body),
    };
  }

  Note copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<String?> opportunityId = const Value.absent(),
    Value<String?> milestoneId = const Value.absent(),
    Value<String?> interviewId = const Value.absent(),
    Value<String?> roundId = const Value.absent(),
    Value<String?> eventId = const Value.absent(),
    Value<String?> deadlineId = const Value.absent(),
    String? body,
  }) => Note(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    opportunityId: opportunityId.present
        ? opportunityId.value
        : this.opportunityId,
    milestoneId: milestoneId.present ? milestoneId.value : this.milestoneId,
    interviewId: interviewId.present ? interviewId.value : this.interviewId,
    roundId: roundId.present ? roundId.value : this.roundId,
    eventId: eventId.present ? eventId.value : this.eventId,
    deadlineId: deadlineId.present ? deadlineId.value : this.deadlineId,
    body: body ?? this.body,
  );
  Note copyWithCompanion(NotesCompanion data) {
    return Note(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      opportunityId: data.opportunityId.present
          ? data.opportunityId.value
          : this.opportunityId,
      milestoneId: data.milestoneId.present
          ? data.milestoneId.value
          : this.milestoneId,
      interviewId: data.interviewId.present
          ? data.interviewId.value
          : this.interviewId,
      roundId: data.roundId.present ? data.roundId.value : this.roundId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      deadlineId: data.deadlineId.present
          ? data.deadlineId.value
          : this.deadlineId,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Note(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('opportunityId: $opportunityId, ')
          ..write('milestoneId: $milestoneId, ')
          ..write('interviewId: $interviewId, ')
          ..write('roundId: $roundId, ')
          ..write('eventId: $eventId, ')
          ..write('deadlineId: $deadlineId, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    opportunityId,
    milestoneId,
    interviewId,
    roundId,
    eventId,
    deadlineId,
    body,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Note &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.opportunityId == this.opportunityId &&
          other.milestoneId == this.milestoneId &&
          other.interviewId == this.interviewId &&
          other.roundId == this.roundId &&
          other.eventId == this.eventId &&
          other.deadlineId == this.deadlineId &&
          other.body == this.body);
}

class NotesCompanion extends UpdateCompanion<Note> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> opportunityId;
  final Value<String?> milestoneId;
  final Value<String?> interviewId;
  final Value<String?> roundId;
  final Value<String?> eventId;
  final Value<String?> deadlineId;
  final Value<String> body;
  final Value<int> rowid;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.opportunityId = const Value.absent(),
    this.milestoneId = const Value.absent(),
    this.interviewId = const Value.absent(),
    this.roundId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.deadlineId = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotesCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.opportunityId = const Value.absent(),
    this.milestoneId = const Value.absent(),
    this.interviewId = const Value.absent(),
    this.roundId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.deadlineId = const Value.absent(),
    required String body,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       body = Value(body);
  static Insertable<Note> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? opportunityId,
    Expression<String>? milestoneId,
    Expression<String>? interviewId,
    Expression<String>? roundId,
    Expression<String>? eventId,
    Expression<String>? deadlineId,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (opportunityId != null) 'opportunity_id': opportunityId,
      if (milestoneId != null) 'milestone_id': milestoneId,
      if (interviewId != null) 'interview_id': interviewId,
      if (roundId != null) 'round_id': roundId,
      if (eventId != null) 'event_id': eventId,
      if (deadlineId != null) 'deadline_id': deadlineId,
      if (body != null) 'body': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String?>? opportunityId,
    Value<String?>? milestoneId,
    Value<String?>? interviewId,
    Value<String?>? roundId,
    Value<String?>? eventId,
    Value<String?>? deadlineId,
    Value<String>? body,
    Value<int>? rowid,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      opportunityId: opportunityId ?? this.opportunityId,
      milestoneId: milestoneId ?? this.milestoneId,
      interviewId: interviewId ?? this.interviewId,
      roundId: roundId ?? this.roundId,
      eventId: eventId ?? this.eventId,
      deadlineId: deadlineId ?? this.deadlineId,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $NotesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $NotesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (opportunityId.present) {
      map['opportunity_id'] = Variable<String>(opportunityId.value);
    }
    if (milestoneId.present) {
      map['milestone_id'] = Variable<String>(milestoneId.value);
    }
    if (interviewId.present) {
      map['interview_id'] = Variable<String>(interviewId.value);
    }
    if (roundId.present) {
      map['round_id'] = Variable<String>(roundId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (deadlineId.present) {
      map['deadline_id'] = Variable<String>(deadlineId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('opportunityId: $opportunityId, ')
          ..write('milestoneId: $milestoneId, ')
          ..write('interviewId: $interviewId, ')
          ..write('roundId: $roundId, ')
          ..write('eventId: $eventId, ')
          ..write('deadlineId: $deadlineId, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, Attachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opportunityIdMeta = const VerificationMeta(
    'opportunityId',
  );
  @override
  late final GeneratedColumn<String> opportunityId = GeneratedColumn<String>(
    'opportunity_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES opportunities (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _interviewIdMeta = const VerificationMeta(
    'interviewId',
  );
  @override
  late final GeneratedColumn<String> interviewId = GeneratedColumn<String>(
    'interview_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES interviews (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES events (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _deadlineIdMeta = const VerificationMeta(
    'deadlineId',
  );
  @override
  late final GeneratedColumn<String> deadlineId = GeneratedColumn<String>(
    'deadline_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES deadlines (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storedNameMeta = const VerificationMeta(
    'storedName',
  );
  @override
  late final GeneratedColumn<String> storedName = GeneratedColumn<String>(
    'stored_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AttachmentsTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    opportunityId,
    interviewId,
    eventId,
    deadlineId,
    fileName,
    storedName,
    sizeBytes,
    sha256,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('opportunity_id')) {
      context.handle(
        _opportunityIdMeta,
        opportunityId.isAcceptableOrUnknown(
          data['opportunity_id']!,
          _opportunityIdMeta,
        ),
      );
    }
    if (data.containsKey('interview_id')) {
      context.handle(
        _interviewIdMeta,
        interviewId.isAcceptableOrUnknown(
          data['interview_id']!,
          _interviewIdMeta,
        ),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    if (data.containsKey('deadline_id')) {
      context.handle(
        _deadlineIdMeta,
        deadlineId.isAcceptableOrUnknown(data['deadline_id']!, _deadlineIdMeta),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('stored_name')) {
      context.handle(
        _storedNameMeta,
        storedName.isAcceptableOrUnknown(data['stored_name']!, _storedNameMeta),
      );
    } else if (isInserting) {
      context.missing(_storedNameMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      opportunityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opportunity_id'],
      ),
      interviewId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interview_id'],
      ),
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
      deadlineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deadline_id'],
      ),
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      storedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stored_name'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      createdAt: $AttachmentsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const InstantConverter();
}

class Attachment extends DataClass implements Insertable<Attachment> {
  final String id;
  final String? opportunityId;
  final String? interviewId;
  final String? eventId;
  final String? deadlineId;

  /// The name the user knows the file by.
  final String fileName;

  /// File name inside the attachments folder, unrelated to [fileName].
  final String storedName;
  final int sizeBytes;
  final String sha256;
  final DateTime createdAt;
  const Attachment({
    required this.id,
    this.opportunityId,
    this.interviewId,
    this.eventId,
    this.deadlineId,
    required this.fileName,
    required this.storedName,
    required this.sizeBytes,
    required this.sha256,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || opportunityId != null) {
      map['opportunity_id'] = Variable<String>(opportunityId);
    }
    if (!nullToAbsent || interviewId != null) {
      map['interview_id'] = Variable<String>(interviewId);
    }
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    if (!nullToAbsent || deadlineId != null) {
      map['deadline_id'] = Variable<String>(deadlineId);
    }
    map['file_name'] = Variable<String>(fileName);
    map['stored_name'] = Variable<String>(storedName);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['sha256'] = Variable<String>(sha256);
    {
      map['created_at'] = Variable<int>(
        $AttachmentsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      opportunityId: opportunityId == null && nullToAbsent
          ? const Value.absent()
          : Value(opportunityId),
      interviewId: interviewId == null && nullToAbsent
          ? const Value.absent()
          : Value(interviewId),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
      deadlineId: deadlineId == null && nullToAbsent
          ? const Value.absent()
          : Value(deadlineId),
      fileName: Value(fileName),
      storedName: Value(storedName),
      sizeBytes: Value(sizeBytes),
      sha256: Value(sha256),
      createdAt: Value(createdAt),
    );
  }

  factory Attachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attachment(
      id: serializer.fromJson<String>(json['id']),
      opportunityId: serializer.fromJson<String?>(json['opportunityId']),
      interviewId: serializer.fromJson<String?>(json['interviewId']),
      eventId: serializer.fromJson<String?>(json['eventId']),
      deadlineId: serializer.fromJson<String?>(json['deadlineId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      storedName: serializer.fromJson<String>(json['storedName']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      sha256: serializer.fromJson<String>(json['sha256']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'opportunityId': serializer.toJson<String?>(opportunityId),
      'interviewId': serializer.toJson<String?>(interviewId),
      'eventId': serializer.toJson<String?>(eventId),
      'deadlineId': serializer.toJson<String?>(deadlineId),
      'fileName': serializer.toJson<String>(fileName),
      'storedName': serializer.toJson<String>(storedName),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'sha256': serializer.toJson<String>(sha256),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Attachment copyWith({
    String? id,
    Value<String?> opportunityId = const Value.absent(),
    Value<String?> interviewId = const Value.absent(),
    Value<String?> eventId = const Value.absent(),
    Value<String?> deadlineId = const Value.absent(),
    String? fileName,
    String? storedName,
    int? sizeBytes,
    String? sha256,
    DateTime? createdAt,
  }) => Attachment(
    id: id ?? this.id,
    opportunityId: opportunityId.present
        ? opportunityId.value
        : this.opportunityId,
    interviewId: interviewId.present ? interviewId.value : this.interviewId,
    eventId: eventId.present ? eventId.value : this.eventId,
    deadlineId: deadlineId.present ? deadlineId.value : this.deadlineId,
    fileName: fileName ?? this.fileName,
    storedName: storedName ?? this.storedName,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    sha256: sha256 ?? this.sha256,
    createdAt: createdAt ?? this.createdAt,
  );
  Attachment copyWithCompanion(AttachmentsCompanion data) {
    return Attachment(
      id: data.id.present ? data.id.value : this.id,
      opportunityId: data.opportunityId.present
          ? data.opportunityId.value
          : this.opportunityId,
      interviewId: data.interviewId.present
          ? data.interviewId.value
          : this.interviewId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      deadlineId: data.deadlineId.present
          ? data.deadlineId.value
          : this.deadlineId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      storedName: data.storedName.present
          ? data.storedName.value
          : this.storedName,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attachment(')
          ..write('id: $id, ')
          ..write('opportunityId: $opportunityId, ')
          ..write('interviewId: $interviewId, ')
          ..write('eventId: $eventId, ')
          ..write('deadlineId: $deadlineId, ')
          ..write('fileName: $fileName, ')
          ..write('storedName: $storedName, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    opportunityId,
    interviewId,
    eventId,
    deadlineId,
    fileName,
    storedName,
    sizeBytes,
    sha256,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attachment &&
          other.id == this.id &&
          other.opportunityId == this.opportunityId &&
          other.interviewId == this.interviewId &&
          other.eventId == this.eventId &&
          other.deadlineId == this.deadlineId &&
          other.fileName == this.fileName &&
          other.storedName == this.storedName &&
          other.sizeBytes == this.sizeBytes &&
          other.sha256 == this.sha256 &&
          other.createdAt == this.createdAt);
}

class AttachmentsCompanion extends UpdateCompanion<Attachment> {
  final Value<String> id;
  final Value<String?> opportunityId;
  final Value<String?> interviewId;
  final Value<String?> eventId;
  final Value<String?> deadlineId;
  final Value<String> fileName;
  final Value<String> storedName;
  final Value<int> sizeBytes;
  final Value<String> sha256;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.opportunityId = const Value.absent(),
    this.interviewId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.deadlineId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.storedName = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    required String id,
    this.opportunityId = const Value.absent(),
    this.interviewId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.deadlineId = const Value.absent(),
    required String fileName,
    required String storedName,
    required int sizeBytes,
    required String sha256,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fileName = Value(fileName),
       storedName = Value(storedName),
       sizeBytes = Value(sizeBytes),
       sha256 = Value(sha256),
       createdAt = Value(createdAt);
  static Insertable<Attachment> custom({
    Expression<String>? id,
    Expression<String>? opportunityId,
    Expression<String>? interviewId,
    Expression<String>? eventId,
    Expression<String>? deadlineId,
    Expression<String>? fileName,
    Expression<String>? storedName,
    Expression<int>? sizeBytes,
    Expression<String>? sha256,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (opportunityId != null) 'opportunity_id': opportunityId,
      if (interviewId != null) 'interview_id': interviewId,
      if (eventId != null) 'event_id': eventId,
      if (deadlineId != null) 'deadline_id': deadlineId,
      if (fileName != null) 'file_name': fileName,
      if (storedName != null) 'stored_name': storedName,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (sha256 != null) 'sha256': sha256,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? id,
    Value<String?>? opportunityId,
    Value<String?>? interviewId,
    Value<String?>? eventId,
    Value<String?>? deadlineId,
    Value<String>? fileName,
    Value<String>? storedName,
    Value<int>? sizeBytes,
    Value<String>? sha256,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      opportunityId: opportunityId ?? this.opportunityId,
      interviewId: interviewId ?? this.interviewId,
      eventId: eventId ?? this.eventId,
      deadlineId: deadlineId ?? this.deadlineId,
      fileName: fileName ?? this.fileName,
      storedName: storedName ?? this.storedName,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      sha256: sha256 ?? this.sha256,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (opportunityId.present) {
      map['opportunity_id'] = Variable<String>(opportunityId.value);
    }
    if (interviewId.present) {
      map['interview_id'] = Variable<String>(interviewId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (deadlineId.present) {
      map['deadline_id'] = Variable<String>(deadlineId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (storedName.present) {
      map['stored_name'] = Variable<String>(storedName.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $AttachmentsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('opportunityId: $opportunityId, ')
          ..write('interviewId: $interviewId, ')
          ..write('eventId: $eventId, ')
          ..write('deadlineId: $deadlineId, ')
          ..write('fileName: $fileName, ')
          ..write('storedName: $storedName, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, Reminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opportunityIdMeta = const VerificationMeta(
    'opportunityId',
  );
  @override
  late final GeneratedColumn<String> opportunityId = GeneratedColumn<String>(
    'opportunity_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES opportunities (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _milestoneIdMeta = const VerificationMeta(
    'milestoneId',
  );
  @override
  late final GeneratedColumn<String> milestoneId = GeneratedColumn<String>(
    'milestone_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES milestones (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _interviewIdMeta = const VerificationMeta(
    'interviewId',
  );
  @override
  late final GeneratedColumn<String> interviewId = GeneratedColumn<String>(
    'interview_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES interviews (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _roundIdMeta = const VerificationMeta(
    'roundId',
  );
  @override
  late final GeneratedColumn<String> roundId = GeneratedColumn<String>(
    'round_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES interview_rounds (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES events (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _deadlineIdMeta = const VerificationMeta(
    'deadlineId',
  );
  @override
  late final GeneratedColumn<String> deadlineId = GeneratedColumn<String>(
    'deadline_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES deadlines (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReminderKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ReminderKind>($RemindersTable.$converterkind);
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($RemindersTable.$converterdaten);
  @override
  late final GeneratedColumnWithTypeConverter<LocalTime?, String> time =
      GeneratedColumn<String>(
        'time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalTime?>($RemindersTable.$convertertimen);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    opportunityId,
    milestoneId,
    interviewId,
    roundId,
    eventId,
    deadlineId,
    kind,
    message,
    amount,
    date,
    time,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('opportunity_id')) {
      context.handle(
        _opportunityIdMeta,
        opportunityId.isAcceptableOrUnknown(
          data['opportunity_id']!,
          _opportunityIdMeta,
        ),
      );
    }
    if (data.containsKey('milestone_id')) {
      context.handle(
        _milestoneIdMeta,
        milestoneId.isAcceptableOrUnknown(
          data['milestone_id']!,
          _milestoneIdMeta,
        ),
      );
    }
    if (data.containsKey('interview_id')) {
      context.handle(
        _interviewIdMeta,
        interviewId.isAcceptableOrUnknown(
          data['interview_id']!,
          _interviewIdMeta,
        ),
      );
    }
    if (data.containsKey('round_id')) {
      context.handle(
        _roundIdMeta,
        roundId.isAcceptableOrUnknown(data['round_id']!, _roundIdMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    if (data.containsKey('deadline_id')) {
      context.handle(
        _deadlineIdMeta,
        deadlineId.isAcceptableOrUnknown(data['deadline_id']!, _deadlineIdMeta),
      );
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reminder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      opportunityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opportunity_id'],
      ),
      milestoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}milestone_id'],
      ),
      interviewId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interview_id'],
      ),
      roundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}round_id'],
      ),
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
      deadlineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deadline_id'],
      ),
      kind: $RemindersTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      date: $RemindersTable.$converterdaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        ),
      ),
      time: $RemindersTable.$convertertimen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}time'],
        ),
      ),
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ReminderKind, String, String> $converterkind =
      const EnumNameConverter<ReminderKind>(ReminderKind.values);
  static TypeConverter<LocalDate, String> $converterdate =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, String?> $converterdaten =
      NullAwareTypeConverter.wrap($converterdate);
  static TypeConverter<LocalTime, String> $convertertime =
      const LocalTimeConverter();
  static TypeConverter<LocalTime?, String?> $convertertimen =
      NullAwareTypeConverter.wrap($convertertime);
}

class Reminder extends DataClass implements Insertable<Reminder> {
  final String id;

  /// Set for custom reminders about an opportunity as a whole. Those about its
  /// dates belong to the milestones. Added in version 2.
  final String? opportunityId;
  final String? milestoneId;

  /// Set for the follow-up date, and for custom reminders.
  final String? interviewId;
  final String? roundId;
  final String? eventId;
  final String? deadlineId;
  final ReminderKind kind;

  /// What the user wants to be told, for a custom reminder. Added in version 2.
  final String? message;

  /// Days or minutes before, depending on [kind].
  final int? amount;
  final LocalDate? date;
  final LocalTime? time;
  const Reminder({
    required this.id,
    this.opportunityId,
    this.milestoneId,
    this.interviewId,
    this.roundId,
    this.eventId,
    this.deadlineId,
    required this.kind,
    this.message,
    this.amount,
    this.date,
    this.time,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || opportunityId != null) {
      map['opportunity_id'] = Variable<String>(opportunityId);
    }
    if (!nullToAbsent || milestoneId != null) {
      map['milestone_id'] = Variable<String>(milestoneId);
    }
    if (!nullToAbsent || interviewId != null) {
      map['interview_id'] = Variable<String>(interviewId);
    }
    if (!nullToAbsent || roundId != null) {
      map['round_id'] = Variable<String>(roundId);
    }
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    if (!nullToAbsent || deadlineId != null) {
      map['deadline_id'] = Variable<String>(deadlineId);
    }
    {
      map['kind'] = Variable<String>(
        $RemindersTable.$converterkind.toSql(kind),
      );
    }
    if (!nullToAbsent || message != null) {
      map['message'] = Variable<String>(message);
    }
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    if (!nullToAbsent || date != null) {
      map['date'] = Variable<String>(
        $RemindersTable.$converterdaten.toSql(date),
      );
    }
    if (!nullToAbsent || time != null) {
      map['time'] = Variable<String>(
        $RemindersTable.$convertertimen.toSql(time),
      );
    }
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      opportunityId: opportunityId == null && nullToAbsent
          ? const Value.absent()
          : Value(opportunityId),
      milestoneId: milestoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(milestoneId),
      interviewId: interviewId == null && nullToAbsent
          ? const Value.absent()
          : Value(interviewId),
      roundId: roundId == null && nullToAbsent
          ? const Value.absent()
          : Value(roundId),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
      deadlineId: deadlineId == null && nullToAbsent
          ? const Value.absent()
          : Value(deadlineId),
      kind: Value(kind),
      message: message == null && nullToAbsent
          ? const Value.absent()
          : Value(message),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      date: date == null && nullToAbsent ? const Value.absent() : Value(date),
      time: time == null && nullToAbsent ? const Value.absent() : Value(time),
    );
  }

  factory Reminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reminder(
      id: serializer.fromJson<String>(json['id']),
      opportunityId: serializer.fromJson<String?>(json['opportunityId']),
      milestoneId: serializer.fromJson<String?>(json['milestoneId']),
      interviewId: serializer.fromJson<String?>(json['interviewId']),
      roundId: serializer.fromJson<String?>(json['roundId']),
      eventId: serializer.fromJson<String?>(json['eventId']),
      deadlineId: serializer.fromJson<String?>(json['deadlineId']),
      kind: $RemindersTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      message: serializer.fromJson<String?>(json['message']),
      amount: serializer.fromJson<int?>(json['amount']),
      date: serializer.fromJson<LocalDate?>(json['date']),
      time: serializer.fromJson<LocalTime?>(json['time']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'opportunityId': serializer.toJson<String?>(opportunityId),
      'milestoneId': serializer.toJson<String?>(milestoneId),
      'interviewId': serializer.toJson<String?>(interviewId),
      'roundId': serializer.toJson<String?>(roundId),
      'eventId': serializer.toJson<String?>(eventId),
      'deadlineId': serializer.toJson<String?>(deadlineId),
      'kind': serializer.toJson<String>(
        $RemindersTable.$converterkind.toJson(kind),
      ),
      'message': serializer.toJson<String?>(message),
      'amount': serializer.toJson<int?>(amount),
      'date': serializer.toJson<LocalDate?>(date),
      'time': serializer.toJson<LocalTime?>(time),
    };
  }

  Reminder copyWith({
    String? id,
    Value<String?> opportunityId = const Value.absent(),
    Value<String?> milestoneId = const Value.absent(),
    Value<String?> interviewId = const Value.absent(),
    Value<String?> roundId = const Value.absent(),
    Value<String?> eventId = const Value.absent(),
    Value<String?> deadlineId = const Value.absent(),
    ReminderKind? kind,
    Value<String?> message = const Value.absent(),
    Value<int?> amount = const Value.absent(),
    Value<LocalDate?> date = const Value.absent(),
    Value<LocalTime?> time = const Value.absent(),
  }) => Reminder(
    id: id ?? this.id,
    opportunityId: opportunityId.present
        ? opportunityId.value
        : this.opportunityId,
    milestoneId: milestoneId.present ? milestoneId.value : this.milestoneId,
    interviewId: interviewId.present ? interviewId.value : this.interviewId,
    roundId: roundId.present ? roundId.value : this.roundId,
    eventId: eventId.present ? eventId.value : this.eventId,
    deadlineId: deadlineId.present ? deadlineId.value : this.deadlineId,
    kind: kind ?? this.kind,
    message: message.present ? message.value : this.message,
    amount: amount.present ? amount.value : this.amount,
    date: date.present ? date.value : this.date,
    time: time.present ? time.value : this.time,
  );
  Reminder copyWithCompanion(RemindersCompanion data) {
    return Reminder(
      id: data.id.present ? data.id.value : this.id,
      opportunityId: data.opportunityId.present
          ? data.opportunityId.value
          : this.opportunityId,
      milestoneId: data.milestoneId.present
          ? data.milestoneId.value
          : this.milestoneId,
      interviewId: data.interviewId.present
          ? data.interviewId.value
          : this.interviewId,
      roundId: data.roundId.present ? data.roundId.value : this.roundId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      deadlineId: data.deadlineId.present
          ? data.deadlineId.value
          : this.deadlineId,
      kind: data.kind.present ? data.kind.value : this.kind,
      message: data.message.present ? data.message.value : this.message,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      time: data.time.present ? data.time.value : this.time,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reminder(')
          ..write('id: $id, ')
          ..write('opportunityId: $opportunityId, ')
          ..write('milestoneId: $milestoneId, ')
          ..write('interviewId: $interviewId, ')
          ..write('roundId: $roundId, ')
          ..write('eventId: $eventId, ')
          ..write('deadlineId: $deadlineId, ')
          ..write('kind: $kind, ')
          ..write('message: $message, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('time: $time')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    opportunityId,
    milestoneId,
    interviewId,
    roundId,
    eventId,
    deadlineId,
    kind,
    message,
    amount,
    date,
    time,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reminder &&
          other.id == this.id &&
          other.opportunityId == this.opportunityId &&
          other.milestoneId == this.milestoneId &&
          other.interviewId == this.interviewId &&
          other.roundId == this.roundId &&
          other.eventId == this.eventId &&
          other.deadlineId == this.deadlineId &&
          other.kind == this.kind &&
          other.message == this.message &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.time == this.time);
}

class RemindersCompanion extends UpdateCompanion<Reminder> {
  final Value<String> id;
  final Value<String?> opportunityId;
  final Value<String?> milestoneId;
  final Value<String?> interviewId;
  final Value<String?> roundId;
  final Value<String?> eventId;
  final Value<String?> deadlineId;
  final Value<ReminderKind> kind;
  final Value<String?> message;
  final Value<int?> amount;
  final Value<LocalDate?> date;
  final Value<LocalTime?> time;
  final Value<int> rowid;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.opportunityId = const Value.absent(),
    this.milestoneId = const Value.absent(),
    this.interviewId = const Value.absent(),
    this.roundId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.deadlineId = const Value.absent(),
    this.kind = const Value.absent(),
    this.message = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.time = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemindersCompanion.insert({
    required String id,
    this.opportunityId = const Value.absent(),
    this.milestoneId = const Value.absent(),
    this.interviewId = const Value.absent(),
    this.roundId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.deadlineId = const Value.absent(),
    required ReminderKind kind,
    this.message = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.time = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind);
  static Insertable<Reminder> custom({
    Expression<String>? id,
    Expression<String>? opportunityId,
    Expression<String>? milestoneId,
    Expression<String>? interviewId,
    Expression<String>? roundId,
    Expression<String>? eventId,
    Expression<String>? deadlineId,
    Expression<String>? kind,
    Expression<String>? message,
    Expression<int>? amount,
    Expression<String>? date,
    Expression<String>? time,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (opportunityId != null) 'opportunity_id': opportunityId,
      if (milestoneId != null) 'milestone_id': milestoneId,
      if (interviewId != null) 'interview_id': interviewId,
      if (roundId != null) 'round_id': roundId,
      if (eventId != null) 'event_id': eventId,
      if (deadlineId != null) 'deadline_id': deadlineId,
      if (kind != null) 'kind': kind,
      if (message != null) 'message': message,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (time != null) 'time': time,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemindersCompanion copyWith({
    Value<String>? id,
    Value<String?>? opportunityId,
    Value<String?>? milestoneId,
    Value<String?>? interviewId,
    Value<String?>? roundId,
    Value<String?>? eventId,
    Value<String?>? deadlineId,
    Value<ReminderKind>? kind,
    Value<String?>? message,
    Value<int?>? amount,
    Value<LocalDate?>? date,
    Value<LocalTime?>? time,
    Value<int>? rowid,
  }) {
    return RemindersCompanion(
      id: id ?? this.id,
      opportunityId: opportunityId ?? this.opportunityId,
      milestoneId: milestoneId ?? this.milestoneId,
      interviewId: interviewId ?? this.interviewId,
      roundId: roundId ?? this.roundId,
      eventId: eventId ?? this.eventId,
      deadlineId: deadlineId ?? this.deadlineId,
      kind: kind ?? this.kind,
      message: message ?? this.message,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      time: time ?? this.time,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (opportunityId.present) {
      map['opportunity_id'] = Variable<String>(opportunityId.value);
    }
    if (milestoneId.present) {
      map['milestone_id'] = Variable<String>(milestoneId.value);
    }
    if (interviewId.present) {
      map['interview_id'] = Variable<String>(interviewId.value);
    }
    if (roundId.present) {
      map['round_id'] = Variable<String>(roundId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (deadlineId.present) {
      map['deadline_id'] = Variable<String>(deadlineId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $RemindersTable.$converterkind.toSql(kind.value),
      );
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $RemindersTable.$converterdaten.toSql(date.value),
      );
    }
    if (time.present) {
      map['time'] = Variable<String>(
        $RemindersTable.$convertertimen.toSql(time.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('opportunityId: $opportunityId, ')
          ..write('milestoneId: $milestoneId, ')
          ..write('interviewId: $interviewId, ')
          ..write('roundId: $roundId, ')
          ..write('eventId: $eventId, ')
          ..write('deadlineId: $deadlineId, ')
          ..write('kind: $kind, ')
          ..write('message: $message, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('time: $time, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScheduledNotificationsTable extends ScheduledNotifications
    with TableInfo<$ScheduledNotificationsTable, ScheduledNotification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduledNotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _notificationIdMeta = const VerificationMeta(
    'notificationId',
  );
  @override
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
    'notification_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _reminderIdMeta = const VerificationMeta(
    'reminderId',
  );
  @override
  late final GeneratedColumn<String> reminderId = GeneratedColumn<String>(
    'reminder_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String>
  occurrenceDate =
      GeneratedColumn<String>(
        'occurrence_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>(
        $ScheduledNotificationsTable.$converteroccurrenceDate,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> fireAt =
      GeneratedColumn<int>(
        'fire_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ScheduledNotificationsTable.$converterfireAt);
  static const VerificationMeta _signatureMeta = const VerificationMeta(
    'signature',
  );
  @override
  late final GeneratedColumn<String> signature = GeneratedColumn<String>(
    'signature',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    notificationId,
    reminderId,
    occurrenceDate,
    fireAt,
    signature,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scheduled_notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduledNotification> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(
          data['notification_id']!,
          _notificationIdMeta,
        ),
      );
    }
    if (data.containsKey('reminder_id')) {
      context.handle(
        _reminderIdMeta,
        reminderId.isAcceptableOrUnknown(data['reminder_id']!, _reminderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reminderIdMeta);
    }
    if (data.containsKey('signature')) {
      context.handle(
        _signatureMeta,
        signature.isAcceptableOrUnknown(data['signature']!, _signatureMeta),
      );
    } else if (isInserting) {
      context.missing(_signatureMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {notificationId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {reminderId, occurrenceDate},
  ];
  @override
  ScheduledNotification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduledNotification(
      notificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_id'],
      )!,
      reminderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_id'],
      )!,
      occurrenceDate: $ScheduledNotificationsTable.$converteroccurrenceDate
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}occurrence_date'],
            )!,
          ),
      fireAt: $ScheduledNotificationsTable.$converterfireAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}fire_at'],
        )!,
      ),
      signature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signature'],
      )!,
    );
  }

  @override
  $ScheduledNotificationsTable createAlias(String alias) {
    return $ScheduledNotificationsTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, String> $converteroccurrenceDate =
      const LocalDateConverter();
  static TypeConverter<DateTime, int> $converterfireAt =
      const InstantConverter();
}

class ScheduledNotification extends DataClass
    implements Insertable<ScheduledNotification> {
  final int notificationId;
  final String reminderId;
  final LocalDate occurrenceDate;
  final DateTime fireAt;

  /// Fingerprint of the time, text and mode, to detect changes.
  final String signature;
  const ScheduledNotification({
    required this.notificationId,
    required this.reminderId,
    required this.occurrenceDate,
    required this.fireAt,
    required this.signature,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['notification_id'] = Variable<int>(notificationId);
    map['reminder_id'] = Variable<String>(reminderId);
    {
      map['occurrence_date'] = Variable<String>(
        $ScheduledNotificationsTable.$converteroccurrenceDate.toSql(
          occurrenceDate,
        ),
      );
    }
    {
      map['fire_at'] = Variable<int>(
        $ScheduledNotificationsTable.$converterfireAt.toSql(fireAt),
      );
    }
    map['signature'] = Variable<String>(signature);
    return map;
  }

  ScheduledNotificationsCompanion toCompanion(bool nullToAbsent) {
    return ScheduledNotificationsCompanion(
      notificationId: Value(notificationId),
      reminderId: Value(reminderId),
      occurrenceDate: Value(occurrenceDate),
      fireAt: Value(fireAt),
      signature: Value(signature),
    );
  }

  factory ScheduledNotification.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduledNotification(
      notificationId: serializer.fromJson<int>(json['notificationId']),
      reminderId: serializer.fromJson<String>(json['reminderId']),
      occurrenceDate: serializer.fromJson<LocalDate>(json['occurrenceDate']),
      fireAt: serializer.fromJson<DateTime>(json['fireAt']),
      signature: serializer.fromJson<String>(json['signature']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'notificationId': serializer.toJson<int>(notificationId),
      'reminderId': serializer.toJson<String>(reminderId),
      'occurrenceDate': serializer.toJson<LocalDate>(occurrenceDate),
      'fireAt': serializer.toJson<DateTime>(fireAt),
      'signature': serializer.toJson<String>(signature),
    };
  }

  ScheduledNotification copyWith({
    int? notificationId,
    String? reminderId,
    LocalDate? occurrenceDate,
    DateTime? fireAt,
    String? signature,
  }) => ScheduledNotification(
    notificationId: notificationId ?? this.notificationId,
    reminderId: reminderId ?? this.reminderId,
    occurrenceDate: occurrenceDate ?? this.occurrenceDate,
    fireAt: fireAt ?? this.fireAt,
    signature: signature ?? this.signature,
  );
  ScheduledNotification copyWithCompanion(
    ScheduledNotificationsCompanion data,
  ) {
    return ScheduledNotification(
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      reminderId: data.reminderId.present
          ? data.reminderId.value
          : this.reminderId,
      occurrenceDate: data.occurrenceDate.present
          ? data.occurrenceDate.value
          : this.occurrenceDate,
      fireAt: data.fireAt.present ? data.fireAt.value : this.fireAt,
      signature: data.signature.present ? data.signature.value : this.signature,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduledNotification(')
          ..write('notificationId: $notificationId, ')
          ..write('reminderId: $reminderId, ')
          ..write('occurrenceDate: $occurrenceDate, ')
          ..write('fireAt: $fireAt, ')
          ..write('signature: $signature')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    notificationId,
    reminderId,
    occurrenceDate,
    fireAt,
    signature,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduledNotification &&
          other.notificationId == this.notificationId &&
          other.reminderId == this.reminderId &&
          other.occurrenceDate == this.occurrenceDate &&
          other.fireAt == this.fireAt &&
          other.signature == this.signature);
}

class ScheduledNotificationsCompanion
    extends UpdateCompanion<ScheduledNotification> {
  final Value<int> notificationId;
  final Value<String> reminderId;
  final Value<LocalDate> occurrenceDate;
  final Value<DateTime> fireAt;
  final Value<String> signature;
  const ScheduledNotificationsCompanion({
    this.notificationId = const Value.absent(),
    this.reminderId = const Value.absent(),
    this.occurrenceDate = const Value.absent(),
    this.fireAt = const Value.absent(),
    this.signature = const Value.absent(),
  });
  ScheduledNotificationsCompanion.insert({
    this.notificationId = const Value.absent(),
    required String reminderId,
    required LocalDate occurrenceDate,
    required DateTime fireAt,
    required String signature,
  }) : reminderId = Value(reminderId),
       occurrenceDate = Value(occurrenceDate),
       fireAt = Value(fireAt),
       signature = Value(signature);
  static Insertable<ScheduledNotification> custom({
    Expression<int>? notificationId,
    Expression<String>? reminderId,
    Expression<String>? occurrenceDate,
    Expression<int>? fireAt,
    Expression<String>? signature,
  }) {
    return RawValuesInsertable({
      if (notificationId != null) 'notification_id': notificationId,
      if (reminderId != null) 'reminder_id': reminderId,
      if (occurrenceDate != null) 'occurrence_date': occurrenceDate,
      if (fireAt != null) 'fire_at': fireAt,
      if (signature != null) 'signature': signature,
    });
  }

  ScheduledNotificationsCompanion copyWith({
    Value<int>? notificationId,
    Value<String>? reminderId,
    Value<LocalDate>? occurrenceDate,
    Value<DateTime>? fireAt,
    Value<String>? signature,
  }) {
    return ScheduledNotificationsCompanion(
      notificationId: notificationId ?? this.notificationId,
      reminderId: reminderId ?? this.reminderId,
      occurrenceDate: occurrenceDate ?? this.occurrenceDate,
      fireAt: fireAt ?? this.fireAt,
      signature: signature ?? this.signature,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
    }
    if (reminderId.present) {
      map['reminder_id'] = Variable<String>(reminderId.value);
    }
    if (occurrenceDate.present) {
      map['occurrence_date'] = Variable<String>(
        $ScheduledNotificationsTable.$converteroccurrenceDate.toSql(
          occurrenceDate.value,
        ),
      );
    }
    if (fireAt.present) {
      map['fire_at'] = Variable<int>(
        $ScheduledNotificationsTable.$converterfireAt.toSql(fireAt.value),
      );
    }
    if (signature.present) {
      map['signature'] = Variable<String>(signature.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduledNotificationsCompanion(')
          ..write('notificationId: $notificationId, ')
          ..write('reminderId: $reminderId, ')
          ..write('occurrenceDate: $occurrenceDate, ')
          ..write('fireAt: $fireAt, ')
          ..write('signature: $signature')
          ..write(')'))
        .toString();
  }
}

class $MoneyEntriesTable extends MoneyEntries
    with TableInfo<$MoneyEntriesTable, MoneyEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoneyEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MoneyEntriesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MoneyEntriesTable.$converterupdatedAt);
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
  late final GeneratedColumnWithTypeConverter<MoneyCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MoneyCategory>($MoneyEntriesTable.$convertercategory);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($MoneyEntriesTable.$converterdate);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    amount,
    category,
    date,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'money_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoneyEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoneyEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoneyEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $MoneyEntriesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $MoneyEntriesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      category: $MoneyEntriesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      date: $MoneyEntriesTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $MoneyEntriesTable createAlias(String alias) {
    return $MoneyEntriesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const InstantConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const InstantConverter();
  static JsonTypeConverter2<MoneyCategory, String, String> $convertercategory =
      const EnumNameConverter<MoneyCategory>(MoneyCategory.values);
  static TypeConverter<LocalDate, String> $converterdate =
      const LocalDateConverter();
}

class MoneyEntry extends DataClass implements Insertable<MoneyEntry> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int amount;
  final MoneyCategory category;
  final LocalDate date;

  /// The user's own words for what it was.
  final String? note;
  const MoneyEntry({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $MoneyEntriesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $MoneyEntriesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['amount'] = Variable<int>(amount);
    {
      map['category'] = Variable<String>(
        $MoneyEntriesTable.$convertercategory.toSql(category),
      );
    }
    {
      map['date'] = Variable<String>(
        $MoneyEntriesTable.$converterdate.toSql(date),
      );
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  MoneyEntriesCompanion toCompanion(bool nullToAbsent) {
    return MoneyEntriesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      amount: Value(amount),
      category: Value(category),
      date: Value(date),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory MoneyEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoneyEntry(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      amount: serializer.fromJson<int>(json['amount']),
      category: $MoneyEntriesTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      date: serializer.fromJson<LocalDate>(json['date']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'amount': serializer.toJson<int>(amount),
      'category': serializer.toJson<String>(
        $MoneyEntriesTable.$convertercategory.toJson(category),
      ),
      'date': serializer.toJson<LocalDate>(date),
      'note': serializer.toJson<String?>(note),
    };
  }

  MoneyEntry copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? amount,
    MoneyCategory? category,
    LocalDate? date,
    Value<String?> note = const Value.absent(),
  }) => MoneyEntry(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    date: date ?? this.date,
    note: note.present ? note.value : this.note,
  );
  MoneyEntry copyWithCompanion(MoneyEntriesCompanion data) {
    return MoneyEntry(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      amount: data.amount.present ? data.amount.value : this.amount,
      category: data.category.present ? data.category.value : this.category,
      date: data.date.present ? data.date.value : this.date,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoneyEntry(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('amount: $amount, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, amount, category, date, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoneyEntry &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.amount == this.amount &&
          other.category == this.category &&
          other.date == this.date &&
          other.note == this.note);
}

class MoneyEntriesCompanion extends UpdateCompanion<MoneyEntry> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> amount;
  final Value<MoneyCategory> category;
  final Value<LocalDate> date;
  final Value<String?> note;
  final Value<int> rowid;
  const MoneyEntriesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.amount = const Value.absent(),
    this.category = const Value.absent(),
    this.date = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MoneyEntriesCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int amount,
    required MoneyCategory category,
    required LocalDate date,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       amount = Value(amount),
       category = Value(category),
       date = Value(date);
  static Insertable<MoneyEntry> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? amount,
    Expression<String>? category,
    Expression<String>? date,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (amount != null) 'amount': amount,
      if (category != null) 'category': category,
      if (date != null) 'date': date,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MoneyEntriesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? amount,
    Value<MoneyCategory>? category,
    Value<LocalDate>? date,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return MoneyEntriesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $MoneyEntriesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $MoneyEntriesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $MoneyEntriesTable.$convertercategory.toSql(category.value),
      );
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $MoneyEntriesTable.$converterdate.toSql(date.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoneyEntriesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('amount: $amount, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MonthlyBalancesTable extends MonthlyBalances
    with TableInfo<$MonthlyBalancesTable, MonthlyBalance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthlyBalancesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> month =
      GeneratedColumn<String>(
        'month',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($MonthlyBalancesTable.$convertermonth);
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
  List<GeneratedColumn> get $columns => [month, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'monthly_balances';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthlyBalance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
  Set<GeneratedColumn> get $primaryKey => {month};
  @override
  MonthlyBalance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthlyBalance(
      month: $MonthlyBalancesTable.$convertermonth.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}month'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $MonthlyBalancesTable createAlias(String alias) {
    return $MonthlyBalancesTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, String> $convertermonth =
      const LocalDateConverter();
}

class MonthlyBalance extends DataClass implements Insertable<MonthlyBalance> {
  /// The first day of the month.
  final LocalDate month;
  final int amount;
  const MonthlyBalance({required this.month, required this.amount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['month'] = Variable<String>(
        $MonthlyBalancesTable.$convertermonth.toSql(month),
      );
    }
    map['amount'] = Variable<int>(amount);
    return map;
  }

  MonthlyBalancesCompanion toCompanion(bool nullToAbsent) {
    return MonthlyBalancesCompanion(month: Value(month), amount: Value(amount));
  }

  factory MonthlyBalance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthlyBalance(
      month: serializer.fromJson<LocalDate>(json['month']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'month': serializer.toJson<LocalDate>(month),
      'amount': serializer.toJson<int>(amount),
    };
  }

  MonthlyBalance copyWith({LocalDate? month, int? amount}) =>
      MonthlyBalance(month: month ?? this.month, amount: amount ?? this.amount);
  MonthlyBalance copyWithCompanion(MonthlyBalancesCompanion data) {
    return MonthlyBalance(
      month: data.month.present ? data.month.value : this.month,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyBalance(')
          ..write('month: $month, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(month, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthlyBalance &&
          other.month == this.month &&
          other.amount == this.amount);
}

class MonthlyBalancesCompanion extends UpdateCompanion<MonthlyBalance> {
  final Value<LocalDate> month;
  final Value<int> amount;
  final Value<int> rowid;
  const MonthlyBalancesCompanion({
    this.month = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MonthlyBalancesCompanion.insert({
    required LocalDate month,
    required int amount,
    this.rowid = const Value.absent(),
  }) : month = Value(month),
       amount = Value(amount);
  static Insertable<MonthlyBalance> custom({
    Expression<String>? month,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (month != null) 'month': month,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MonthlyBalancesCompanion copyWith({
    Value<LocalDate>? month,
    Value<int>? amount,
    Value<int>? rowid,
  }) {
    return MonthlyBalancesCompanion(
      month: month ?? this.month,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (month.present) {
      map['month'] = Variable<String>(
        $MonthlyBalancesTable.$convertermonth.toSql(month.value),
      );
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
    return (StringBuffer('MonthlyBalancesCompanion(')
          ..write('month: $month, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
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

  /// JSON.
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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $OpportunitiesTable opportunities = $OpportunitiesTable(this);
  late final $TeamMembersTable teamMembers = $TeamMembersTable(this);
  late final $MilestonesTable milestones = $MilestonesTable(this);
  late final $OpportunityStatusHistoryTable opportunityStatusHistory =
      $OpportunityStatusHistoryTable(this);
  late final $InterviewsTable interviews = $InterviewsTable(this);
  late final $InterviewRoundsTable interviewRounds = $InterviewRoundsTable(
    this,
  );
  late final $InterviewChecklistItemsTable interviewChecklistItems =
      $InterviewChecklistItemsTable(this);
  late final $InterviewStatusHistoryTable interviewStatusHistory =
      $InterviewStatusHistoryTable(this);
  late final $EventsTable events = $EventsTable(this);
  late final $DeadlinesTable deadlines = $DeadlinesTable(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $ScheduledNotificationsTable scheduledNotifications =
      $ScheduledNotificationsTable(this);
  late final $MoneyEntriesTable moneyEntries = $MoneyEntriesTable(this);
  late final $MonthlyBalancesTable monthlyBalances = $MonthlyBalancesTable(
    this,
  );
  late final $SettingsTable settings = $SettingsTable(this);
  late final Index opportunitiesStatus = Index(
    'opportunities_status',
    'CREATE INDEX opportunities_status ON opportunities (status)',
  );
  late final Index opportunitiesCategory = Index(
    'opportunities_category',
    'CREATE INDEX opportunities_category ON opportunities (category)',
  );
  late final Index teamMembersOpportunity = Index(
    'team_members_opportunity',
    'CREATE INDEX team_members_opportunity ON team_members (opportunity_id)',
  );
  late final Index milestonesOpportunity = Index(
    'milestones_opportunity',
    'CREATE INDEX milestones_opportunity ON milestones (opportunity_id)',
  );
  late final Index milestonesDate = Index(
    'milestones_date',
    'CREATE INDEX milestones_date ON milestones (date)',
  );
  late final Index milestonesOneRegistration = Index(
    'milestones_one_registration',
    'CREATE UNIQUE INDEX milestones_one_registration ON milestones (opportunity_id) WHERE category = \'registrationDeadline\'',
  );
  late final Index opportunityHistoryOwner = Index(
    'opportunity_history_owner',
    'CREATE INDEX opportunity_history_owner ON opportunity_status_history (opportunity_id)',
  );
  late final Index interviewsStatus = Index(
    'interviews_status',
    'CREATE INDEX interviews_status ON interviews (status)',
  );
  late final Index interviewRoundsInterview = Index(
    'interview_rounds_interview',
    'CREATE INDEX interview_rounds_interview ON interview_rounds (interview_id)',
  );
  late final Index interviewRoundsDate = Index(
    'interview_rounds_date',
    'CREATE INDEX interview_rounds_date ON interview_rounds (date)',
  );
  late final Index checklistInterview = Index(
    'checklist_interview',
    'CREATE INDEX checklist_interview ON interview_checklist_items (interview_id)',
  );
  late final Index interviewHistoryOwner = Index(
    'interview_history_owner',
    'CREATE INDEX interview_history_owner ON interview_status_history (interview_id)',
  );
  late final Index eventsDate = Index(
    'events_date',
    'CREATE INDEX events_date ON events (date)',
  );
  late final Index deadlinesDate = Index(
    'deadlines_date',
    'CREATE INDEX deadlines_date ON deadlines (date)',
  );
  late final Index deadlinesStatus = Index(
    'deadlines_status',
    'CREATE INDEX deadlines_status ON deadlines (status)',
  );
  late final Index notesOpportunity = Index(
    'notes_opportunity',
    'CREATE INDEX notes_opportunity ON notes (opportunity_id)',
  );
  late final Index notesMilestone = Index(
    'notes_milestone',
    'CREATE INDEX notes_milestone ON notes (milestone_id)',
  );
  late final Index notesInterview = Index(
    'notes_interview',
    'CREATE INDEX notes_interview ON notes (interview_id)',
  );
  late final Index notesRound = Index(
    'notes_round',
    'CREATE INDEX notes_round ON notes (round_id)',
  );
  late final Index notesEvent = Index(
    'notes_event',
    'CREATE INDEX notes_event ON notes (event_id)',
  );
  late final Index notesDeadline = Index(
    'notes_deadline',
    'CREATE INDEX notes_deadline ON notes (deadline_id)',
  );
  late final Index attachmentsOpportunity = Index(
    'attachments_opportunity',
    'CREATE INDEX attachments_opportunity ON attachments (opportunity_id)',
  );
  late final Index attachmentsInterview = Index(
    'attachments_interview',
    'CREATE INDEX attachments_interview ON attachments (interview_id)',
  );
  late final Index attachmentsEvent = Index(
    'attachments_event',
    'CREATE INDEX attachments_event ON attachments (event_id)',
  );
  late final Index attachmentsDeadline = Index(
    'attachments_deadline',
    'CREATE INDEX attachments_deadline ON attachments (deadline_id)',
  );
  late final Index remindersOpportunity = Index(
    'reminders_opportunity',
    'CREATE INDEX reminders_opportunity ON reminders (opportunity_id)',
  );
  late final Index remindersMilestone = Index(
    'reminders_milestone',
    'CREATE INDEX reminders_milestone ON reminders (milestone_id)',
  );
  late final Index remindersInterview = Index(
    'reminders_interview',
    'CREATE INDEX reminders_interview ON reminders (interview_id)',
  );
  late final Index remindersRound = Index(
    'reminders_round',
    'CREATE INDEX reminders_round ON reminders (round_id)',
  );
  late final Index remindersEvent = Index(
    'reminders_event',
    'CREATE INDEX reminders_event ON reminders (event_id)',
  );
  late final Index remindersDeadline = Index(
    'reminders_deadline',
    'CREATE INDEX reminders_deadline ON reminders (deadline_id)',
  );
  late final Index moneyEntriesDate = Index(
    'money_entries_date',
    'CREATE INDEX money_entries_date ON money_entries (date)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    opportunities,
    teamMembers,
    milestones,
    opportunityStatusHistory,
    interviews,
    interviewRounds,
    interviewChecklistItems,
    interviewStatusHistory,
    events,
    deadlines,
    notes,
    attachments,
    reminders,
    scheduledNotifications,
    moneyEntries,
    monthlyBalances,
    settings,
    opportunitiesStatus,
    opportunitiesCategory,
    teamMembersOpportunity,
    milestonesOpportunity,
    milestonesDate,
    milestonesOneRegistration,
    opportunityHistoryOwner,
    interviewsStatus,
    interviewRoundsInterview,
    interviewRoundsDate,
    checklistInterview,
    interviewHistoryOwner,
    eventsDate,
    deadlinesDate,
    deadlinesStatus,
    notesOpportunity,
    notesMilestone,
    notesInterview,
    notesRound,
    notesEvent,
    notesDeadline,
    attachmentsOpportunity,
    attachmentsInterview,
    attachmentsEvent,
    attachmentsDeadline,
    remindersOpportunity,
    remindersMilestone,
    remindersInterview,
    remindersRound,
    remindersEvent,
    remindersDeadline,
    moneyEntriesDate,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'opportunities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('team_members', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'opportunities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('milestones', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'opportunities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('opportunity_status_history', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'interviews',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('interview_rounds', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'interviews',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('interview_checklist_items', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'interviews',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('interview_status_history', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'opportunities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'milestones',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'interviews',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'interview_rounds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'events',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'deadlines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'opportunities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'interviews',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'events',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'deadlines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'opportunities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'milestones',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'interviews',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'interview_rounds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'events',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'deadlines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminders', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$OpportunitiesTableCreateCompanionBuilder =
    OpportunitiesCompanion Function({
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      required String name,
      Value<String?> organizer,
      required OpportunityCategory category,
      Value<String?> description,
      Value<String?> registrationUrl,
      Value<String?> websiteUrl,
      Value<LocalDate?> registeredOn,
      required ParticipationType participationType,
      Value<String?> teamName,
      Value<String?> projectTitle,
      Value<String?> projectDescription,
      required OpportunityStatus status,
      Value<int> rowid,
    });
typedef $$OpportunitiesTableUpdateCompanionBuilder =
    OpportunitiesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> name,
      Value<String?> organizer,
      Value<OpportunityCategory> category,
      Value<String?> description,
      Value<String?> registrationUrl,
      Value<String?> websiteUrl,
      Value<LocalDate?> registeredOn,
      Value<ParticipationType> participationType,
      Value<String?> teamName,
      Value<String?> projectTitle,
      Value<String?> projectDescription,
      Value<OpportunityStatus> status,
      Value<int> rowid,
    });

final class $$OpportunitiesTableReferences
    extends BaseReferences<_$AppDatabase, $OpportunitiesTable, Opportunity> {
  $$OpportunitiesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$TeamMembersTable, List<TeamMember>>
  _teamMembersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.teamMembers,
    aliasName: 'opportunities__id__team_members__opportunity_id',
  );

  $$TeamMembersTableProcessedTableManager get teamMembersRefs {
    final manager = $$TeamMembersTableTableManager(
      $_db,
      $_db.teamMembers,
    ).filter((f) => f.opportunityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_teamMembersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MilestonesTable, List<Milestone>>
  _milestonesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.milestones,
    aliasName: 'opportunities__id__milestones__opportunity_id',
  );

  $$MilestonesTableProcessedTableManager get milestonesRefs {
    final manager = $$MilestonesTableTableManager(
      $_db,
      $_db.milestones,
    ).filter((f) => f.opportunityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_milestonesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $OpportunityStatusHistoryTable,
    List<OpportunityStatusChange>
  >
  _opportunityStatusHistoryRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.opportunityStatusHistory,
        aliasName:
            'opportunities__id__opportunity_status_history__opportunity_id',
      );

  $$OpportunityStatusHistoryTableProcessedTableManager
  get opportunityStatusHistoryRefs {
    final manager = $$OpportunityStatusHistoryTableTableManager(
      $_db,
      $_db.opportunityStatusHistory,
    ).filter((f) => f.opportunityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _opportunityStatusHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NotesTable, List<Note>> _notesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'opportunities__id__notes__opportunity_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.opportunityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: 'opportunities__id__attachments__opportunity_id',
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.opportunityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RemindersTable, List<Reminder>>
  _remindersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'opportunities__id__reminders__opportunity_id',
  );

  $$RemindersTableProcessedTableManager get remindersRefs {
    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.opportunityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OpportunitiesTableFilterComposer
    extends Composer<_$AppDatabase, $OpportunitiesTable> {
  $$OpportunitiesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organizer => $composableBuilder(
    column: $table.organizer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    OpportunityCategory,
    OpportunityCategory,
    String
  >
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registrationUrl => $composableBuilder(
    column: $table.registrationUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get websiteUrl => $composableBuilder(
    column: $table.websiteUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get registeredOn => $composableBuilder(
    column: $table.registeredOn,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ParticipationType, ParticipationType, String>
  get participationType => $composableBuilder(
    column: $table.participationType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get teamName => $composableBuilder(
    column: $table.teamName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectTitle => $composableBuilder(
    column: $table.projectTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectDescription => $composableBuilder(
    column: $table.projectDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OpportunityStatus, OpportunityStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> teamMembersRefs(
    Expression<bool> Function($$TeamMembersTableFilterComposer f) f,
  ) {
    final $$TeamMembersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.teamMembers,
      getReferencedColumn: (t) => t.opportunityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamMembersTableFilterComposer(
            $db: $db,
            $table: $db.teamMembers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> milestonesRefs(
    Expression<bool> Function($$MilestonesTableFilterComposer f) f,
  ) {
    final $$MilestonesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.opportunityId,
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

  Expression<bool> opportunityStatusHistoryRefs(
    Expression<bool> Function($$OpportunityStatusHistoryTableFilterComposer f)
    f,
  ) {
    final $$OpportunityStatusHistoryTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.opportunityStatusHistory,
          getReferencedColumn: (t) => t.opportunityId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OpportunityStatusHistoryTableFilterComposer(
                $db: $db,
                $table: $db.opportunityStatusHistory,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.opportunityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.opportunityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($$RemindersTableFilterComposer f) f,
  ) {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.opportunityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OpportunitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $OpportunitiesTable> {
  $$OpportunitiesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organizer => $composableBuilder(
    column: $table.organizer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registrationUrl => $composableBuilder(
    column: $table.registrationUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get websiteUrl => $composableBuilder(
    column: $table.websiteUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registeredOn => $composableBuilder(
    column: $table.registeredOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get participationType => $composableBuilder(
    column: $table.participationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get teamName => $composableBuilder(
    column: $table.teamName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectTitle => $composableBuilder(
    column: $table.projectTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectDescription => $composableBuilder(
    column: $table.projectDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OpportunitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OpportunitiesTable> {
  $$OpportunitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get organizer =>
      $composableBuilder(column: $table.organizer, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OpportunityCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get registrationUrl => $composableBuilder(
    column: $table.registrationUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get websiteUrl => $composableBuilder(
    column: $table.websiteUrl,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get registeredOn =>
      $composableBuilder(
        column: $table.registeredOn,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<ParticipationType, String>
  get participationType => $composableBuilder(
    column: $table.participationType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get teamName =>
      $composableBuilder(column: $table.teamName, builder: (column) => column);

  GeneratedColumn<String> get projectTitle => $composableBuilder(
    column: $table.projectTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectDescription => $composableBuilder(
    column: $table.projectDescription,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<OpportunityStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  Expression<T> teamMembersRefs<T extends Object>(
    Expression<T> Function($$TeamMembersTableAnnotationComposer a) f,
  ) {
    final $$TeamMembersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.teamMembers,
      getReferencedColumn: (t) => t.opportunityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamMembersTableAnnotationComposer(
            $db: $db,
            $table: $db.teamMembers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> milestonesRefs<T extends Object>(
    Expression<T> Function($$MilestonesTableAnnotationComposer a) f,
  ) {
    final $$MilestonesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.opportunityId,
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

  Expression<T> opportunityStatusHistoryRefs<T extends Object>(
    Expression<T> Function($$OpportunityStatusHistoryTableAnnotationComposer a)
    f,
  ) {
    final $$OpportunityStatusHistoryTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.opportunityStatusHistory,
          getReferencedColumn: (t) => t.opportunityId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OpportunityStatusHistoryTableAnnotationComposer(
                $db: $db,
                $table: $db.opportunityStatusHistory,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.opportunityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.opportunityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($$RemindersTableAnnotationComposer a) f,
  ) {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.opportunityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OpportunitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OpportunitiesTable,
          Opportunity,
          $$OpportunitiesTableFilterComposer,
          $$OpportunitiesTableOrderingComposer,
          $$OpportunitiesTableAnnotationComposer,
          $$OpportunitiesTableCreateCompanionBuilder,
          $$OpportunitiesTableUpdateCompanionBuilder,
          (Opportunity, $$OpportunitiesTableReferences),
          Opportunity,
          PrefetchHooks Function({
            bool teamMembersRefs,
            bool milestonesRefs,
            bool opportunityStatusHistoryRefs,
            bool notesRefs,
            bool attachmentsRefs,
            bool remindersRefs,
          })
        > {
  $$OpportunitiesTableTableManager(_$AppDatabase db, $OpportunitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OpportunitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OpportunitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OpportunitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> organizer = const Value.absent(),
                Value<OpportunityCategory> category = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> registrationUrl = const Value.absent(),
                Value<String?> websiteUrl = const Value.absent(),
                Value<LocalDate?> registeredOn = const Value.absent(),
                Value<ParticipationType> participationType =
                    const Value.absent(),
                Value<String?> teamName = const Value.absent(),
                Value<String?> projectTitle = const Value.absent(),
                Value<String?> projectDescription = const Value.absent(),
                Value<OpportunityStatus> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OpportunitiesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                organizer: organizer,
                category: category,
                description: description,
                registrationUrl: registrationUrl,
                websiteUrl: websiteUrl,
                registeredOn: registeredOn,
                participationType: participationType,
                teamName: teamName,
                projectTitle: projectTitle,
                projectDescription: projectDescription,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String name,
                Value<String?> organizer = const Value.absent(),
                required OpportunityCategory category,
                Value<String?> description = const Value.absent(),
                Value<String?> registrationUrl = const Value.absent(),
                Value<String?> websiteUrl = const Value.absent(),
                Value<LocalDate?> registeredOn = const Value.absent(),
                required ParticipationType participationType,
                Value<String?> teamName = const Value.absent(),
                Value<String?> projectTitle = const Value.absent(),
                Value<String?> projectDescription = const Value.absent(),
                required OpportunityStatus status,
                Value<int> rowid = const Value.absent(),
              }) => OpportunitiesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                organizer: organizer,
                category: category,
                description: description,
                registrationUrl: registrationUrl,
                websiteUrl: websiteUrl,
                registeredOn: registeredOn,
                participationType: participationType,
                teamName: teamName,
                projectTitle: projectTitle,
                projectDescription: projectDescription,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OpportunitiesTable, Opportunity>(table),
                  $$OpportunitiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                teamMembersRefs = false,
                milestonesRefs = false,
                opportunityStatusHistoryRefs = false,
                notesRefs = false,
                attachmentsRefs = false,
                remindersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (teamMembersRefs) db.teamMembers,
                    if (milestonesRefs) db.milestones,
                    if (opportunityStatusHistoryRefs)
                      db.opportunityStatusHistory,
                    if (notesRefs) db.notes,
                    if (attachmentsRefs) db.attachments,
                    if (remindersRefs) db.reminders,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (teamMembersRefs)
                        await $_getPrefetchedDataByColumns<
                          Opportunity,
                          $OpportunitiesTable,
                          TeamMember,
                          $TeamMembersTable
                        >(
                          currentTable: table,
                          referencedTable: $$OpportunitiesTableReferences
                              ._teamMembersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OpportunitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).teamMembersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'opportunity_id',
                          typedResults: items,
                        ),
                      if (milestonesRefs)
                        await $_getPrefetchedDataByColumns<
                          Opportunity,
                          $OpportunitiesTable,
                          Milestone,
                          $MilestonesTable
                        >(
                          currentTable: table,
                          referencedTable: $$OpportunitiesTableReferences
                              ._milestonesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OpportunitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).milestonesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'opportunity_id',
                          typedResults: items,
                        ),
                      if (opportunityStatusHistoryRefs)
                        await $_getPrefetchedDataByColumns<
                          Opportunity,
                          $OpportunitiesTable,
                          OpportunityStatusChange,
                          $OpportunityStatusHistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$OpportunitiesTableReferences
                              ._opportunityStatusHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OpportunitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).opportunityStatusHistoryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'opportunity_id',
                          typedResults: items,
                        ),
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          Opportunity,
                          $OpportunitiesTable,
                          Note,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$OpportunitiesTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OpportunitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).notesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'opportunity_id',
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Opportunity,
                          $OpportunitiesTable,
                          Attachment,
                          $AttachmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$OpportunitiesTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OpportunitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'opportunity_id',
                          typedResults: items,
                        ),
                      if (remindersRefs)
                        await $_getPrefetchedDataByColumns<
                          Opportunity,
                          $OpportunitiesTable,
                          Reminder,
                          $RemindersTable
                        >(
                          currentTable: table,
                          referencedTable: $$OpportunitiesTableReferences
                              ._remindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OpportunitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).remindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'opportunity_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$OpportunitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OpportunitiesTable,
      Opportunity,
      $$OpportunitiesTableFilterComposer,
      $$OpportunitiesTableOrderingComposer,
      $$OpportunitiesTableAnnotationComposer,
      $$OpportunitiesTableCreateCompanionBuilder,
      $$OpportunitiesTableUpdateCompanionBuilder,
      (Opportunity, $$OpportunitiesTableReferences),
      Opportunity,
      PrefetchHooks Function({
        bool teamMembersRefs,
        bool milestonesRefs,
        bool opportunityStatusHistoryRefs,
        bool notesRefs,
        bool attachmentsRefs,
        bool remindersRefs,
      })
    >;
typedef $$TeamMembersTableCreateCompanionBuilder =
    TeamMembersCompanion Function({
      required String id,
      required String opportunityId,
      required String name,
      required int position,
      Value<int> rowid,
    });
typedef $$TeamMembersTableUpdateCompanionBuilder =
    TeamMembersCompanion Function({
      Value<String> id,
      Value<String> opportunityId,
      Value<String> name,
      Value<int> position,
      Value<int> rowid,
    });

final class $$TeamMembersTableReferences
    extends BaseReferences<_$AppDatabase, $TeamMembersTable, TeamMember> {
  $$TeamMembersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OpportunitiesTable _opportunityIdTable(_$AppDatabase db) => db
      .opportunities
      .createAlias('team_members__opportunity_id__opportunities__id');

  $$OpportunitiesTableProcessedTableManager get opportunityId {
    final $_column = $_itemColumn<String>('opportunity_id')!;

    final manager = $$OpportunitiesTableTableManager(
      $_db,
      $_db.opportunities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_opportunityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TeamMembersTableFilterComposer
    extends Composer<_$AppDatabase, $TeamMembersTable> {
  $$TeamMembersTableFilterComposer({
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

  $$OpportunitiesTableFilterComposer get opportunityId {
    final $$OpportunitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableFilterComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TeamMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $TeamMembersTable> {
  $$TeamMembersTableOrderingComposer({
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

  $$OpportunitiesTableOrderingComposer get opportunityId {
    final $$OpportunitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableOrderingComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TeamMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $TeamMembersTable> {
  $$TeamMembersTableAnnotationComposer({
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

  $$OpportunitiesTableAnnotationComposer get opportunityId {
    final $$OpportunitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TeamMembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TeamMembersTable,
          TeamMember,
          $$TeamMembersTableFilterComposer,
          $$TeamMembersTableOrderingComposer,
          $$TeamMembersTableAnnotationComposer,
          $$TeamMembersTableCreateCompanionBuilder,
          $$TeamMembersTableUpdateCompanionBuilder,
          (TeamMember, $$TeamMembersTableReferences),
          TeamMember,
          PrefetchHooks Function({bool opportunityId})
        > {
  $$TeamMembersTableTableManager(_$AppDatabase db, $TeamMembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TeamMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TeamMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TeamMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> opportunityId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TeamMembersCompanion(
                id: id,
                opportunityId: opportunityId,
                name: name,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String opportunityId,
                required String name,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => TeamMembersCompanion.insert(
                id: id,
                opportunityId: opportunityId,
                name: name,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TeamMembersTable, TeamMember>(table),
                  $$TeamMembersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({opportunityId = false}) {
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
                    if (opportunityId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.opportunityId,
                        referencedTable: $$TeamMembersTableReferences
                            ._opportunityIdTable(db),
                        referencedColumn: $$TeamMembersTableReferences
                            ._opportunityIdTable(db)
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

typedef $$TeamMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TeamMembersTable,
      TeamMember,
      $$TeamMembersTableFilterComposer,
      $$TeamMembersTableOrderingComposer,
      $$TeamMembersTableAnnotationComposer,
      $$TeamMembersTableCreateCompanionBuilder,
      $$TeamMembersTableUpdateCompanionBuilder,
      (TeamMember, $$TeamMembersTableReferences),
      TeamMember,
      PrefetchHooks Function({bool opportunityId})
    >;
typedef $$MilestonesTableCreateCompanionBuilder = MilestonesCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String opportunityId,
  required String title,
  Value<String?> description,
  required MilestoneCategory category,
  required LocalDate date,
  Value<LocalTime?> time,
  required MilestoneState state,
  Value<DateTime?> completedAt,
  Value<int> rowid,
});
typedef $$MilestonesTableUpdateCompanionBuilder = MilestonesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> opportunityId,
  Value<String> title,
  Value<String?> description,
  Value<MilestoneCategory> category,
  Value<LocalDate> date,
  Value<LocalTime?> time,
  Value<MilestoneState> state,
  Value<DateTime?> completedAt,
  Value<int> rowid,
});

final class $$MilestonesTableReferences
    extends BaseReferences<_$AppDatabase, $MilestonesTable, Milestone> {
  $$MilestonesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OpportunitiesTable _opportunityIdTable(_$AppDatabase db) => db
      .opportunities
      .createAlias('milestones__opportunity_id__opportunities__id');

  $$OpportunitiesTableProcessedTableManager get opportunityId {
    final $_column = $_itemColumn<String>('opportunity_id')!;

    final manager = $$OpportunitiesTableTableManager(
      $_db,
      $_db.opportunities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_opportunityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$NotesTable, List<Note>> _notesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'milestones__id__notes__milestone_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.milestoneId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RemindersTable, List<Reminder>>
  _remindersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'milestones__id__reminders__milestone_id',
  );

  $$RemindersTableProcessedTableManager get remindersRefs {
    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.milestoneId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MilestonesTableFilterComposer
    extends Composer<_$AppDatabase, $MilestonesTable> {
  $$MilestonesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MilestoneCategory, MilestoneCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalTime?, LocalTime, String> get time =>
      $composableBuilder(
        column: $table.time,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<MilestoneState, MilestoneState, String>
  get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get completedAt =>
      $composableBuilder(
        column: $table.completedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$OpportunitiesTableFilterComposer get opportunityId {
    final $$OpportunitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableFilterComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.milestoneId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($$RemindersTableFilterComposer f) f,
  ) {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.milestoneId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MilestonesTableOrderingComposer
    extends Composer<_$AppDatabase, $MilestonesTable> {
  $$MilestonesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$OpportunitiesTableOrderingComposer get opportunityId {
    final $$OpportunitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableOrderingComposer(
            $db: $db,
            $table: $db.opportunities,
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
    extends Composer<_$AppDatabase, $MilestonesTable> {
  $$MilestonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<MilestoneCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalTime?, String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MilestoneState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get completedAt =>
      $composableBuilder(
        column: $table.completedAt,
        builder: (column) => column,
      );

  $$OpportunitiesTableAnnotationComposer get opportunityId {
    final $$OpportunitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.milestoneId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($$RemindersTableAnnotationComposer a) f,
  ) {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.milestoneId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MilestonesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MilestonesTable,
          Milestone,
          $$MilestonesTableFilterComposer,
          $$MilestonesTableOrderingComposer,
          $$MilestonesTableAnnotationComposer,
          $$MilestonesTableCreateCompanionBuilder,
          $$MilestonesTableUpdateCompanionBuilder,
          (Milestone, $$MilestonesTableReferences),
          Milestone,
          PrefetchHooks Function({
            bool opportunityId,
            bool notesRefs,
            bool remindersRefs,
          })
        > {
  $$MilestonesTableTableManager(_$AppDatabase db, $MilestonesTable table)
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
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> opportunityId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<MilestoneCategory> category = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<LocalTime?> time = const Value.absent(),
                Value<MilestoneState> state = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MilestonesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                opportunityId: opportunityId,
                title: title,
                description: description,
                category: category,
                date: date,
                time: time,
                state: state,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String opportunityId,
                required String title,
                Value<String?> description = const Value.absent(),
                required MilestoneCategory category,
                required LocalDate date,
                Value<LocalTime?> time = const Value.absent(),
                required MilestoneState state,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MilestonesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                opportunityId: opportunityId,
                title: title,
                description: description,
                category: category,
                date: date,
                time: time,
                state: state,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MilestonesTable, Milestone>(table),
                  $$MilestonesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                opportunityId = false,
                notesRefs = false,
                remindersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (notesRefs) db.notes,
                    if (remindersRefs) db.reminders,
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
                        if (opportunityId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.opportunityId,
                            referencedTable: $$MilestonesTableReferences
                                ._opportunityIdTable(db),
                            referencedColumn: $$MilestonesTableReferences
                                ._opportunityIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          Milestone,
                          $MilestonesTable,
                          Note,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MilestonesTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MilestonesTableReferences(
                                db,
                                table,
                                p0,
                              ).notesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'milestone_id',
                          typedResults: items,
                        ),
                      if (remindersRefs)
                        await $_getPrefetchedDataByColumns<
                          Milestone,
                          $MilestonesTable,
                          Reminder,
                          $RemindersTable
                        >(
                          currentTable: table,
                          referencedTable: $$MilestonesTableReferences
                              ._remindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MilestonesTableReferences(
                                db,
                                table,
                                p0,
                              ).remindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'milestone_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MilestonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MilestonesTable,
      Milestone,
      $$MilestonesTableFilterComposer,
      $$MilestonesTableOrderingComposer,
      $$MilestonesTableAnnotationComposer,
      $$MilestonesTableCreateCompanionBuilder,
      $$MilestonesTableUpdateCompanionBuilder,
      (Milestone, $$MilestonesTableReferences),
      Milestone,
      PrefetchHooks Function({
        bool opportunityId,
        bool notesRefs,
        bool remindersRefs,
      })
    >;
typedef $$OpportunityStatusHistoryTableCreateCompanionBuilder =
    OpportunityStatusHistoryCompanion Function({
      required String id,
      required String opportunityId,
      required OpportunityStatus status,
      required DateTime changedAt,
      Value<int> rowid,
    });
typedef $$OpportunityStatusHistoryTableUpdateCompanionBuilder =
    OpportunityStatusHistoryCompanion Function({
      Value<String> id,
      Value<String> opportunityId,
      Value<OpportunityStatus> status,
      Value<DateTime> changedAt,
      Value<int> rowid,
    });

final class $$OpportunityStatusHistoryTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $OpportunityStatusHistoryTable,
          OpportunityStatusChange
        > {
  $$OpportunityStatusHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $OpportunitiesTable _opportunityIdTable(_$AppDatabase db) =>
      db.opportunities.createAlias(
        'opportunity_status_history__opportunity_id__opportunities__id',
      );

  $$OpportunitiesTableProcessedTableManager get opportunityId {
    final $_column = $_itemColumn<String>('opportunity_id')!;

    final manager = $$OpportunitiesTableTableManager(
      $_db,
      $_db.opportunities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_opportunityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OpportunityStatusHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $OpportunityStatusHistoryTable> {
  $$OpportunityStatusHistoryTableFilterComposer({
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

  ColumnWithTypeConverterFilters<OpportunityStatus, OpportunityStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get changedAt =>
      $composableBuilder(
        column: $table.changedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$OpportunitiesTableFilterComposer get opportunityId {
    final $$OpportunitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableFilterComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OpportunityStatusHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $OpportunityStatusHistoryTable> {
  $$OpportunityStatusHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$OpportunitiesTableOrderingComposer get opportunityId {
    final $$OpportunitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableOrderingComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OpportunityStatusHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $OpportunityStatusHistoryTable> {
  $$OpportunityStatusHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OpportunityStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);

  $$OpportunitiesTableAnnotationComposer get opportunityId {
    final $$OpportunitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OpportunityStatusHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OpportunityStatusHistoryTable,
          OpportunityStatusChange,
          $$OpportunityStatusHistoryTableFilterComposer,
          $$OpportunityStatusHistoryTableOrderingComposer,
          $$OpportunityStatusHistoryTableAnnotationComposer,
          $$OpportunityStatusHistoryTableCreateCompanionBuilder,
          $$OpportunityStatusHistoryTableUpdateCompanionBuilder,
          (OpportunityStatusChange, $$OpportunityStatusHistoryTableReferences),
          OpportunityStatusChange,
          PrefetchHooks Function({bool opportunityId})
        > {
  $$OpportunityStatusHistoryTableTableManager(
    _$AppDatabase db,
    $OpportunityStatusHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OpportunityStatusHistoryTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$OpportunityStatusHistoryTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OpportunityStatusHistoryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> opportunityId = const Value.absent(),
                Value<OpportunityStatus> status = const Value.absent(),
                Value<DateTime> changedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OpportunityStatusHistoryCompanion(
                id: id,
                opportunityId: opportunityId,
                status: status,
                changedAt: changedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String opportunityId,
                required OpportunityStatus status,
                required DateTime changedAt,
                Value<int> rowid = const Value.absent(),
              }) => OpportunityStatusHistoryCompanion.insert(
                id: id,
                opportunityId: opportunityId,
                status: status,
                changedAt: changedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $OpportunityStatusHistoryTable,
                    OpportunityStatusChange
                  >(table),
                  $$OpportunityStatusHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({opportunityId = false}) {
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
                    if (opportunityId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.opportunityId,
                        referencedTable:
                            $$OpportunityStatusHistoryTableReferences
                                ._opportunityIdTable(db),
                        referencedColumn:
                            $$OpportunityStatusHistoryTableReferences
                                ._opportunityIdTable(db)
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

typedef $$OpportunityStatusHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OpportunityStatusHistoryTable,
      OpportunityStatusChange,
      $$OpportunityStatusHistoryTableFilterComposer,
      $$OpportunityStatusHistoryTableOrderingComposer,
      $$OpportunityStatusHistoryTableAnnotationComposer,
      $$OpportunityStatusHistoryTableCreateCompanionBuilder,
      $$OpportunityStatusHistoryTableUpdateCompanionBuilder,
      (OpportunityStatusChange, $$OpportunityStatusHistoryTableReferences),
      OpportunityStatusChange,
      PrefetchHooks Function({bool opportunityId})
    >;
typedef $$InterviewsTableCreateCompanionBuilder = InterviewsCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String company,
  required String jobTitle,
  required JobType jobType,
  Value<LocalDate?> appliedOn,
  required InterviewStatus status,
  Value<String?> recruiterContact,
  Value<String?> preparationNotes,
  Value<LocalDate?> followUpOn,
  Value<int> rowid,
});
typedef $$InterviewsTableUpdateCompanionBuilder = InterviewsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> company,
  Value<String> jobTitle,
  Value<JobType> jobType,
  Value<LocalDate?> appliedOn,
  Value<InterviewStatus> status,
  Value<String?> recruiterContact,
  Value<String?> preparationNotes,
  Value<LocalDate?> followUpOn,
  Value<int> rowid,
});

final class $$InterviewsTableReferences
    extends BaseReferences<_$AppDatabase, $InterviewsTable, Interview> {
  $$InterviewsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$InterviewRoundsTable, List<InterviewRound>>
  _interviewRoundsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.interviewRounds,
    aliasName: 'interviews__id__interview_rounds__interview_id',
  );

  $$InterviewRoundsTableProcessedTableManager get interviewRoundsRefs {
    final manager = $$InterviewRoundsTableTableManager(
      $_db,
      $_db.interviewRounds,
    ).filter((f) => f.interviewId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _interviewRoundsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InterviewChecklistItemsTable, List<ChecklistItem>>
  _interviewChecklistItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.interviewChecklistItems,
        aliasName: 'interviews__id__interview_checklist_items__interview_id',
      );

  $$InterviewChecklistItemsTableProcessedTableManager
  get interviewChecklistItemsRefs {
    final manager = $$InterviewChecklistItemsTableTableManager(
      $_db,
      $_db.interviewChecklistItems,
    ).filter((f) => f.interviewId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _interviewChecklistItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $InterviewStatusHistoryTable,
    List<InterviewStatusChange>
  >
  _interviewStatusHistoryRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.interviewStatusHistory,
        aliasName: 'interviews__id__interview_status_history__interview_id',
      );

  $$InterviewStatusHistoryTableProcessedTableManager
  get interviewStatusHistoryRefs {
    final manager = $$InterviewStatusHistoryTableTableManager(
      $_db,
      $_db.interviewStatusHistory,
    ).filter((f) => f.interviewId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _interviewStatusHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NotesTable, List<Note>> _notesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'interviews__id__notes__interview_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.interviewId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: 'interviews__id__attachments__interview_id',
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.interviewId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RemindersTable, List<Reminder>>
  _remindersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'interviews__id__reminders__interview_id',
  );

  $$RemindersTableProcessedTableManager get remindersRefs {
    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.interviewId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InterviewsTableFilterComposer
    extends Composer<_$AppDatabase, $InterviewsTable> {
  $$InterviewsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get company => $composableBuilder(
    column: $table.company,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jobTitle => $composableBuilder(
    column: $table.jobTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<JobType, JobType, String> get jobType =>
      $composableBuilder(
        column: $table.jobType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String> get appliedOn =>
      $composableBuilder(
        column: $table.appliedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<InterviewStatus, InterviewStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get recruiterContact => $composableBuilder(
    column: $table.recruiterContact,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preparationNotes => $composableBuilder(
    column: $table.preparationNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get followUpOn => $composableBuilder(
    column: $table.followUpOn,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> interviewRoundsRefs(
    Expression<bool> Function($$InterviewRoundsTableFilterComposer f) f,
  ) {
    final $$InterviewRoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.interviewRounds,
      getReferencedColumn: (t) => t.interviewId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewRoundsTableFilterComposer(
            $db: $db,
            $table: $db.interviewRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> interviewChecklistItemsRefs(
    Expression<bool> Function($$InterviewChecklistItemsTableFilterComposer f) f,
  ) {
    final $$InterviewChecklistItemsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.interviewChecklistItems,
          getReferencedColumn: (t) => t.interviewId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InterviewChecklistItemsTableFilterComposer(
                $db: $db,
                $table: $db.interviewChecklistItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> interviewStatusHistoryRefs(
    Expression<bool> Function($$InterviewStatusHistoryTableFilterComposer f) f,
  ) {
    final $$InterviewStatusHistoryTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.interviewStatusHistory,
          getReferencedColumn: (t) => t.interviewId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InterviewStatusHistoryTableFilterComposer(
                $db: $db,
                $table: $db.interviewStatusHistory,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.interviewId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.interviewId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($$RemindersTableFilterComposer f) f,
  ) {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.interviewId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InterviewsTableOrderingComposer
    extends Composer<_$AppDatabase, $InterviewsTable> {
  $$InterviewsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get company => $composableBuilder(
    column: $table.company,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jobTitle => $composableBuilder(
    column: $table.jobTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jobType => $composableBuilder(
    column: $table.jobType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appliedOn => $composableBuilder(
    column: $table.appliedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recruiterContact => $composableBuilder(
    column: $table.recruiterContact,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preparationNotes => $composableBuilder(
    column: $table.preparationNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get followUpOn => $composableBuilder(
    column: $table.followUpOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InterviewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InterviewsTable> {
  $$InterviewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get company =>
      $composableBuilder(column: $table.company, builder: (column) => column);

  GeneratedColumn<String> get jobTitle =>
      $composableBuilder(column: $table.jobTitle, builder: (column) => column);

  GeneratedColumnWithTypeConverter<JobType, String> get jobType =>
      $composableBuilder(column: $table.jobType, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate?, String> get appliedOn =>
      $composableBuilder(column: $table.appliedOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<InterviewStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get recruiterContact => $composableBuilder(
    column: $table.recruiterContact,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preparationNotes => $composableBuilder(
    column: $table.preparationNotes,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get followUpOn =>
      $composableBuilder(
        column: $table.followUpOn,
        builder: (column) => column,
      );

  Expression<T> interviewRoundsRefs<T extends Object>(
    Expression<T> Function($$InterviewRoundsTableAnnotationComposer a) f,
  ) {
    final $$InterviewRoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.interviewRounds,
      getReferencedColumn: (t) => t.interviewId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewRoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.interviewRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> interviewChecklistItemsRefs<T extends Object>(
    Expression<T> Function($$InterviewChecklistItemsTableAnnotationComposer a)
    f,
  ) {
    final $$InterviewChecklistItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.interviewChecklistItems,
          getReferencedColumn: (t) => t.interviewId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InterviewChecklistItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.interviewChecklistItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> interviewStatusHistoryRefs<T extends Object>(
    Expression<T> Function($$InterviewStatusHistoryTableAnnotationComposer a) f,
  ) {
    final $$InterviewStatusHistoryTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.interviewStatusHistory,
          getReferencedColumn: (t) => t.interviewId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InterviewStatusHistoryTableAnnotationComposer(
                $db: $db,
                $table: $db.interviewStatusHistory,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.interviewId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.interviewId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($$RemindersTableAnnotationComposer a) f,
  ) {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.interviewId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InterviewsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InterviewsTable,
          Interview,
          $$InterviewsTableFilterComposer,
          $$InterviewsTableOrderingComposer,
          $$InterviewsTableAnnotationComposer,
          $$InterviewsTableCreateCompanionBuilder,
          $$InterviewsTableUpdateCompanionBuilder,
          (Interview, $$InterviewsTableReferences),
          Interview,
          PrefetchHooks Function({
            bool interviewRoundsRefs,
            bool interviewChecklistItemsRefs,
            bool interviewStatusHistoryRefs,
            bool notesRefs,
            bool attachmentsRefs,
            bool remindersRefs,
          })
        > {
  $$InterviewsTableTableManager(_$AppDatabase db, $InterviewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InterviewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InterviewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InterviewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> company = const Value.absent(),
                Value<String> jobTitle = const Value.absent(),
                Value<JobType> jobType = const Value.absent(),
                Value<LocalDate?> appliedOn = const Value.absent(),
                Value<InterviewStatus> status = const Value.absent(),
                Value<String?> recruiterContact = const Value.absent(),
                Value<String?> preparationNotes = const Value.absent(),
                Value<LocalDate?> followUpOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InterviewsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                company: company,
                jobTitle: jobTitle,
                jobType: jobType,
                appliedOn: appliedOn,
                status: status,
                recruiterContact: recruiterContact,
                preparationNotes: preparationNotes,
                followUpOn: followUpOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String company,
                required String jobTitle,
                required JobType jobType,
                Value<LocalDate?> appliedOn = const Value.absent(),
                required InterviewStatus status,
                Value<String?> recruiterContact = const Value.absent(),
                Value<String?> preparationNotes = const Value.absent(),
                Value<LocalDate?> followUpOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InterviewsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                company: company,
                jobTitle: jobTitle,
                jobType: jobType,
                appliedOn: appliedOn,
                status: status,
                recruiterContact: recruiterContact,
                preparationNotes: preparationNotes,
                followUpOn: followUpOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InterviewsTable, Interview>(table),
                  $$InterviewsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                interviewRoundsRefs = false,
                interviewChecklistItemsRefs = false,
                interviewStatusHistoryRefs = false,
                notesRefs = false,
                attachmentsRefs = false,
                remindersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (interviewRoundsRefs) db.interviewRounds,
                    if (interviewChecklistItemsRefs) db.interviewChecklistItems,
                    if (interviewStatusHistoryRefs) db.interviewStatusHistory,
                    if (notesRefs) db.notes,
                    if (attachmentsRefs) db.attachments,
                    if (remindersRefs) db.reminders,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (interviewRoundsRefs)
                        await $_getPrefetchedDataByColumns<
                          Interview,
                          $InterviewsTable,
                          InterviewRound,
                          $InterviewRoundsTable
                        >(
                          currentTable: table,
                          referencedTable: $$InterviewsTableReferences
                              ._interviewRoundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InterviewsTableReferences(
                                db,
                                table,
                                p0,
                              ).interviewRoundsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'interview_id',
                          typedResults: items,
                        ),
                      if (interviewChecklistItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Interview,
                          $InterviewsTable,
                          ChecklistItem,
                          $InterviewChecklistItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$InterviewsTableReferences
                              ._interviewChecklistItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InterviewsTableReferences(
                                db,
                                table,
                                p0,
                              ).interviewChecklistItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'interview_id',
                          typedResults: items,
                        ),
                      if (interviewStatusHistoryRefs)
                        await $_getPrefetchedDataByColumns<
                          Interview,
                          $InterviewsTable,
                          InterviewStatusChange,
                          $InterviewStatusHistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$InterviewsTableReferences
                              ._interviewStatusHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InterviewsTableReferences(
                                db,
                                table,
                                p0,
                              ).interviewStatusHistoryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'interview_id',
                          typedResults: items,
                        ),
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          Interview,
                          $InterviewsTable,
                          Note,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$InterviewsTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InterviewsTableReferences(
                                db,
                                table,
                                p0,
                              ).notesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'interview_id',
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Interview,
                          $InterviewsTable,
                          Attachment,
                          $AttachmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$InterviewsTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InterviewsTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'interview_id',
                          typedResults: items,
                        ),
                      if (remindersRefs)
                        await $_getPrefetchedDataByColumns<
                          Interview,
                          $InterviewsTable,
                          Reminder,
                          $RemindersTable
                        >(
                          currentTable: table,
                          referencedTable: $$InterviewsTableReferences
                              ._remindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InterviewsTableReferences(
                                db,
                                table,
                                p0,
                              ).remindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'interview_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$InterviewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InterviewsTable,
      Interview,
      $$InterviewsTableFilterComposer,
      $$InterviewsTableOrderingComposer,
      $$InterviewsTableAnnotationComposer,
      $$InterviewsTableCreateCompanionBuilder,
      $$InterviewsTableUpdateCompanionBuilder,
      (Interview, $$InterviewsTableReferences),
      Interview,
      PrefetchHooks Function({
        bool interviewRoundsRefs,
        bool interviewChecklistItemsRefs,
        bool interviewStatusHistoryRefs,
        bool notesRefs,
        bool attachmentsRefs,
        bool remindersRefs,
      })
    >;
typedef $$InterviewRoundsTableCreateCompanionBuilder =
    InterviewRoundsCompanion Function({
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      required String interviewId,
      required String title,
      required RoundKind kind,
      required LocalDate date,
      Value<LocalTime?> time,
      required InterviewMode mode,
      Value<String?> meetingUrl,
      Value<String?> venue,
      required RoundState state,
      required RoundOutcome outcome,
      Value<int> rowid,
    });
typedef $$InterviewRoundsTableUpdateCompanionBuilder =
    InterviewRoundsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> interviewId,
      Value<String> title,
      Value<RoundKind> kind,
      Value<LocalDate> date,
      Value<LocalTime?> time,
      Value<InterviewMode> mode,
      Value<String?> meetingUrl,
      Value<String?> venue,
      Value<RoundState> state,
      Value<RoundOutcome> outcome,
      Value<int> rowid,
    });

final class $$InterviewRoundsTableReferences
    extends
        BaseReferences<_$AppDatabase, $InterviewRoundsTable, InterviewRound> {
  $$InterviewRoundsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InterviewsTable _interviewIdTable(_$AppDatabase db) => db.interviews
      .createAlias('interview_rounds__interview_id__interviews__id');

  $$InterviewsTableProcessedTableManager get interviewId {
    final $_column = $_itemColumn<String>('interview_id')!;

    final manager = $$InterviewsTableTableManager(
      $_db,
      $_db.interviews,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_interviewIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$NotesTable, List<Note>> _notesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'interview_rounds__id__notes__round_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.roundId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RemindersTable, List<Reminder>>
  _remindersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'interview_rounds__id__reminders__round_id',
  );

  $$RemindersTableProcessedTableManager get remindersRefs {
    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.roundId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InterviewRoundsTableFilterComposer
    extends Composer<_$AppDatabase, $InterviewRoundsTable> {
  $$InterviewRoundsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RoundKind, RoundKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalTime?, LocalTime, String> get time =>
      $composableBuilder(
        column: $table.time,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<InterviewMode, InterviewMode, String>
  get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get meetingUrl => $composableBuilder(
    column: $table.meetingUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RoundState, RoundState, String> get state =>
      $composableBuilder(
        column: $table.state,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RoundOutcome, RoundOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$InterviewsTableFilterComposer get interviewId {
    final $$InterviewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableFilterComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.roundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($$RemindersTableFilterComposer f) f,
  ) {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.roundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InterviewRoundsTableOrderingComposer
    extends Composer<_$AppDatabase, $InterviewRoundsTable> {
  $$InterviewRoundsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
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

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meetingUrl => $composableBuilder(
    column: $table.meetingUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  $$InterviewsTableOrderingComposer get interviewId {
    final $$InterviewsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableOrderingComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InterviewRoundsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InterviewRoundsTable> {
  $$InterviewRoundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RoundKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalTime?, String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumnWithTypeConverter<InterviewMode, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get meetingUrl => $composableBuilder(
    column: $table.meetingUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get venue =>
      $composableBuilder(column: $table.venue, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RoundState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RoundOutcome, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  $$InterviewsTableAnnotationComposer get interviewId {
    final $$InterviewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableAnnotationComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.roundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($$RemindersTableAnnotationComposer a) f,
  ) {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.roundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InterviewRoundsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InterviewRoundsTable,
          InterviewRound,
          $$InterviewRoundsTableFilterComposer,
          $$InterviewRoundsTableOrderingComposer,
          $$InterviewRoundsTableAnnotationComposer,
          $$InterviewRoundsTableCreateCompanionBuilder,
          $$InterviewRoundsTableUpdateCompanionBuilder,
          (InterviewRound, $$InterviewRoundsTableReferences),
          InterviewRound,
          PrefetchHooks Function({
            bool interviewId,
            bool notesRefs,
            bool remindersRefs,
          })
        > {
  $$InterviewRoundsTableTableManager(
    _$AppDatabase db,
    $InterviewRoundsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InterviewRoundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InterviewRoundsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InterviewRoundsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> interviewId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<RoundKind> kind = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<LocalTime?> time = const Value.absent(),
                Value<InterviewMode> mode = const Value.absent(),
                Value<String?> meetingUrl = const Value.absent(),
                Value<String?> venue = const Value.absent(),
                Value<RoundState> state = const Value.absent(),
                Value<RoundOutcome> outcome = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InterviewRoundsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                interviewId: interviewId,
                title: title,
                kind: kind,
                date: date,
                time: time,
                mode: mode,
                meetingUrl: meetingUrl,
                venue: venue,
                state: state,
                outcome: outcome,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String interviewId,
                required String title,
                required RoundKind kind,
                required LocalDate date,
                Value<LocalTime?> time = const Value.absent(),
                required InterviewMode mode,
                Value<String?> meetingUrl = const Value.absent(),
                Value<String?> venue = const Value.absent(),
                required RoundState state,
                required RoundOutcome outcome,
                Value<int> rowid = const Value.absent(),
              }) => InterviewRoundsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                interviewId: interviewId,
                title: title,
                kind: kind,
                date: date,
                time: time,
                mode: mode,
                meetingUrl: meetingUrl,
                venue: venue,
                state: state,
                outcome: outcome,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InterviewRoundsTable, InterviewRound>(table),
                  $$InterviewRoundsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                interviewId = false,
                notesRefs = false,
                remindersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (notesRefs) db.notes,
                    if (remindersRefs) db.reminders,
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
                        if (interviewId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.interviewId,
                            referencedTable: $$InterviewRoundsTableReferences
                                ._interviewIdTable(db),
                            referencedColumn: $$InterviewRoundsTableReferences
                                ._interviewIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          InterviewRound,
                          $InterviewRoundsTable,
                          Note,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$InterviewRoundsTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InterviewRoundsTableReferences(
                                db,
                                table,
                                p0,
                              ).notesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'round_id',
                          typedResults: items,
                        ),
                      if (remindersRefs)
                        await $_getPrefetchedDataByColumns<
                          InterviewRound,
                          $InterviewRoundsTable,
                          Reminder,
                          $RemindersTable
                        >(
                          currentTable: table,
                          referencedTable: $$InterviewRoundsTableReferences
                              ._remindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InterviewRoundsTableReferences(
                                db,
                                table,
                                p0,
                              ).remindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'round_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$InterviewRoundsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InterviewRoundsTable,
      InterviewRound,
      $$InterviewRoundsTableFilterComposer,
      $$InterviewRoundsTableOrderingComposer,
      $$InterviewRoundsTableAnnotationComposer,
      $$InterviewRoundsTableCreateCompanionBuilder,
      $$InterviewRoundsTableUpdateCompanionBuilder,
      (InterviewRound, $$InterviewRoundsTableReferences),
      InterviewRound,
      PrefetchHooks Function({
        bool interviewId,
        bool notesRefs,
        bool remindersRefs,
      })
    >;
typedef $$InterviewChecklistItemsTableCreateCompanionBuilder =
    InterviewChecklistItemsCompanion Function({
      required String id,
      required String interviewId,
      required ChecklistKind kind,
      required String label,
      required bool isDone,
      required int position,
      Value<int> rowid,
    });
typedef $$InterviewChecklistItemsTableUpdateCompanionBuilder =
    InterviewChecklistItemsCompanion Function({
      Value<String> id,
      Value<String> interviewId,
      Value<ChecklistKind> kind,
      Value<String> label,
      Value<bool> isDone,
      Value<int> position,
      Value<int> rowid,
    });

final class $$InterviewChecklistItemsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InterviewChecklistItemsTable,
          ChecklistItem
        > {
  $$InterviewChecklistItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InterviewsTable _interviewIdTable(_$AppDatabase db) => db.interviews
      .createAlias('interview_checklist_items__interview_id__interviews__id');

  $$InterviewsTableProcessedTableManager get interviewId {
    final $_column = $_itemColumn<String>('interview_id')!;

    final manager = $$InterviewsTableTableManager(
      $_db,
      $_db.interviews,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_interviewIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InterviewChecklistItemsTableFilterComposer
    extends Composer<_$AppDatabase, $InterviewChecklistItemsTable> {
  $$InterviewChecklistItemsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ChecklistKind, ChecklistKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDone => $composableBuilder(
    column: $table.isDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$InterviewsTableFilterComposer get interviewId {
    final $$InterviewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableFilterComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InterviewChecklistItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $InterviewChecklistItemsTable> {
  $$InterviewChecklistItemsTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDone => $composableBuilder(
    column: $table.isDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$InterviewsTableOrderingComposer get interviewId {
    final $$InterviewsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableOrderingComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InterviewChecklistItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InterviewChecklistItemsTable> {
  $$InterviewChecklistItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ChecklistKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<bool> get isDone =>
      $composableBuilder(column: $table.isDone, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$InterviewsTableAnnotationComposer get interviewId {
    final $$InterviewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableAnnotationComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InterviewChecklistItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InterviewChecklistItemsTable,
          ChecklistItem,
          $$InterviewChecklistItemsTableFilterComposer,
          $$InterviewChecklistItemsTableOrderingComposer,
          $$InterviewChecklistItemsTableAnnotationComposer,
          $$InterviewChecklistItemsTableCreateCompanionBuilder,
          $$InterviewChecklistItemsTableUpdateCompanionBuilder,
          (ChecklistItem, $$InterviewChecklistItemsTableReferences),
          ChecklistItem,
          PrefetchHooks Function({bool interviewId})
        > {
  $$InterviewChecklistItemsTableTableManager(
    _$AppDatabase db,
    $InterviewChecklistItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InterviewChecklistItemsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$InterviewChecklistItemsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$InterviewChecklistItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> interviewId = const Value.absent(),
                Value<ChecklistKind> kind = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<bool> isDone = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InterviewChecklistItemsCompanion(
                id: id,
                interviewId: interviewId,
                kind: kind,
                label: label,
                isDone: isDone,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String interviewId,
                required ChecklistKind kind,
                required String label,
                required bool isDone,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => InterviewChecklistItemsCompanion.insert(
                id: id,
                interviewId: interviewId,
                kind: kind,
                label: label,
                isDone: isDone,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InterviewChecklistItemsTable, ChecklistItem>(
                    table,
                  ),
                  $$InterviewChecklistItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({interviewId = false}) {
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
                    if (interviewId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.interviewId,
                        referencedTable:
                            $$InterviewChecklistItemsTableReferences
                                ._interviewIdTable(db),
                        referencedColumn:
                            $$InterviewChecklistItemsTableReferences
                                ._interviewIdTable(db)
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

typedef $$InterviewChecklistItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InterviewChecklistItemsTable,
      ChecklistItem,
      $$InterviewChecklistItemsTableFilterComposer,
      $$InterviewChecklistItemsTableOrderingComposer,
      $$InterviewChecklistItemsTableAnnotationComposer,
      $$InterviewChecklistItemsTableCreateCompanionBuilder,
      $$InterviewChecklistItemsTableUpdateCompanionBuilder,
      (ChecklistItem, $$InterviewChecklistItemsTableReferences),
      ChecklistItem,
      PrefetchHooks Function({bool interviewId})
    >;
typedef $$InterviewStatusHistoryTableCreateCompanionBuilder =
    InterviewStatusHistoryCompanion Function({
      required String id,
      required String interviewId,
      required InterviewStatus status,
      required DateTime changedAt,
      Value<int> rowid,
    });
typedef $$InterviewStatusHistoryTableUpdateCompanionBuilder =
    InterviewStatusHistoryCompanion Function({
      Value<String> id,
      Value<String> interviewId,
      Value<InterviewStatus> status,
      Value<DateTime> changedAt,
      Value<int> rowid,
    });

final class $$InterviewStatusHistoryTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InterviewStatusHistoryTable,
          InterviewStatusChange
        > {
  $$InterviewStatusHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InterviewsTable _interviewIdTable(_$AppDatabase db) => db.interviews
      .createAlias('interview_status_history__interview_id__interviews__id');

  $$InterviewsTableProcessedTableManager get interviewId {
    final $_column = $_itemColumn<String>('interview_id')!;

    final manager = $$InterviewsTableTableManager(
      $_db,
      $_db.interviews,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_interviewIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InterviewStatusHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $InterviewStatusHistoryTable> {
  $$InterviewStatusHistoryTableFilterComposer({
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

  ColumnWithTypeConverterFilters<InterviewStatus, InterviewStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get changedAt =>
      $composableBuilder(
        column: $table.changedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$InterviewsTableFilterComposer get interviewId {
    final $$InterviewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableFilterComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InterviewStatusHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $InterviewStatusHistoryTable> {
  $$InterviewStatusHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InterviewsTableOrderingComposer get interviewId {
    final $$InterviewsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableOrderingComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InterviewStatusHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $InterviewStatusHistoryTable> {
  $$InterviewStatusHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<InterviewStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);

  $$InterviewsTableAnnotationComposer get interviewId {
    final $$InterviewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableAnnotationComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InterviewStatusHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InterviewStatusHistoryTable,
          InterviewStatusChange,
          $$InterviewStatusHistoryTableFilterComposer,
          $$InterviewStatusHistoryTableOrderingComposer,
          $$InterviewStatusHistoryTableAnnotationComposer,
          $$InterviewStatusHistoryTableCreateCompanionBuilder,
          $$InterviewStatusHistoryTableUpdateCompanionBuilder,
          (InterviewStatusChange, $$InterviewStatusHistoryTableReferences),
          InterviewStatusChange,
          PrefetchHooks Function({bool interviewId})
        > {
  $$InterviewStatusHistoryTableTableManager(
    _$AppDatabase db,
    $InterviewStatusHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InterviewStatusHistoryTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$InterviewStatusHistoryTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$InterviewStatusHistoryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> interviewId = const Value.absent(),
                Value<InterviewStatus> status = const Value.absent(),
                Value<DateTime> changedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InterviewStatusHistoryCompanion(
                id: id,
                interviewId: interviewId,
                status: status,
                changedAt: changedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String interviewId,
                required InterviewStatus status,
                required DateTime changedAt,
                Value<int> rowid = const Value.absent(),
              }) => InterviewStatusHistoryCompanion.insert(
                id: id,
                interviewId: interviewId,
                status: status,
                changedAt: changedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $InterviewStatusHistoryTable,
                    InterviewStatusChange
                  >(table),
                  $$InterviewStatusHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({interviewId = false}) {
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
                    if (interviewId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.interviewId,
                        referencedTable: $$InterviewStatusHistoryTableReferences
                            ._interviewIdTable(db),
                        referencedColumn:
                            $$InterviewStatusHistoryTableReferences
                                ._interviewIdTable(db)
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

typedef $$InterviewStatusHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InterviewStatusHistoryTable,
      InterviewStatusChange,
      $$InterviewStatusHistoryTableFilterComposer,
      $$InterviewStatusHistoryTableOrderingComposer,
      $$InterviewStatusHistoryTableAnnotationComposer,
      $$InterviewStatusHistoryTableCreateCompanionBuilder,
      $$InterviewStatusHistoryTableUpdateCompanionBuilder,
      (InterviewStatusChange, $$InterviewStatusHistoryTableReferences),
      InterviewStatusChange,
      PrefetchHooks Function({bool interviewId})
    >;
typedef $$EventsTableCreateCompanionBuilder = EventsCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String name,
  required EventCategory category,
  Value<String?> personOrOrganizer,
  required LocalDate date,
  Value<LocalTime?> startTime,
  Value<LocalTime?> endTime,
  Value<String?> location,
  Value<String?> description,
  required Recurrence recurrence,
  required int recurrenceInterval,
  required int recurrenceWeekdays,
  Value<LocalDate?> recurrenceUntil,
  required LeapDayRule leapDayRule,
  Value<String?> link,
  Value<int> rowid,
});
typedef $$EventsTableUpdateCompanionBuilder = EventsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> name,
  Value<EventCategory> category,
  Value<String?> personOrOrganizer,
  Value<LocalDate> date,
  Value<LocalTime?> startTime,
  Value<LocalTime?> endTime,
  Value<String?> location,
  Value<String?> description,
  Value<Recurrence> recurrence,
  Value<int> recurrenceInterval,
  Value<int> recurrenceWeekdays,
  Value<LocalDate?> recurrenceUntil,
  Value<LeapDayRule> leapDayRule,
  Value<String?> link,
  Value<int> rowid,
});

final class $$EventsTableReferences
    extends BaseReferences<_$AppDatabase, $EventsTable, Event> {
  $$EventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$NotesTable, List<Note>> _notesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'events__id__notes__event_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: 'events__id__attachments__event_id',
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RemindersTable, List<Reminder>>
  _remindersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'events__id__reminders__event_id',
  );

  $$RemindersTableProcessedTableManager get remindersRefs {
    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EventsTableFilterComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EventCategory, EventCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get personOrOrganizer => $composableBuilder(
    column: $table.personOrOrganizer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalTime?, LocalTime, String> get startTime =>
      $composableBuilder(
        column: $table.startTime,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalTime?, LocalTime, String> get endTime =>
      $composableBuilder(
        column: $table.endTime,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Recurrence, Recurrence, String>
  get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get recurrenceInterval => $composableBuilder(
    column: $table.recurrenceInterval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recurrenceWeekdays => $composableBuilder(
    column: $table.recurrenceWeekdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get recurrenceUntil => $composableBuilder(
    column: $table.recurrenceUntil,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<LeapDayRule, LeapDayRule, String>
  get leapDayRule => $composableBuilder(
    column: $table.leapDayRule,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($$RemindersTableFilterComposer f) f,
  ) {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EventsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personOrOrganizer => $composableBuilder(
    column: $table.personOrOrganizer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recurrenceInterval => $composableBuilder(
    column: $table.recurrenceInterval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recurrenceWeekdays => $composableBuilder(
    column: $table.recurrenceWeekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrenceUntil => $composableBuilder(
    column: $table.recurrenceUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get leapDayRule => $composableBuilder(
    column: $table.leapDayRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EventCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get personOrOrganizer => $composableBuilder(
    column: $table.personOrOrganizer,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalTime?, String> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalTime?, String> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Recurrence, String> get recurrence =>
      $composableBuilder(
        column: $table.recurrence,
        builder: (column) => column,
      );

  GeneratedColumn<int> get recurrenceInterval => $composableBuilder(
    column: $table.recurrenceInterval,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recurrenceWeekdays => $composableBuilder(
    column: $table.recurrenceWeekdays,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get recurrenceUntil =>
      $composableBuilder(
        column: $table.recurrenceUntil,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<LeapDayRule, String> get leapDayRule =>
      $composableBuilder(
        column: $table.leapDayRule,
        builder: (column) => column,
      );

  GeneratedColumn<String> get link =>
      $composableBuilder(column: $table.link, builder: (column) => column);

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($$RemindersTableAnnotationComposer a) f,
  ) {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventsTable,
          Event,
          $$EventsTableFilterComposer,
          $$EventsTableOrderingComposer,
          $$EventsTableAnnotationComposer,
          $$EventsTableCreateCompanionBuilder,
          $$EventsTableUpdateCompanionBuilder,
          (Event, $$EventsTableReferences),
          Event,
          PrefetchHooks Function({
            bool notesRefs,
            bool attachmentsRefs,
            bool remindersRefs,
          })
        > {
  $$EventsTableTableManager(_$AppDatabase db, $EventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<EventCategory> category = const Value.absent(),
                Value<String?> personOrOrganizer = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<LocalTime?> startTime = const Value.absent(),
                Value<LocalTime?> endTime = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<Recurrence> recurrence = const Value.absent(),
                Value<int> recurrenceInterval = const Value.absent(),
                Value<int> recurrenceWeekdays = const Value.absent(),
                Value<LocalDate?> recurrenceUntil = const Value.absent(),
                Value<LeapDayRule> leapDayRule = const Value.absent(),
                Value<String?> link = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                category: category,
                personOrOrganizer: personOrOrganizer,
                date: date,
                startTime: startTime,
                endTime: endTime,
                location: location,
                description: description,
                recurrence: recurrence,
                recurrenceInterval: recurrenceInterval,
                recurrenceWeekdays: recurrenceWeekdays,
                recurrenceUntil: recurrenceUntil,
                leapDayRule: leapDayRule,
                link: link,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String name,
                required EventCategory category,
                Value<String?> personOrOrganizer = const Value.absent(),
                required LocalDate date,
                Value<LocalTime?> startTime = const Value.absent(),
                Value<LocalTime?> endTime = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> description = const Value.absent(),
                required Recurrence recurrence,
                required int recurrenceInterval,
                required int recurrenceWeekdays,
                Value<LocalDate?> recurrenceUntil = const Value.absent(),
                required LeapDayRule leapDayRule,
                Value<String?> link = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                category: category,
                personOrOrganizer: personOrOrganizer,
                date: date,
                startTime: startTime,
                endTime: endTime,
                location: location,
                description: description,
                recurrence: recurrence,
                recurrenceInterval: recurrenceInterval,
                recurrenceWeekdays: recurrenceWeekdays,
                recurrenceUntil: recurrenceUntil,
                leapDayRule: leapDayRule,
                link: link,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventsTable, Event>(table),
                  $$EventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                notesRefs = false,
                attachmentsRefs = false,
                remindersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (notesRefs) db.notes,
                    if (attachmentsRefs) db.attachments,
                    if (remindersRefs) db.reminders,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          Event,
                          $EventsTable,
                          Note,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$EventsTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EventsTableReferences(db, table, p0).notesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Event,
                          $EventsTable,
                          Attachment,
                          $AttachmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$EventsTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EventsTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                      if (remindersRefs)
                        await $_getPrefetchedDataByColumns<
                          Event,
                          $EventsTable,
                          Reminder,
                          $RemindersTable
                        >(
                          currentTable: table,
                          referencedTable: $$EventsTableReferences
                              ._remindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EventsTableReferences(
                                db,
                                table,
                                p0,
                              ).remindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventsTable,
      Event,
      $$EventsTableFilterComposer,
      $$EventsTableOrderingComposer,
      $$EventsTableAnnotationComposer,
      $$EventsTableCreateCompanionBuilder,
      $$EventsTableUpdateCompanionBuilder,
      (Event, $$EventsTableReferences),
      Event,
      PrefetchHooks Function({
        bool notesRefs,
        bool attachmentsRefs,
        bool remindersRefs,
      })
    >;
typedef $$DeadlinesTableCreateCompanionBuilder = DeadlinesCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String title,
  Value<String?> description,
  required DeadlineCategory category,
  required LocalDate date,
  Value<LocalTime?> time,
  required Priority priority,
  required DeadlineStatus status,
  Value<DateTime?> completedAt,
  Value<String?> link,
  Value<int> rowid,
});
typedef $$DeadlinesTableUpdateCompanionBuilder = DeadlinesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> title,
  Value<String?> description,
  Value<DeadlineCategory> category,
  Value<LocalDate> date,
  Value<LocalTime?> time,
  Value<Priority> priority,
  Value<DeadlineStatus> status,
  Value<DateTime?> completedAt,
  Value<String?> link,
  Value<int> rowid,
});

final class $$DeadlinesTableReferences
    extends BaseReferences<_$AppDatabase, $DeadlinesTable, Deadline> {
  $$DeadlinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$NotesTable, List<Note>> _notesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'deadlines__id__notes__deadline_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.deadlineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: 'deadlines__id__attachments__deadline_id',
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.deadlineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RemindersTable, List<Reminder>>
  _remindersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'deadlines__id__reminders__deadline_id',
  );

  $$RemindersTableProcessedTableManager get remindersRefs {
    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.deadlineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DeadlinesTableFilterComposer
    extends Composer<_$AppDatabase, $DeadlinesTable> {
  $$DeadlinesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DeadlineCategory, DeadlineCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalTime?, LocalTime, String> get time =>
      $composableBuilder(
        column: $table.time,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Priority, Priority, String> get priority =>
      $composableBuilder(
        column: $table.priority,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DeadlineStatus, DeadlineStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get completedAt =>
      $composableBuilder(
        column: $table.completedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.deadlineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.deadlineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($$RemindersTableFilterComposer f) f,
  ) {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.deadlineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DeadlinesTableOrderingComposer
    extends Composer<_$AppDatabase, $DeadlinesTable> {
  $$DeadlinesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeadlinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeadlinesTable> {
  $$DeadlinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DeadlineCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalTime?, String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Priority, String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DeadlineStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get completedAt =>
      $composableBuilder(
        column: $table.completedAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get link =>
      $composableBuilder(column: $table.link, builder: (column) => column);

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.deadlineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.deadlineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($$RemindersTableAnnotationComposer a) f,
  ) {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.deadlineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DeadlinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeadlinesTable,
          Deadline,
          $$DeadlinesTableFilterComposer,
          $$DeadlinesTableOrderingComposer,
          $$DeadlinesTableAnnotationComposer,
          $$DeadlinesTableCreateCompanionBuilder,
          $$DeadlinesTableUpdateCompanionBuilder,
          (Deadline, $$DeadlinesTableReferences),
          Deadline,
          PrefetchHooks Function({
            bool notesRefs,
            bool attachmentsRefs,
            bool remindersRefs,
          })
        > {
  $$DeadlinesTableTableManager(_$AppDatabase db, $DeadlinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeadlinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeadlinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeadlinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DeadlineCategory> category = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<LocalTime?> time = const Value.absent(),
                Value<Priority> priority = const Value.absent(),
                Value<DeadlineStatus> status = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> link = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeadlinesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                title: title,
                description: description,
                category: category,
                date: date,
                time: time,
                priority: priority,
                status: status,
                completedAt: completedAt,
                link: link,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String title,
                Value<String?> description = const Value.absent(),
                required DeadlineCategory category,
                required LocalDate date,
                Value<LocalTime?> time = const Value.absent(),
                required Priority priority,
                required DeadlineStatus status,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> link = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeadlinesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                title: title,
                description: description,
                category: category,
                date: date,
                time: time,
                priority: priority,
                status: status,
                completedAt: completedAt,
                link: link,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeadlinesTable, Deadline>(table),
                  $$DeadlinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                notesRefs = false,
                attachmentsRefs = false,
                remindersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (notesRefs) db.notes,
                    if (attachmentsRefs) db.attachments,
                    if (remindersRefs) db.reminders,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          Deadline,
                          $DeadlinesTable,
                          Note,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DeadlinesTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DeadlinesTableReferences(
                                db,
                                table,
                                p0,
                              ).notesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deadline_id',
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Deadline,
                          $DeadlinesTable,
                          Attachment,
                          $AttachmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DeadlinesTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DeadlinesTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deadline_id',
                          typedResults: items,
                        ),
                      if (remindersRefs)
                        await $_getPrefetchedDataByColumns<
                          Deadline,
                          $DeadlinesTable,
                          Reminder,
                          $RemindersTable
                        >(
                          currentTable: table,
                          referencedTable: $$DeadlinesTableReferences
                              ._remindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DeadlinesTableReferences(
                                db,
                                table,
                                p0,
                              ).remindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deadline_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DeadlinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeadlinesTable,
      Deadline,
      $$DeadlinesTableFilterComposer,
      $$DeadlinesTableOrderingComposer,
      $$DeadlinesTableAnnotationComposer,
      $$DeadlinesTableCreateCompanionBuilder,
      $$DeadlinesTableUpdateCompanionBuilder,
      (Deadline, $$DeadlinesTableReferences),
      Deadline,
      PrefetchHooks Function({
        bool notesRefs,
        bool attachmentsRefs,
        bool remindersRefs,
      })
    >;
typedef $$NotesTableCreateCompanionBuilder = NotesCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<String?> opportunityId,
  Value<String?> milestoneId,
  Value<String?> interviewId,
  Value<String?> roundId,
  Value<String?> eventId,
  Value<String?> deadlineId,
  required String body,
  Value<int> rowid,
});
typedef $$NotesTableUpdateCompanionBuilder = NotesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String?> opportunityId,
  Value<String?> milestoneId,
  Value<String?> interviewId,
  Value<String?> roundId,
  Value<String?> eventId,
  Value<String?> deadlineId,
  Value<String> body,
  Value<int> rowid,
});

final class $$NotesTableReferences
    extends BaseReferences<_$AppDatabase, $NotesTable, Note> {
  $$NotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OpportunitiesTable _opportunityIdTable(_$AppDatabase db) =>
      db.opportunities.createAlias('notes__opportunity_id__opportunities__id');

  $$OpportunitiesTableProcessedTableManager? get opportunityId {
    final $_column = $_itemColumn<String>('opportunity_id');
    if ($_column == null) return null;
    final manager = $$OpportunitiesTableTableManager(
      $_db,
      $_db.opportunities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_opportunityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MilestonesTable _milestoneIdTable(_$AppDatabase db) =>
      db.milestones.createAlias('notes__milestone_id__milestones__id');

  $$MilestonesTableProcessedTableManager? get milestoneId {
    final $_column = $_itemColumn<String>('milestone_id');
    if ($_column == null) return null;
    final manager = $$MilestonesTableTableManager(
      $_db,
      $_db.milestones,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_milestoneIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InterviewsTable _interviewIdTable(_$AppDatabase db) =>
      db.interviews.createAlias('notes__interview_id__interviews__id');

  $$InterviewsTableProcessedTableManager? get interviewId {
    final $_column = $_itemColumn<String>('interview_id');
    if ($_column == null) return null;
    final manager = $$InterviewsTableTableManager(
      $_db,
      $_db.interviews,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_interviewIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InterviewRoundsTable _roundIdTable(_$AppDatabase db) =>
      db.interviewRounds.createAlias('notes__round_id__interview_rounds__id');

  $$InterviewRoundsTableProcessedTableManager? get roundId {
    final $_column = $_itemColumn<String>('round_id');
    if ($_column == null) return null;
    final manager = $$InterviewRoundsTableTableManager(
      $_db,
      $_db.interviewRounds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_roundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EventsTable _eventIdTable(_$AppDatabase db) =>
      db.events.createAlias('notes__event_id__events__id');

  $$EventsTableProcessedTableManager? get eventId {
    final $_column = $_itemColumn<String>('event_id');
    if ($_column == null) return null;
    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DeadlinesTable _deadlineIdTable(_$AppDatabase db) =>
      db.deadlines.createAlias('notes__deadline_id__deadlines__id');

  $$DeadlinesTableProcessedTableManager? get deadlineId {
    final $_column = $_itemColumn<String>('deadline_id');
    if ($_column == null) return null;
    final manager = $$DeadlinesTableTableManager(
      $_db,
      $_db.deadlines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deadlineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NotesTableFilterComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  $$OpportunitiesTableFilterComposer get opportunityId {
    final $$OpportunitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableFilterComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MilestonesTableFilterComposer get milestoneId {
    final $$MilestonesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milestoneId,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }

  $$InterviewsTableFilterComposer get interviewId {
    final $$InterviewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableFilterComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InterviewRoundsTableFilterComposer get roundId {
    final $$InterviewRoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roundId,
      referencedTable: $db.interviewRounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewRoundsTableFilterComposer(
            $db: $db,
            $table: $db.interviewRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventsTableFilterComposer get eventId {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeadlinesTableFilterComposer get deadlineId {
    final $$DeadlinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deadlineId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableFilterComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  $$OpportunitiesTableOrderingComposer get opportunityId {
    final $$OpportunitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableOrderingComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MilestonesTableOrderingComposer get milestoneId {
    final $$MilestonesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milestoneId,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilestonesTableOrderingComposer(
            $db: $db,
            $table: $db.milestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InterviewsTableOrderingComposer get interviewId {
    final $$InterviewsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableOrderingComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InterviewRoundsTableOrderingComposer get roundId {
    final $$InterviewRoundsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roundId,
      referencedTable: $db.interviewRounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewRoundsTableOrderingComposer(
            $db: $db,
            $table: $db.interviewRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventsTableOrderingComposer get eventId {
    final $$EventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableOrderingComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeadlinesTableOrderingComposer get deadlineId {
    final $$DeadlinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deadlineId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableOrderingComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  $$OpportunitiesTableAnnotationComposer get opportunityId {
    final $$OpportunitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MilestonesTableAnnotationComposer get milestoneId {
    final $$MilestonesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milestoneId,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }

  $$InterviewsTableAnnotationComposer get interviewId {
    final $$InterviewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableAnnotationComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InterviewRoundsTableAnnotationComposer get roundId {
    final $$InterviewRoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roundId,
      referencedTable: $db.interviewRounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewRoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.interviewRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventsTableAnnotationComposer get eventId {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeadlinesTableAnnotationComposer get deadlineId {
    final $$DeadlinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deadlineId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableAnnotationComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTable,
          Note,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (Note, $$NotesTableReferences),
          Note,
          PrefetchHooks Function({
            bool opportunityId,
            bool milestoneId,
            bool interviewId,
            bool roundId,
            bool eventId,
            bool deadlineId,
          })
        > {
  $$NotesTableTableManager(_$AppDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> opportunityId = const Value.absent(),
                Value<String?> milestoneId = const Value.absent(),
                Value<String?> interviewId = const Value.absent(),
                Value<String?> roundId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<String?> deadlineId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                opportunityId: opportunityId,
                milestoneId: milestoneId,
                interviewId: interviewId,
                roundId: roundId,
                eventId: eventId,
                deadlineId: deadlineId,
                body: body,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String?> opportunityId = const Value.absent(),
                Value<String?> milestoneId = const Value.absent(),
                Value<String?> interviewId = const Value.absent(),
                Value<String?> roundId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<String?> deadlineId = const Value.absent(),
                required String body,
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                opportunityId: opportunityId,
                milestoneId: milestoneId,
                interviewId: interviewId,
                roundId: roundId,
                eventId: eventId,
                deadlineId: deadlineId,
                body: body,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTable, Note>(table),
                  $$NotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                opportunityId = false,
                milestoneId = false,
                interviewId = false,
                roundId = false,
                eventId = false,
                deadlineId = false,
              }) {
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
                        if (opportunityId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.opportunityId,
                            referencedTable: $$NotesTableReferences
                                ._opportunityIdTable(db),
                            referencedColumn: $$NotesTableReferences
                                ._opportunityIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (milestoneId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.milestoneId,
                            referencedTable: $$NotesTableReferences
                                ._milestoneIdTable(db),
                            referencedColumn: $$NotesTableReferences
                                ._milestoneIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (interviewId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.interviewId,
                            referencedTable: $$NotesTableReferences
                                ._interviewIdTable(db),
                            referencedColumn: $$NotesTableReferences
                                ._interviewIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (roundId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.roundId,
                            referencedTable: $$NotesTableReferences
                                ._roundIdTable(db),
                            referencedColumn: $$NotesTableReferences
                                ._roundIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (eventId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.eventId,
                            referencedTable: $$NotesTableReferences
                                ._eventIdTable(db),
                            referencedColumn: $$NotesTableReferences
                                ._eventIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (deadlineId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.deadlineId,
                            referencedTable: $$NotesTableReferences
                                ._deadlineIdTable(db),
                            referencedColumn: $$NotesTableReferences
                                ._deadlineIdTable(db)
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

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTable,
      Note,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (Note, $$NotesTableReferences),
      Note,
      PrefetchHooks Function({
        bool opportunityId,
        bool milestoneId,
        bool interviewId,
        bool roundId,
        bool eventId,
        bool deadlineId,
      })
    >;
typedef $$AttachmentsTableCreateCompanionBuilder =
    AttachmentsCompanion Function({
      required String id,
      Value<String?> opportunityId,
      Value<String?> interviewId,
      Value<String?> eventId,
      Value<String?> deadlineId,
      required String fileName,
      required String storedName,
      required int sizeBytes,
      required String sha256,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$AttachmentsTableUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> id,
      Value<String?> opportunityId,
      Value<String?> interviewId,
      Value<String?> eventId,
      Value<String?> deadlineId,
      Value<String> fileName,
      Value<String> storedName,
      Value<int> sizeBytes,
      Value<String> sha256,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$AttachmentsTableReferences
    extends BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment> {
  $$AttachmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OpportunitiesTable _opportunityIdTable(_$AppDatabase db) => db
      .opportunities
      .createAlias('attachments__opportunity_id__opportunities__id');

  $$OpportunitiesTableProcessedTableManager? get opportunityId {
    final $_column = $_itemColumn<String>('opportunity_id');
    if ($_column == null) return null;
    final manager = $$OpportunitiesTableTableManager(
      $_db,
      $_db.opportunities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_opportunityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InterviewsTable _interviewIdTable(_$AppDatabase db) =>
      db.interviews.createAlias('attachments__interview_id__interviews__id');

  $$InterviewsTableProcessedTableManager? get interviewId {
    final $_column = $_itemColumn<String>('interview_id');
    if ($_column == null) return null;
    final manager = $$InterviewsTableTableManager(
      $_db,
      $_db.interviews,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_interviewIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EventsTable _eventIdTable(_$AppDatabase db) =>
      db.events.createAlias('attachments__event_id__events__id');

  $$EventsTableProcessedTableManager? get eventId {
    final $_column = $_itemColumn<String>('event_id');
    if ($_column == null) return null;
    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DeadlinesTable _deadlineIdTable(_$AppDatabase db) =>
      db.deadlines.createAlias('attachments__deadline_id__deadlines__id');

  $$DeadlinesTableProcessedTableManager? get deadlineId {
    final $_column = $_itemColumn<String>('deadline_id');
    if ($_column == null) return null;
    final manager = $$DeadlinesTableTableManager(
      $_db,
      $_db.deadlines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deadlineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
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

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storedName => $composableBuilder(
    column: $table.storedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$OpportunitiesTableFilterComposer get opportunityId {
    final $$OpportunitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableFilterComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InterviewsTableFilterComposer get interviewId {
    final $$InterviewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableFilterComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventsTableFilterComposer get eventId {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeadlinesTableFilterComposer get deadlineId {
    final $$DeadlinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deadlineId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableFilterComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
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

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storedName => $composableBuilder(
    column: $table.storedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$OpportunitiesTableOrderingComposer get opportunityId {
    final $$OpportunitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableOrderingComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InterviewsTableOrderingComposer get interviewId {
    final $$InterviewsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableOrderingComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventsTableOrderingComposer get eventId {
    final $$EventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableOrderingComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeadlinesTableOrderingComposer get deadlineId {
    final $$DeadlinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deadlineId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableOrderingComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get storedName => $composableBuilder(
    column: $table.storedName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$OpportunitiesTableAnnotationComposer get opportunityId {
    final $$OpportunitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InterviewsTableAnnotationComposer get interviewId {
    final $$InterviewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableAnnotationComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventsTableAnnotationComposer get eventId {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeadlinesTableAnnotationComposer get deadlineId {
    final $$DeadlinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deadlineId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableAnnotationComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentsTable,
          Attachment,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (Attachment, $$AttachmentsTableReferences),
          Attachment,
          PrefetchHooks Function({
            bool opportunityId,
            bool interviewId,
            bool eventId,
            bool deadlineId,
          })
        > {
  $$AttachmentsTableTableManager(_$AppDatabase db, $AttachmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> opportunityId = const Value.absent(),
                Value<String?> interviewId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<String?> deadlineId = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> storedName = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                opportunityId: opportunityId,
                interviewId: interviewId,
                eventId: eventId,
                deadlineId: deadlineId,
                fileName: fileName,
                storedName: storedName,
                sizeBytes: sizeBytes,
                sha256: sha256,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> opportunityId = const Value.absent(),
                Value<String?> interviewId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<String?> deadlineId = const Value.absent(),
                required String fileName,
                required String storedName,
                required int sizeBytes,
                required String sha256,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                id: id,
                opportunityId: opportunityId,
                interviewId: interviewId,
                eventId: eventId,
                deadlineId: deadlineId,
                fileName: fileName,
                storedName: storedName,
                sizeBytes: sizeBytes,
                sha256: sha256,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttachmentsTable, Attachment>(table),
                  $$AttachmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                opportunityId = false,
                interviewId = false,
                eventId = false,
                deadlineId = false,
              }) {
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
                        if (opportunityId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.opportunityId,
                            referencedTable: $$AttachmentsTableReferences
                                ._opportunityIdTable(db),
                            referencedColumn: $$AttachmentsTableReferences
                                ._opportunityIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (interviewId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.interviewId,
                            referencedTable: $$AttachmentsTableReferences
                                ._interviewIdTable(db),
                            referencedColumn: $$AttachmentsTableReferences
                                ._interviewIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (eventId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.eventId,
                            referencedTable: $$AttachmentsTableReferences
                                ._eventIdTable(db),
                            referencedColumn: $$AttachmentsTableReferences
                                ._eventIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (deadlineId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.deadlineId,
                            referencedTable: $$AttachmentsTableReferences
                                ._deadlineIdTable(db),
                            referencedColumn: $$AttachmentsTableReferences
                                ._deadlineIdTable(db)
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

typedef $$AttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentsTable,
      Attachment,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (Attachment, $$AttachmentsTableReferences),
      Attachment,
      PrefetchHooks Function({
        bool opportunityId,
        bool interviewId,
        bool eventId,
        bool deadlineId,
      })
    >;
typedef $$RemindersTableCreateCompanionBuilder = RemindersCompanion Function({
  required String id,
  Value<String?> opportunityId,
  Value<String?> milestoneId,
  Value<String?> interviewId,
  Value<String?> roundId,
  Value<String?> eventId,
  Value<String?> deadlineId,
  required ReminderKind kind,
  Value<String?> message,
  Value<int?> amount,
  Value<LocalDate?> date,
  Value<LocalTime?> time,
  Value<int> rowid,
});
typedef $$RemindersTableUpdateCompanionBuilder = RemindersCompanion Function({
  Value<String> id,
  Value<String?> opportunityId,
  Value<String?> milestoneId,
  Value<String?> interviewId,
  Value<String?> roundId,
  Value<String?> eventId,
  Value<String?> deadlineId,
  Value<ReminderKind> kind,
  Value<String?> message,
  Value<int?> amount,
  Value<LocalDate?> date,
  Value<LocalTime?> time,
  Value<int> rowid,
});

final class $$RemindersTableReferences
    extends BaseReferences<_$AppDatabase, $RemindersTable, Reminder> {
  $$RemindersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OpportunitiesTable _opportunityIdTable(_$AppDatabase db) => db
      .opportunities
      .createAlias('reminders__opportunity_id__opportunities__id');

  $$OpportunitiesTableProcessedTableManager? get opportunityId {
    final $_column = $_itemColumn<String>('opportunity_id');
    if ($_column == null) return null;
    final manager = $$OpportunitiesTableTableManager(
      $_db,
      $_db.opportunities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_opportunityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MilestonesTable _milestoneIdTable(_$AppDatabase db) =>
      db.milestones.createAlias('reminders__milestone_id__milestones__id');

  $$MilestonesTableProcessedTableManager? get milestoneId {
    final $_column = $_itemColumn<String>('milestone_id');
    if ($_column == null) return null;
    final manager = $$MilestonesTableTableManager(
      $_db,
      $_db.milestones,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_milestoneIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InterviewsTable _interviewIdTable(_$AppDatabase db) =>
      db.interviews.createAlias('reminders__interview_id__interviews__id');

  $$InterviewsTableProcessedTableManager? get interviewId {
    final $_column = $_itemColumn<String>('interview_id');
    if ($_column == null) return null;
    final manager = $$InterviewsTableTableManager(
      $_db,
      $_db.interviews,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_interviewIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InterviewRoundsTable _roundIdTable(_$AppDatabase db) => db
      .interviewRounds
      .createAlias('reminders__round_id__interview_rounds__id');

  $$InterviewRoundsTableProcessedTableManager? get roundId {
    final $_column = $_itemColumn<String>('round_id');
    if ($_column == null) return null;
    final manager = $$InterviewRoundsTableTableManager(
      $_db,
      $_db.interviewRounds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_roundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EventsTable _eventIdTable(_$AppDatabase db) =>
      db.events.createAlias('reminders__event_id__events__id');

  $$EventsTableProcessedTableManager? get eventId {
    final $_column = $_itemColumn<String>('event_id');
    if ($_column == null) return null;
    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DeadlinesTable _deadlineIdTable(_$AppDatabase db) =>
      db.deadlines.createAlias('reminders__deadline_id__deadlines__id');

  $$DeadlinesTableProcessedTableManager? get deadlineId {
    final $_column = $_itemColumn<String>('deadline_id');
    if ($_column == null) return null;
    final manager = $$DeadlinesTableTableManager(
      $_db,
      $_db.deadlines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deadlineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RemindersTableFilterComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ReminderKind, ReminderKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalTime?, LocalTime, String> get time =>
      $composableBuilder(
        column: $table.time,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$OpportunitiesTableFilterComposer get opportunityId {
    final $$OpportunitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableFilterComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MilestonesTableFilterComposer get milestoneId {
    final $$MilestonesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milestoneId,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }

  $$InterviewsTableFilterComposer get interviewId {
    final $$InterviewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableFilterComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InterviewRoundsTableFilterComposer get roundId {
    final $$InterviewRoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roundId,
      referencedTable: $db.interviewRounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewRoundsTableFilterComposer(
            $db: $db,
            $table: $db.interviewRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventsTableFilterComposer get eventId {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeadlinesTableFilterComposer get deadlineId {
    final $$DeadlinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deadlineId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableFilterComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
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

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  $$OpportunitiesTableOrderingComposer get opportunityId {
    final $$OpportunitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableOrderingComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MilestonesTableOrderingComposer get milestoneId {
    final $$MilestonesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milestoneId,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilestonesTableOrderingComposer(
            $db: $db,
            $table: $db.milestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InterviewsTableOrderingComposer get interviewId {
    final $$InterviewsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableOrderingComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InterviewRoundsTableOrderingComposer get roundId {
    final $$InterviewRoundsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roundId,
      referencedTable: $db.interviewRounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewRoundsTableOrderingComposer(
            $db: $db,
            $table: $db.interviewRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventsTableOrderingComposer get eventId {
    final $$EventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableOrderingComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeadlinesTableOrderingComposer get deadlineId {
    final $$DeadlinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deadlineId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableOrderingComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReminderKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate?, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalTime?, String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  $$OpportunitiesTableAnnotationComposer get opportunityId {
    final $$OpportunitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.opportunityId,
      referencedTable: $db.opportunities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpportunitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.opportunities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MilestonesTableAnnotationComposer get milestoneId {
    final $$MilestonesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milestoneId,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }

  $$InterviewsTableAnnotationComposer get interviewId {
    final $$InterviewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.interviews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewsTableAnnotationComposer(
            $db: $db,
            $table: $db.interviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InterviewRoundsTableAnnotationComposer get roundId {
    final $$InterviewRoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roundId,
      referencedTable: $db.interviewRounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewRoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.interviewRounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventsTableAnnotationComposer get eventId {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeadlinesTableAnnotationComposer get deadlineId {
    final $$DeadlinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deadlineId,
      referencedTable: $db.deadlines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeadlinesTableAnnotationComposer(
            $db: $db,
            $table: $db.deadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemindersTable,
          Reminder,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (Reminder, $$RemindersTableReferences),
          Reminder,
          PrefetchHooks Function({
            bool opportunityId,
            bool milestoneId,
            bool interviewId,
            bool roundId,
            bool eventId,
            bool deadlineId,
          })
        > {
  $$RemindersTableTableManager(_$AppDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> opportunityId = const Value.absent(),
                Value<String?> milestoneId = const Value.absent(),
                Value<String?> interviewId = const Value.absent(),
                Value<String?> roundId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<String?> deadlineId = const Value.absent(),
                Value<ReminderKind> kind = const Value.absent(),
                Value<String?> message = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<LocalDate?> date = const Value.absent(),
                Value<LocalTime?> time = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion(
                id: id,
                opportunityId: opportunityId,
                milestoneId: milestoneId,
                interviewId: interviewId,
                roundId: roundId,
                eventId: eventId,
                deadlineId: deadlineId,
                kind: kind,
                message: message,
                amount: amount,
                date: date,
                time: time,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> opportunityId = const Value.absent(),
                Value<String?> milestoneId = const Value.absent(),
                Value<String?> interviewId = const Value.absent(),
                Value<String?> roundId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<String?> deadlineId = const Value.absent(),
                required ReminderKind kind,
                Value<String?> message = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<LocalDate?> date = const Value.absent(),
                Value<LocalTime?> time = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion.insert(
                id: id,
                opportunityId: opportunityId,
                milestoneId: milestoneId,
                interviewId: interviewId,
                roundId: roundId,
                eventId: eventId,
                deadlineId: deadlineId,
                kind: kind,
                message: message,
                amount: amount,
                date: date,
                time: time,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, Reminder>(table),
                  $$RemindersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                opportunityId = false,
                milestoneId = false,
                interviewId = false,
                roundId = false,
                eventId = false,
                deadlineId = false,
              }) {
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
                        if (opportunityId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.opportunityId,
                            referencedTable: $$RemindersTableReferences
                                ._opportunityIdTable(db),
                            referencedColumn: $$RemindersTableReferences
                                ._opportunityIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (milestoneId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.milestoneId,
                            referencedTable: $$RemindersTableReferences
                                ._milestoneIdTable(db),
                            referencedColumn: $$RemindersTableReferences
                                ._milestoneIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (interviewId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.interviewId,
                            referencedTable: $$RemindersTableReferences
                                ._interviewIdTable(db),
                            referencedColumn: $$RemindersTableReferences
                                ._interviewIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (roundId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.roundId,
                            referencedTable: $$RemindersTableReferences
                                ._roundIdTable(db),
                            referencedColumn: $$RemindersTableReferences
                                ._roundIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (eventId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.eventId,
                            referencedTable: $$RemindersTableReferences
                                ._eventIdTable(db),
                            referencedColumn: $$RemindersTableReferences
                                ._eventIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (deadlineId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.deadlineId,
                            referencedTable: $$RemindersTableReferences
                                ._deadlineIdTable(db),
                            referencedColumn: $$RemindersTableReferences
                                ._deadlineIdTable(db)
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

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemindersTable,
      Reminder,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (Reminder, $$RemindersTableReferences),
      Reminder,
      PrefetchHooks Function({
        bool opportunityId,
        bool milestoneId,
        bool interviewId,
        bool roundId,
        bool eventId,
        bool deadlineId,
      })
    >;
typedef $$ScheduledNotificationsTableCreateCompanionBuilder =
    ScheduledNotificationsCompanion Function({
      Value<int> notificationId,
      required String reminderId,
      required LocalDate occurrenceDate,
      required DateTime fireAt,
      required String signature,
    });
typedef $$ScheduledNotificationsTableUpdateCompanionBuilder =
    ScheduledNotificationsCompanion Function({
      Value<int> notificationId,
      Value<String> reminderId,
      Value<LocalDate> occurrenceDate,
      Value<DateTime> fireAt,
      Value<String> signature,
    });

class $$ScheduledNotificationsTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduledNotificationsTable> {
  $$ScheduledNotificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderId => $composableBuilder(
    column: $table.reminderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String>
  get occurrenceDate => $composableBuilder(
    column: $table.occurrenceDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get fireAt =>
      $composableBuilder(
        column: $table.fireAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScheduledNotificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduledNotificationsTable> {
  $$ScheduledNotificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderId => $composableBuilder(
    column: $table.reminderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurrenceDate => $composableBuilder(
    column: $table.occurrenceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fireAt => $composableBuilder(
    column: $table.fireAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScheduledNotificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduledNotificationsTable> {
  $$ScheduledNotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reminderId => $composableBuilder(
    column: $table.reminderId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate, String> get occurrenceDate =>
      $composableBuilder(
        column: $table.occurrenceDate,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime, int> get fireAt =>
      $composableBuilder(column: $table.fireAt, builder: (column) => column);

  GeneratedColumn<String> get signature =>
      $composableBuilder(column: $table.signature, builder: (column) => column);
}

class $$ScheduledNotificationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduledNotificationsTable,
          ScheduledNotification,
          $$ScheduledNotificationsTableFilterComposer,
          $$ScheduledNotificationsTableOrderingComposer,
          $$ScheduledNotificationsTableAnnotationComposer,
          $$ScheduledNotificationsTableCreateCompanionBuilder,
          $$ScheduledNotificationsTableUpdateCompanionBuilder,
          (
            ScheduledNotification,
            BaseReferences<
              _$AppDatabase,
              $ScheduledNotificationsTable,
              ScheduledNotification
            >,
          ),
          ScheduledNotification,
          PrefetchHooks Function()
        > {
  $$ScheduledNotificationsTableTableManager(
    _$AppDatabase db,
    $ScheduledNotificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduledNotificationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ScheduledNotificationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ScheduledNotificationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> notificationId = const Value.absent(),
                Value<String> reminderId = const Value.absent(),
                Value<LocalDate> occurrenceDate = const Value.absent(),
                Value<DateTime> fireAt = const Value.absent(),
                Value<String> signature = const Value.absent(),
              }) => ScheduledNotificationsCompanion(
                notificationId: notificationId,
                reminderId: reminderId,
                occurrenceDate: occurrenceDate,
                fireAt: fireAt,
                signature: signature,
              ),
          createCompanionCallback:
              ({
                Value<int> notificationId = const Value.absent(),
                required String reminderId,
                required LocalDate occurrenceDate,
                required DateTime fireAt,
                required String signature,
              }) => ScheduledNotificationsCompanion.insert(
                notificationId: notificationId,
                reminderId: reminderId,
                occurrenceDate: occurrenceDate,
                fireAt: fireAt,
                signature: signature,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ScheduledNotificationsTable,
                    ScheduledNotification
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ScheduledNotificationsTable,
                    ScheduledNotification
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScheduledNotificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduledNotificationsTable,
      ScheduledNotification,
      $$ScheduledNotificationsTableFilterComposer,
      $$ScheduledNotificationsTableOrderingComposer,
      $$ScheduledNotificationsTableAnnotationComposer,
      $$ScheduledNotificationsTableCreateCompanionBuilder,
      $$ScheduledNotificationsTableUpdateCompanionBuilder,
      (
        ScheduledNotification,
        BaseReferences<
          _$AppDatabase,
          $ScheduledNotificationsTable,
          ScheduledNotification
        >,
      ),
      ScheduledNotification,
      PrefetchHooks Function()
    >;
typedef $$MoneyEntriesTableCreateCompanionBuilder =
    MoneyEntriesCompanion Function({
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      required int amount,
      required MoneyCategory category,
      required LocalDate date,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$MoneyEntriesTableUpdateCompanionBuilder =
    MoneyEntriesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> amount,
      Value<MoneyCategory> category,
      Value<LocalDate> date,
      Value<String?> note,
      Value<int> rowid,
    });

class $$MoneyEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $MoneyEntriesTable> {
  $$MoneyEntriesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MoneyCategory, MoneyCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MoneyEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MoneyEntriesTable> {
  $$MoneyEntriesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MoneyEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MoneyEntriesTable> {
  $$MoneyEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MoneyCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$MoneyEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MoneyEntriesTable,
          MoneyEntry,
          $$MoneyEntriesTableFilterComposer,
          $$MoneyEntriesTableOrderingComposer,
          $$MoneyEntriesTableAnnotationComposer,
          $$MoneyEntriesTableCreateCompanionBuilder,
          $$MoneyEntriesTableUpdateCompanionBuilder,
          (
            MoneyEntry,
            BaseReferences<_$AppDatabase, $MoneyEntriesTable, MoneyEntry>,
          ),
          MoneyEntry,
          PrefetchHooks Function()
        > {
  $$MoneyEntriesTableTableManager(_$AppDatabase db, $MoneyEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoneyEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MoneyEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MoneyEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<MoneyCategory> category = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoneyEntriesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                amount: amount,
                category: category,
                date: date,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int amount,
                required MoneyCategory category,
                required LocalDate date,
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoneyEntriesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                amount: amount,
                category: category,
                date: date,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MoneyEntriesTable, MoneyEntry>(table),
                  BaseReferences<_$AppDatabase, $MoneyEntriesTable, MoneyEntry>(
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

typedef $$MoneyEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MoneyEntriesTable,
      MoneyEntry,
      $$MoneyEntriesTableFilterComposer,
      $$MoneyEntriesTableOrderingComposer,
      $$MoneyEntriesTableAnnotationComposer,
      $$MoneyEntriesTableCreateCompanionBuilder,
      $$MoneyEntriesTableUpdateCompanionBuilder,
      (
        MoneyEntry,
        BaseReferences<_$AppDatabase, $MoneyEntriesTable, MoneyEntry>,
      ),
      MoneyEntry,
      PrefetchHooks Function()
    >;
typedef $$MonthlyBalancesTableCreateCompanionBuilder =
    MonthlyBalancesCompanion Function({
      required LocalDate month,
      required int amount,
      Value<int> rowid,
    });
typedef $$MonthlyBalancesTableUpdateCompanionBuilder =
    MonthlyBalancesCompanion Function({
      Value<LocalDate> month,
      Value<int> amount,
      Value<int> rowid,
    });

class $$MonthlyBalancesTableFilterComposer
    extends Composer<_$AppDatabase, $MonthlyBalancesTable> {
  $$MonthlyBalancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get month =>
      $composableBuilder(
        column: $table.month,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MonthlyBalancesTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthlyBalancesTable> {
  $$MonthlyBalancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MonthlyBalancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthlyBalancesTable> {
  $$MonthlyBalancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<LocalDate, String> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);
}

class $$MonthlyBalancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthlyBalancesTable,
          MonthlyBalance,
          $$MonthlyBalancesTableFilterComposer,
          $$MonthlyBalancesTableOrderingComposer,
          $$MonthlyBalancesTableAnnotationComposer,
          $$MonthlyBalancesTableCreateCompanionBuilder,
          $$MonthlyBalancesTableUpdateCompanionBuilder,
          (
            MonthlyBalance,
            BaseReferences<
              _$AppDatabase,
              $MonthlyBalancesTable,
              MonthlyBalance
            >,
          ),
          MonthlyBalance,
          PrefetchHooks Function()
        > {
  $$MonthlyBalancesTableTableManager(
    _$AppDatabase db,
    $MonthlyBalancesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthlyBalancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthlyBalancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthlyBalancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<LocalDate> month = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthlyBalancesCompanion(
                month: month,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required LocalDate month,
                required int amount,
                Value<int> rowid = const Value.absent(),
              }) => MonthlyBalancesCompanion.insert(
                month: month,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MonthlyBalancesTable, MonthlyBalance>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MonthlyBalancesTable,
                    MonthlyBalance
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MonthlyBalancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthlyBalancesTable,
      MonthlyBalance,
      $$MonthlyBalancesTableFilterComposer,
      $$MonthlyBalancesTableOrderingComposer,
      $$MonthlyBalancesTableAnnotationComposer,
      $$MonthlyBalancesTableCreateCompanionBuilder,
      $$MonthlyBalancesTableUpdateCompanionBuilder,
      (
        MonthlyBalance,
        BaseReferences<_$AppDatabase, $MonthlyBalancesTable, MonthlyBalance>,
      ),
      MonthlyBalance,
      PrefetchHooks Function()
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

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$OpportunitiesTableTableManager get opportunities =>
      $$OpportunitiesTableTableManager(_db, _db.opportunities);
  $$TeamMembersTableTableManager get teamMembers =>
      $$TeamMembersTableTableManager(_db, _db.teamMembers);
  $$MilestonesTableTableManager get milestones =>
      $$MilestonesTableTableManager(_db, _db.milestones);
  $$OpportunityStatusHistoryTableTableManager get opportunityStatusHistory =>
      $$OpportunityStatusHistoryTableTableManager(
        _db,
        _db.opportunityStatusHistory,
      );
  $$InterviewsTableTableManager get interviews =>
      $$InterviewsTableTableManager(_db, _db.interviews);
  $$InterviewRoundsTableTableManager get interviewRounds =>
      $$InterviewRoundsTableTableManager(_db, _db.interviewRounds);
  $$InterviewChecklistItemsTableTableManager get interviewChecklistItems =>
      $$InterviewChecklistItemsTableTableManager(
        _db,
        _db.interviewChecklistItems,
      );
  $$InterviewStatusHistoryTableTableManager get interviewStatusHistory =>
      $$InterviewStatusHistoryTableTableManager(
        _db,
        _db.interviewStatusHistory,
      );
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
  $$DeadlinesTableTableManager get deadlines =>
      $$DeadlinesTableTableManager(_db, _db.deadlines);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$ScheduledNotificationsTableTableManager get scheduledNotifications =>
      $$ScheduledNotificationsTableTableManager(
        _db,
        _db.scheduledNotifications,
      );
  $$MoneyEntriesTableTableManager get moneyEntries =>
      $$MoneyEntriesTableTableManager(_db, _db.moneyEntries);
  $$MonthlyBalancesTableTableManager get monthlyBalances =>
      $$MonthlyBalancesTableTableManager(_db, _db.monthlyBalances);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
