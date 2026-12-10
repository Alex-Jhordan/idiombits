import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/services/notification_scheduler_service.dart';
import '../../../core/utils/cycle_time_helper.dart';
import '../domain/phrase_status.dart';

class PhraseRepository {
  const PhraseRepository(this._database, {this._notificationScheduler});

  final AppDatabase _database;
  final NotificationSchedulerService? _notificationScheduler;

  Stream<List<Phrase>> watchPhrasesByStatus(PhraseStatus status) {
    return (_database.select(_database.phrases)
          ..where((phrase) => phrase.status.equalsValue(status))
          ..orderBy([
            (phrase) => OrderingTerm.asc(phrase.createdAt),
            (phrase) => OrderingTerm.asc(phrase.id),
          ]))
        .watch();
  }

  Stream<String?> watchTestStartedDate() {
    return (_database.select(_database.testState)
          ..where((state) => state.id.equals(1)))
        .watchSingleOrNull()
        .map((state) => state?.testStartedDate);
  }

  Future<void> addPhrase(String spanish, String english) async {
    await _database.transaction(() async {
      await _database
          .into(_database.phrases)
          .insert(
            PhrasesCompanion.insert(
              spanishText: spanish,
              englishText: english,
              status: PhraseStatus.registered,
              createdAt: DateTime.now(),
            ),
          );
      await _rebalanceActivePoolInTransaction();
    });
    await _syncActiveNotifications();
  }

  Future<void> rebalanceActivePool() async {
    await _database.transaction(_rebalanceActivePoolInTransaction);
    await _syncActiveNotifications();
  }

  Future<void> markPhraseAsLearned(int phraseId) async {
    await _database.transaction(() async {
      final updatedRows =
          await (_database.update(_database.phrases)..where(
                (phrase) =>
                    phrase.id.equals(phraseId) &
                    phrase.status.equalsValue(PhraseStatus.active),
              ))
              .write(
                PhrasesCompanion(
                  status: const Value(PhraseStatus.learned),
                  learnedAt: Value(DateTime.now()),
                ),
              );

      if (updatedRows == 0) {
        throw StateError('Active phrase $phraseId was not found.');
      }

      await _rebalanceActivePoolInTransaction();
    });
    await _syncActiveNotifications();
  }

  Future<void> deletePhrase(int phraseId) async {
    await _database.transaction(() async {
      final deletedRows = await (_database.delete(
        _database.phrases,
      )..where((phrase) => phrase.id.equals(phraseId))).go();

      if (deletedRows == 0) {
        throw StateError('Phrase $phraseId was not found.');
      }

      await _rebalanceActivePoolInTransaction();
    });
    await _syncActiveNotifications();
  }

  Future<bool> startTestSession({DateTime? startedAt}) {
    final testDate = getCurrentCycleDate(startedAt ?? DateTime.now());

    return _database.transaction(() async {
      final state = await (_database.select(
        _database.testState,
      )..where((row) => row.id.equals(1))).getSingleOrNull();

      if (state == null) {
        throw StateError('The singleton test state row is missing.');
      }
      if (state.testStartedDate == testDate) {
        return false;
      }

      await (_database.update(_database.testState)
            ..where((row) => row.id.equals(1)))
          .write(TestStateCompanion(testStartedDate: Value(testDate)));
      return true;
    });
  }

  Future<void> _rebalanceActivePoolInTransaction() async {
    final activeCountExpression = _database.phrases.id.count();
    final activeCountRow =
        await (_database.selectOnly(_database.phrases)
              ..addColumns([activeCountExpression])
              ..where(
                _database.phrases.status.equalsValue(PhraseStatus.active),
              ))
            .getSingle();
    final activeCount = (activeCountRow.read(activeCountExpression) ?? 0)
        .toInt();
    final availableSlots = 5 - activeCount;

    if (availableSlots <= 0) {
      return;
    }

    final registeredPhrases =
        await (_database.select(_database.phrases)
              ..where(
                (phrase) => phrase.status.equalsValue(PhraseStatus.registered),
              )
              ..orderBy([
                (phrase) => OrderingTerm.asc(phrase.createdAt),
                (phrase) => OrderingTerm.asc(phrase.id),
              ])
              ..limit(availableSlots))
            .get();

    if (registeredPhrases.isEmpty) {
      return;
    }

    final phraseIds = registeredPhrases.map((phrase) => phrase.id).toList();
    await (_database.update(
      _database.phrases,
    )..where((phrase) => phrase.id.isIn(phraseIds))).write(
      PhrasesCompanion(
        status: const Value(PhraseStatus.active),
        activatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> _syncActiveNotifications() async {
    final scheduler = _notificationScheduler;
    if (scheduler == null) {
      return;
    }

    final activePhrases =
        await (_database.select(_database.phrases)
              ..where(
                (phrase) => phrase.status.equalsValue(PhraseStatus.active),
              )
              ..orderBy([
                (phrase) => OrderingTerm.asc(phrase.createdAt),
                (phrase) => OrderingTerm.asc(phrase.id),
              ]))
            .get();
    await scheduler.syncDaytimeNotifications(activePhrases, DateTime.now());
  }
}
