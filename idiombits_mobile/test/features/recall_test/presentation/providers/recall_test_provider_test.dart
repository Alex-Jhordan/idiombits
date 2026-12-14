import 'package:flutter_test/flutter_test.dart';
import 'package:idiombits_mobile/core/database/app_database.dart';
import 'package:idiombits_mobile/features/phrases/data/phrase_repository.dart';
import 'package:idiombits_mobile/features/phrases/domain/phrase_status.dart';
import 'package:idiombits_mobile/features/recall_test/presentation/providers/recall_test_provider.dart';

void main() {
  late AppDatabase database;
  late PhraseRepository repository;
  late RecallTestController controller;
  var now = DateTime(2026, 12, 13, 18);

  setUp(() {
    now = DateTime(2026, 12, 13, 18);
    database = AppDatabase.forTesting();
    repository = PhraseRepository(database);
    controller = RecallTestController(
      Future<PhraseRepository>.value(repository),
      clock: () => now,
    );
  });

  tearDown(() async {
    controller.dispose();
    await database.close();
  });

  test('does not consume an attempt outside the test window', () async {
    now = DateTime(2026, 12, 13, 17, 59, 59);
    await repository.addPhrase('frase', 'phrase');

    final started = await controller.startTest();
    final marker = await database.select(database.testState).getSingle();

    expect(started, isFalse);
    expect(controller.state.errorMessage, contains('6:00 PM'));
    expect(marker.testStartedDate, isNull);
  });

  test(
    'does not consume an attempt when there are no active phrases',
    () async {
      final started = await controller.startTest();
      final marker = await database.select(database.testState).getSingle();

      expect(started, isFalse);
      expect(
        controller.state.errorMessage,
        'There are no active phrases to test.',
      );
      expect(marker.testStartedDate, isNull);
    },
  );

  test(
    'grades one answer and keeps the original snapshot after FIFO promotion',
    () async {
      for (var index = 1; index <= 6; index++) {
        await repository.addPhrase('frase $index', 'english $index');
      }

      final started = await controller.startTest();
      final originalQueue = controller.state.testQueue;
      expect(started, isTrue);
      expect(originalQueue, hasLength(5));

      controller.setUserInput(' ENGLISH   1! ');
      await controller.submitAnswer();

      expect(controller.state.isChecked, isTrue);
      expect(controller.state.lastAnswerCorrect, isTrue);
      expect(controller.state.learnedCount, 1);
      expect(controller.state.testQueue, originalQueue);

      final learned = await repository
          .watchPhrasesByStatus(PhraseStatus.learned)
          .first;
      final active = await repository
          .watchPhrasesByStatus(PhraseStatus.active)
          .first;
      expect(learned.single.spanishText, 'frase 1');
      expect(active, hasLength(5));
      expect(active.last.spanishText, 'frase 6');
      expect(
        controller.state.testQueue.any(
          (phrase) => phrase.spanishText == 'frase 6',
        ),
        isFalse,
      );

      for (var index = 0; index < 4; index++) {
        controller.advanceToNextPhrase();
        controller.setUserInput('incorrect');
        await controller.submitAnswer();
        controller.advanceToNextPhrase();
      }
      expect(controller.state.isComplete, isTrue);
      expect(controller.state.learnedCount, 1);
    },
  );

  test('an incorrect answer leaves the phrase active', () async {
    await repository.addPhrase('frase', 'expected phrase');
    await controller.startTest();
    controller.setUserInput('different answer');
    await controller.submitAnswer();

    final active = await repository
        .watchPhrasesByStatus(PhraseStatus.active)
        .first;
    expect(controller.state.isChecked, isTrue);
    expect(controller.state.lastAnswerCorrect, isFalse);
    expect(controller.state.learnedCount, 0);
    expect(active, hasLength(1));
    expect(active.single.spanishText, 'frase');

    controller.setUserInput('expected phrase');
    await controller.submitAnswer();
    expect(controller.state.lastAnswerCorrect, isFalse);
    expect(controller.state.userInput, 'different answer');
  });

  test(
    'ending a session clears its snapshot but keeps the date marker',
    () async {
      await repository.addPhrase('frase', 'phrase');
      await controller.startTest();

      controller.endSession();

      final marker = await database.select(database.testState).getSingle();
      expect(controller.state.hasStarted, isFalse);
      expect(controller.state.testQueue, isEmpty);
      expect(controller.state.learnedCount, 0);
      expect(marker.testStartedDate, '2026-12-13');

      final restarted = await controller.startTest();
      expect(restarted, isFalse);
      expect(
        controller.state.errorMessage,
        "Today's test has already been used.",
      );
    },
  );

  test(
    'a session can finish after midnight if it started in the test window',
    () async {
      await repository.addPhrase('frase', 'phrase');
      await controller.startTest();
      now = DateTime(2026, 12, 14, 0, 1);

      controller.setUserInput('phrase');
      await controller.submitAnswer();

      expect(controller.state.lastAnswerCorrect, isTrue);
      expect(controller.state.learnedCount, 1);
    },
  );
}
