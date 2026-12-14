import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../features/phrases/domain/phrase_status.dart';

part 'app_database.g.dart';

class Phrases extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get spanishText => text()();

  TextColumn get englishText => text()();

  TextColumn get status => textEnum<PhraseStatus>()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get activatedAt => dateTime().nullable()();

  DateTimeColumn get learnedAt => dateTime().nullable()();

  TextColumn get lastNotificationScheduledDate => text().nullable()();
}

class TestState extends Table {
  IntColumn get id => integer().customConstraint('CHECK (id = 1)')();

  TextColumn get testStartedDate => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Phrases, TestState])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.forTesting() : super(NativeDatabase.memory());

  static Future<AppDatabase> open() async {
    final supportDirectory = await getApplicationSupportDirectory();
    final databaseFile = File(
      path.join(supportDirectory.path, 'idiombits.sqlite'),
    );
    return AppDatabase(NativeDatabase.createInBackground(databaseFile));
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await customStatement(
        'INSERT INTO test_state (id, test_started_date) VALUES (1, NULL)',
      );
    },
  );
}
