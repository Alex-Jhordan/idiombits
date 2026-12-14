import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:idiombits_mobile/core/database/app_database.dart';
import 'package:idiombits_mobile/features/phrases/data/phrase_repository.dart';
import 'package:idiombits_mobile/features/phrases/domain/phrase_status.dart';

void main() {
  late AppDatabase database;
  late PhraseRepository repository;

  setUp(() {
    database = AppDatabase.forTesting();
    repository = PhraseRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('promotes only the oldest five phrases into the active pool', () async {
    for (var index = 1; index <= 7; index++) {
      await repository.addPhrase('spanish $index', 'english $index');
    }

    final active = await repository
        .watchPhrasesByStatus(PhraseStatus.active)
        .first;
    final registered = await repository
        .watchPhrasesByStatus(PhraseStatus.registered)
        .first;

    expect(active.map((phrase) => phrase.spanishText), [
      'spanish 1',
      'spanish 2',
      'spanish 3',
      'spanish 4',
      'spanish 5',
    ]);
    expect(registered.map((phrase) => phrase.spanishText), [
      'spanish 6',
      'spanish 7',
    ]);
  });

  test('uses ascending IDs to break FIFO timestamp ties', () async {
    final createdAt = DateTime(2026, 12, 7);
    await database
        .into(database.phrases)
        .insert(
          PhrasesCompanion.insert(
            id: const Value(9),
            spanishText: 'higher id',
            englishText: 'higher id',
            status: PhraseStatus.registered,
            createdAt: createdAt,
          ),
        );
    await database
        .into(database.phrases)
        .insert(
          PhrasesCompanion.insert(
            id: const Value(3),
            spanishText: 'lower id',
            englishText: 'lower id',
            status: PhraseStatus.registered,
            createdAt: createdAt,
          ),
        );

    await repository.rebalanceActivePool();

    final active = await repository
        .watchPhrasesByStatus(PhraseStatus.active)
        .first;
    expect(active.map((phrase) => phrase.id), [3, 9]);
  });

  test(
    'learning an active phrase promotes the oldest registered phrase',
    () async {
      for (var index = 1; index <= 6; index++) {
        await repository.addPhrase('spanish $index', 'english $index');
      }
      final activeBefore = await repository
          .watchPhrasesByStatus(PhraseStatus.active)
          .first;

      await repository.markPhraseAsLearned(activeBefore.first.id);

      final activeAfter = await repository
          .watchPhrasesByStatus(PhraseStatus.active)
          .first;
      final learned = await repository
          .watchPhrasesByStatus(PhraseStatus.learned)
          .first;

      expect(activeAfter, hasLength(5));
      expect(activeAfter.last.spanishText, 'spanish 6');
      expect(learned.single.spanishText, 'spanish 1');
      expect(learned.single.learnedAt, isNotNull);
    },
  );

  test(
    'deleting an active phrase promotes the oldest registered phrase',
    () async {
      for (var index = 1; index <= 6; index++) {
        await repository.addPhrase('spanish $index', 'english $index');
      }
      final activeBefore = await repository
          .watchPhrasesByStatus(PhraseStatus.active)
          .first;

      await repository.deletePhrase(activeBefore.first.id);

      final activeAfter = await repository
          .watchPhrasesByStatus(PhraseStatus.active)
          .first;

      expect(activeAfter, hasLength(5));
      expect(activeAfter.last.spanishText, 'spanish 6');
    },
  );

  test(
    'starting a test records one date and rejects another start that day',
    () async {
      final firstAttempt = await repository.startTestSession(
        startedAt: DateTime(2026, 12, 7, 18),
      );
      final repeatedAttempt = await repository.startTestSession(
        startedAt: DateTime(2026, 12, 7, 20),
      );
      final state = await database.select(database.testState).getSingle();

      expect(firstAttempt, isTrue);
      expect(repeatedAttempt, isFalse);
      expect(state.id, 1);
      expect(state.testStartedDate, '2026-12-07');
    },
  );

  test('a later test start overwrites the singleton date', () async {
    await repository.startTestSession(startedAt: DateTime(2026, 12, 7, 18));
    final laterAttempt = await repository.startTestSession(
      startedAt: DateTime(2026, 12, 8, 18),
    );
    final state = await database.select(database.testState).getSingle();

    expect(laterAttempt, isTrue);
    expect(state.testStartedDate, '2026-12-08');
    expect(await database.select(database.testState).get(), hasLength(1));
  });
}
