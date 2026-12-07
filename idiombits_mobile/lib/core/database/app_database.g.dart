// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PhrasesTable extends Phrases with TableInfo<$PhrasesTable, Phrase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhrasesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _spanishTextMeta = const VerificationMeta(
    'spanishText',
  );
  @override
  late final GeneratedColumn<String> spanishText = GeneratedColumn<String>(
    'spanish_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishTextMeta = const VerificationMeta(
    'englishText',
  );
  @override
  late final GeneratedColumn<String> englishText = GeneratedColumn<String>(
    'english_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PhraseStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PhraseStatus>($PhrasesTable.$converterstatus);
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
  static const VerificationMeta _activatedAtMeta = const VerificationMeta(
    'activatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> activatedAt = GeneratedColumn<DateTime>(
    'activated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _learnedAtMeta = const VerificationMeta(
    'learnedAt',
  );
  @override
  late final GeneratedColumn<DateTime> learnedAt = GeneratedColumn<DateTime>(
    'learned_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastNotificationScheduledDateMeta =
      const VerificationMeta('lastNotificationScheduledDate');
  @override
  late final GeneratedColumn<String> lastNotificationScheduledDate =
      GeneratedColumn<String>(
        'last_notification_scheduled_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    spanishText,
    englishText,
    status,
    createdAt,
    activatedAt,
    learnedAt,
    lastNotificationScheduledDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'phrases';
  @override
  VerificationContext validateIntegrity(
    Insertable<Phrase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('spanish_text')) {
      context.handle(
        _spanishTextMeta,
        spanishText.isAcceptableOrUnknown(
          data['spanish_text']!,
          _spanishTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_spanishTextMeta);
    }
    if (data.containsKey('english_text')) {
      context.handle(
        _englishTextMeta,
        englishText.isAcceptableOrUnknown(
          data['english_text']!,
          _englishTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_englishTextMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('activated_at')) {
      context.handle(
        _activatedAtMeta,
        activatedAt.isAcceptableOrUnknown(
          data['activated_at']!,
          _activatedAtMeta,
        ),
      );
    }
    if (data.containsKey('learned_at')) {
      context.handle(
        _learnedAtMeta,
        learnedAt.isAcceptableOrUnknown(data['learned_at']!, _learnedAtMeta),
      );
    }
    if (data.containsKey('last_notification_scheduled_date')) {
      context.handle(
        _lastNotificationScheduledDateMeta,
        lastNotificationScheduledDate.isAcceptableOrUnknown(
          data['last_notification_scheduled_date']!,
          _lastNotificationScheduledDateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Phrase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Phrase(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      spanishText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spanish_text'],
      )!,
      englishText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english_text'],
      )!,
      status: $PhrasesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      activatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}activated_at'],
      ),
      learnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}learned_at'],
      ),
      lastNotificationScheduledDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_notification_scheduled_date'],
      ),
    );
  }

  @override
  $PhrasesTable createAlias(String alias) {
    return $PhrasesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PhraseStatus, String, String> $converterstatus =
      const EnumNameConverter<PhraseStatus>(PhraseStatus.values);
}

class Phrase extends DataClass implements Insertable<Phrase> {
  final int id;
  final String spanishText;
  final String englishText;
  final PhraseStatus status;
  final DateTime createdAt;
  final DateTime? activatedAt;
  final DateTime? learnedAt;
  final String? lastNotificationScheduledDate;
  const Phrase({
    required this.id,
    required this.spanishText,
    required this.englishText,
    required this.status,
    required this.createdAt,
    this.activatedAt,
    this.learnedAt,
    this.lastNotificationScheduledDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['spanish_text'] = Variable<String>(spanishText);
    map['english_text'] = Variable<String>(englishText);
    {
      map['status'] = Variable<String>(
        $PhrasesTable.$converterstatus.toSql(status),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || activatedAt != null) {
      map['activated_at'] = Variable<DateTime>(activatedAt);
    }
    if (!nullToAbsent || learnedAt != null) {
      map['learned_at'] = Variable<DateTime>(learnedAt);
    }
    if (!nullToAbsent || lastNotificationScheduledDate != null) {
      map['last_notification_scheduled_date'] = Variable<String>(
        lastNotificationScheduledDate,
      );
    }
    return map;
  }

  PhrasesCompanion toCompanion(bool nullToAbsent) {
    return PhrasesCompanion(
      id: Value(id),
      spanishText: Value(spanishText),
      englishText: Value(englishText),
      status: Value(status),
      createdAt: Value(createdAt),
      activatedAt: activatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(activatedAt),
      learnedAt: learnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(learnedAt),
      lastNotificationScheduledDate:
          lastNotificationScheduledDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastNotificationScheduledDate),
    );
  }

  factory Phrase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Phrase(
      id: serializer.fromJson<int>(json['id']),
      spanishText: serializer.fromJson<String>(json['spanishText']),
      englishText: serializer.fromJson<String>(json['englishText']),
      status: $PhrasesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      activatedAt: serializer.fromJson<DateTime?>(json['activatedAt']),
      learnedAt: serializer.fromJson<DateTime?>(json['learnedAt']),
      lastNotificationScheduledDate: serializer.fromJson<String?>(
        json['lastNotificationScheduledDate'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'spanishText': serializer.toJson<String>(spanishText),
      'englishText': serializer.toJson<String>(englishText),
      'status': serializer.toJson<String>(
        $PhrasesTable.$converterstatus.toJson(status),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'activatedAt': serializer.toJson<DateTime?>(activatedAt),
      'learnedAt': serializer.toJson<DateTime?>(learnedAt),
      'lastNotificationScheduledDate': serializer.toJson<String?>(
        lastNotificationScheduledDate,
      ),
    };
  }

  Phrase copyWith({
    int? id,
    String? spanishText,
    String? englishText,
    PhraseStatus? status,
    DateTime? createdAt,
    Value<DateTime?> activatedAt = const Value.absent(),
    Value<DateTime?> learnedAt = const Value.absent(),
    Value<String?> lastNotificationScheduledDate = const Value.absent(),
  }) => Phrase(
    id: id ?? this.id,
    spanishText: spanishText ?? this.spanishText,
    englishText: englishText ?? this.englishText,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    activatedAt: activatedAt.present ? activatedAt.value : this.activatedAt,
    learnedAt: learnedAt.present ? learnedAt.value : this.learnedAt,
    lastNotificationScheduledDate: lastNotificationScheduledDate.present
        ? lastNotificationScheduledDate.value
        : this.lastNotificationScheduledDate,
  );
  Phrase copyWithCompanion(PhrasesCompanion data) {
    return Phrase(
      id: data.id.present ? data.id.value : this.id,
      spanishText: data.spanishText.present
          ? data.spanishText.value
          : this.spanishText,
      englishText: data.englishText.present
          ? data.englishText.value
          : this.englishText,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      activatedAt: data.activatedAt.present
          ? data.activatedAt.value
          : this.activatedAt,
      learnedAt: data.learnedAt.present ? data.learnedAt.value : this.learnedAt,
      lastNotificationScheduledDate: data.lastNotificationScheduledDate.present
          ? data.lastNotificationScheduledDate.value
          : this.lastNotificationScheduledDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Phrase(')
          ..write('id: $id, ')
          ..write('spanishText: $spanishText, ')
          ..write('englishText: $englishText, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('activatedAt: $activatedAt, ')
          ..write('learnedAt: $learnedAt, ')
          ..write(
            'lastNotificationScheduledDate: $lastNotificationScheduledDate',
          )
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    spanishText,
    englishText,
    status,
    createdAt,
    activatedAt,
    learnedAt,
    lastNotificationScheduledDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Phrase &&
          other.id == this.id &&
          other.spanishText == this.spanishText &&
          other.englishText == this.englishText &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.activatedAt == this.activatedAt &&
          other.learnedAt == this.learnedAt &&
          other.lastNotificationScheduledDate ==
              this.lastNotificationScheduledDate);
}

class PhrasesCompanion extends UpdateCompanion<Phrase> {
  final Value<int> id;
  final Value<String> spanishText;
  final Value<String> englishText;
  final Value<PhraseStatus> status;
  final Value<DateTime> createdAt;
  final Value<DateTime?> activatedAt;
  final Value<DateTime?> learnedAt;
  final Value<String?> lastNotificationScheduledDate;
  const PhrasesCompanion({
    this.id = const Value.absent(),
    this.spanishText = const Value.absent(),
    this.englishText = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.activatedAt = const Value.absent(),
    this.learnedAt = const Value.absent(),
    this.lastNotificationScheduledDate = const Value.absent(),
  });
  PhrasesCompanion.insert({
    this.id = const Value.absent(),
    required String spanishText,
    required String englishText,
    required PhraseStatus status,
    required DateTime createdAt,
    this.activatedAt = const Value.absent(),
    this.learnedAt = const Value.absent(),
    this.lastNotificationScheduledDate = const Value.absent(),
  }) : spanishText = Value(spanishText),
       englishText = Value(englishText),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<Phrase> custom({
    Expression<int>? id,
    Expression<String>? spanishText,
    Expression<String>? englishText,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? activatedAt,
    Expression<DateTime>? learnedAt,
    Expression<String>? lastNotificationScheduledDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (spanishText != null) 'spanish_text': spanishText,
      if (englishText != null) 'english_text': englishText,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (activatedAt != null) 'activated_at': activatedAt,
      if (learnedAt != null) 'learned_at': learnedAt,
      if (lastNotificationScheduledDate != null)
        'last_notification_scheduled_date': lastNotificationScheduledDate,
    });
  }

  PhrasesCompanion copyWith({
    Value<int>? id,
    Value<String>? spanishText,
    Value<String>? englishText,
    Value<PhraseStatus>? status,
    Value<DateTime>? createdAt,
    Value<DateTime?>? activatedAt,
    Value<DateTime?>? learnedAt,
    Value<String?>? lastNotificationScheduledDate,
  }) {
    return PhrasesCompanion(
      id: id ?? this.id,
      spanishText: spanishText ?? this.spanishText,
      englishText: englishText ?? this.englishText,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      activatedAt: activatedAt ?? this.activatedAt,
      learnedAt: learnedAt ?? this.learnedAt,
      lastNotificationScheduledDate:
          lastNotificationScheduledDate ?? this.lastNotificationScheduledDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (spanishText.present) {
      map['spanish_text'] = Variable<String>(spanishText.value);
    }
    if (englishText.present) {
      map['english_text'] = Variable<String>(englishText.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $PhrasesTable.$converterstatus.toSql(status.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (activatedAt.present) {
      map['activated_at'] = Variable<DateTime>(activatedAt.value);
    }
    if (learnedAt.present) {
      map['learned_at'] = Variable<DateTime>(learnedAt.value);
    }
    if (lastNotificationScheduledDate.present) {
      map['last_notification_scheduled_date'] = Variable<String>(
        lastNotificationScheduledDate.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhrasesCompanion(')
          ..write('id: $id, ')
          ..write('spanishText: $spanishText, ')
          ..write('englishText: $englishText, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('activatedAt: $activatedAt, ')
          ..write('learnedAt: $learnedAt, ')
          ..write(
            'lastNotificationScheduledDate: $lastNotificationScheduledDate',
          )
          ..write(')'))
        .toString();
  }
}

class $TestStateTable extends TestState
    with TableInfo<$TestStateTable, TestStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TestStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _testStartedDateMeta = const VerificationMeta(
    'testStartedDate',
  );
  @override
  late final GeneratedColumn<String> testStartedDate = GeneratedColumn<String>(
    'test_started_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, testStartedDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'test_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<TestStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('test_started_date')) {
      context.handle(
        _testStartedDateMeta,
        testStartedDate.isAcceptableOrUnknown(
          data['test_started_date']!,
          _testStartedDateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TestStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TestStateData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      testStartedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}test_started_date'],
      ),
    );
  }

  @override
  $TestStateTable createAlias(String alias) {
    return $TestStateTable(attachedDatabase, alias);
  }
}

class TestStateData extends DataClass implements Insertable<TestStateData> {
  final int id;
  final String? testStartedDate;
  const TestStateData({required this.id, this.testStartedDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || testStartedDate != null) {
      map['test_started_date'] = Variable<String>(testStartedDate);
    }
    return map;
  }

  TestStateCompanion toCompanion(bool nullToAbsent) {
    return TestStateCompanion(
      id: Value(id),
      testStartedDate: testStartedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(testStartedDate),
    );
  }

  factory TestStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TestStateData(
      id: serializer.fromJson<int>(json['id']),
      testStartedDate: serializer.fromJson<String?>(json['testStartedDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'testStartedDate': serializer.toJson<String?>(testStartedDate),
    };
  }

  TestStateData copyWith({
    int? id,
    Value<String?> testStartedDate = const Value.absent(),
  }) => TestStateData(
    id: id ?? this.id,
    testStartedDate: testStartedDate.present
        ? testStartedDate.value
        : this.testStartedDate,
  );
  TestStateData copyWithCompanion(TestStateCompanion data) {
    return TestStateData(
      id: data.id.present ? data.id.value : this.id,
      testStartedDate: data.testStartedDate.present
          ? data.testStartedDate.value
          : this.testStartedDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TestStateData(')
          ..write('id: $id, ')
          ..write('testStartedDate: $testStartedDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, testStartedDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TestStateData &&
          other.id == this.id &&
          other.testStartedDate == this.testStartedDate);
}

class TestStateCompanion extends UpdateCompanion<TestStateData> {
  final Value<int> id;
  final Value<String?> testStartedDate;
  const TestStateCompanion({
    this.id = const Value.absent(),
    this.testStartedDate = const Value.absent(),
  });
  TestStateCompanion.insert({
    this.id = const Value.absent(),
    this.testStartedDate = const Value.absent(),
  });
  static Insertable<TestStateData> custom({
    Expression<int>? id,
    Expression<String>? testStartedDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (testStartedDate != null) 'test_started_date': testStartedDate,
    });
  }

  TestStateCompanion copyWith({
    Value<int>? id,
    Value<String?>? testStartedDate,
  }) {
    return TestStateCompanion(
      id: id ?? this.id,
      testStartedDate: testStartedDate ?? this.testStartedDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (testStartedDate.present) {
      map['test_started_date'] = Variable<String>(testStartedDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TestStateCompanion(')
          ..write('id: $id, ')
          ..write('testStartedDate: $testStartedDate')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PhrasesTable phrases = $PhrasesTable(this);
  late final $TestStateTable testState = $TestStateTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [phrases, testState];
}

typedef $$PhrasesTableCreateCompanionBuilder = PhrasesCompanion Function({
  Value<int> id,
  required String spanishText,
  required String englishText,
  required PhraseStatus status,
  required DateTime createdAt,
  Value<DateTime?> activatedAt,
  Value<DateTime?> learnedAt,
  Value<String?> lastNotificationScheduledDate,
});
typedef $$PhrasesTableUpdateCompanionBuilder = PhrasesCompanion Function({
  Value<int> id,
  Value<String> spanishText,
  Value<String> englishText,
  Value<PhraseStatus> status,
  Value<DateTime> createdAt,
  Value<DateTime?> activatedAt,
  Value<DateTime?> learnedAt,
  Value<String?> lastNotificationScheduledDate,
});

class $$PhrasesTableFilterComposer
    extends Composer<_$AppDatabase, $PhrasesTable> {
  $$PhrasesTableFilterComposer({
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

  ColumnFilters<String> get spanishText => $composableBuilder(
    column: $table.spanishText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get englishText => $composableBuilder(
    column: $table.englishText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PhraseStatus, PhraseStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get activatedAt => $composableBuilder(
    column: $table.activatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get learnedAt => $composableBuilder(
    column: $table.learnedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastNotificationScheduledDate => $composableBuilder(
    column: $table.lastNotificationScheduledDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PhrasesTableOrderingComposer
    extends Composer<_$AppDatabase, $PhrasesTable> {
  $$PhrasesTableOrderingComposer({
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

  ColumnOrderings<String> get spanishText => $composableBuilder(
    column: $table.spanishText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get englishText => $composableBuilder(
    column: $table.englishText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get activatedAt => $composableBuilder(
    column: $table.activatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get learnedAt => $composableBuilder(
    column: $table.learnedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastNotificationScheduledDate =>
      $composableBuilder(
        column: $table.lastNotificationScheduledDate,
        builder: (column) => ColumnOrderings(column),
      );
}

class $$PhrasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PhrasesTable> {
  $$PhrasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get spanishText => $composableBuilder(
    column: $table.spanishText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get englishText => $composableBuilder(
    column: $table.englishText,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PhraseStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get activatedAt => $composableBuilder(
    column: $table.activatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get learnedAt =>
      $composableBuilder(column: $table.learnedAt, builder: (column) => column);

  GeneratedColumn<String> get lastNotificationScheduledDate =>
      $composableBuilder(
        column: $table.lastNotificationScheduledDate,
        builder: (column) => column,
      );
}

class $$PhrasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PhrasesTable,
          Phrase,
          $$PhrasesTableFilterComposer,
          $$PhrasesTableOrderingComposer,
          $$PhrasesTableAnnotationComposer,
          $$PhrasesTableCreateCompanionBuilder,
          $$PhrasesTableUpdateCompanionBuilder,
          (Phrase, BaseReferences<_$AppDatabase, $PhrasesTable, Phrase>),
          Phrase,
          PrefetchHooks Function()
        > {
  $$PhrasesTableTableManager(_$AppDatabase db, $PhrasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhrasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhrasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhrasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> spanishText = const Value.absent(),
                Value<String> englishText = const Value.absent(),
                Value<PhraseStatus> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> activatedAt = const Value.absent(),
                Value<DateTime?> learnedAt = const Value.absent(),
                Value<String?> lastNotificationScheduledDate =
                    const Value.absent(),
              }) => PhrasesCompanion(
                id: id,
                spanishText: spanishText,
                englishText: englishText,
                status: status,
                createdAt: createdAt,
                activatedAt: activatedAt,
                learnedAt: learnedAt,
                lastNotificationScheduledDate: lastNotificationScheduledDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String spanishText,
                required String englishText,
                required PhraseStatus status,
                required DateTime createdAt,
                Value<DateTime?> activatedAt = const Value.absent(),
                Value<DateTime?> learnedAt = const Value.absent(),
                Value<String?> lastNotificationScheduledDate =
                    const Value.absent(),
              }) => PhrasesCompanion.insert(
                id: id,
                spanishText: spanishText,
                englishText: englishText,
                status: status,
                createdAt: createdAt,
                activatedAt: activatedAt,
                learnedAt: learnedAt,
                lastNotificationScheduledDate: lastNotificationScheduledDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhrasesTable, Phrase>(table),
                  BaseReferences<_$AppDatabase, $PhrasesTable, Phrase>(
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

typedef $$PhrasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PhrasesTable,
      Phrase,
      $$PhrasesTableFilterComposer,
      $$PhrasesTableOrderingComposer,
      $$PhrasesTableAnnotationComposer,
      $$PhrasesTableCreateCompanionBuilder,
      $$PhrasesTableUpdateCompanionBuilder,
      (Phrase, BaseReferences<_$AppDatabase, $PhrasesTable, Phrase>),
      Phrase,
      PrefetchHooks Function()
    >;
typedef $$TestStateTableCreateCompanionBuilder = TestStateCompanion Function({
  Value<int> id,
  Value<String?> testStartedDate,
});
typedef $$TestStateTableUpdateCompanionBuilder = TestStateCompanion Function({
  Value<int> id,
  Value<String?> testStartedDate,
});

class $$TestStateTableFilterComposer
    extends Composer<_$AppDatabase, $TestStateTable> {
  $$TestStateTableFilterComposer({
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

  ColumnFilters<String> get testStartedDate => $composableBuilder(
    column: $table.testStartedDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TestStateTableOrderingComposer
    extends Composer<_$AppDatabase, $TestStateTable> {
  $$TestStateTableOrderingComposer({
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

  ColumnOrderings<String> get testStartedDate => $composableBuilder(
    column: $table.testStartedDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TestStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $TestStateTable> {
  $$TestStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get testStartedDate => $composableBuilder(
    column: $table.testStartedDate,
    builder: (column) => column,
  );
}

class $$TestStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TestStateTable,
          TestStateData,
          $$TestStateTableFilterComposer,
          $$TestStateTableOrderingComposer,
          $$TestStateTableAnnotationComposer,
          $$TestStateTableCreateCompanionBuilder,
          $$TestStateTableUpdateCompanionBuilder,
          (
            TestStateData,
            BaseReferences<_$AppDatabase, $TestStateTable, TestStateData>,
          ),
          TestStateData,
          PrefetchHooks Function()
        > {
  $$TestStateTableTableManager(_$AppDatabase db, $TestStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TestStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TestStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TestStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> testStartedDate = const Value.absent(),
          }) => TestStateCompanion(id: id, testStartedDate: testStartedDate),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> testStartedDate = const Value.absent(),
              }) => TestStateCompanion.insert(
                id: id,
                testStartedDate: testStartedDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TestStateTable, TestStateData>(table),
                  BaseReferences<_$AppDatabase, $TestStateTable, TestStateData>(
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

typedef $$TestStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TestStateTable,
      TestStateData,
      $$TestStateTableFilterComposer,
      $$TestStateTableOrderingComposer,
      $$TestStateTableAnnotationComposer,
      $$TestStateTableCreateCompanionBuilder,
      $$TestStateTableUpdateCompanionBuilder,
      (
        TestStateData,
        BaseReferences<_$AppDatabase, $TestStateTable, TestStateData>,
      ),
      TestStateData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PhrasesTableTableManager get phrases =>
      $$PhrasesTableTableManager(_db, _db.phrases);
  $$TestStateTableTableManager get testState =>
      $$TestStateTableTableManager(_db, _db.testState);
}
