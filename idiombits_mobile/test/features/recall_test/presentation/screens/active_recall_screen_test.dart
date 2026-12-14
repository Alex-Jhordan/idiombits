import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiombits_mobile/core/database/app_database.dart';
import 'package:idiombits_mobile/core/utils/text_normalizer.dart';
import 'package:idiombits_mobile/features/phrases/data/phrase_repository.dart';
import 'package:idiombits_mobile/features/phrases/domain/phrase_status.dart';
import 'package:idiombits_mobile/features/recall_test/presentation/providers/recall_test_provider.dart';
import 'package:idiombits_mobile/features/recall_test/presentation/screens/active_recall_screen.dart';

void main() {
  late AppDatabase database;
  late PhraseRepository repository;
  late _FeedbackRecallTestController controller;

  setUp(() {
    database = AppDatabase.forTesting();
    repository = PhraseRepository(database);
    controller = _FeedbackRecallTestController(
      Future<PhraseRepository>.value(repository),
      clock: () => DateTime(2026, 12, 13, 18),
    );
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> pumpStartedScreen(WidgetTester tester) async {
    final phrase = Phrase(
      id: 1,
      spanishText: 'frase',
      englishText: 'expected phrase',
      status: PhraseStatus.active,
      createdAt: DateTime(2026, 12, 13),
    );
    controller.state = RecallTestState(
      testQueue: List.unmodifiable([phrase]),
      hasStarted: true,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [recallTestProvider.overrideWith((ref) => controller)],
        child: const MaterialApp(home: ActiveRecallScreen()),
      ),
    );
  }

  testWidgets('shows correct answer feedback', (tester) async {
    await pumpStartedScreen(tester);
    await tester.enterText(find.byType(TextField), '  EXPECTED,  phrase! ');
    await controller.submitAnswer();
    await tester.pump();

    expect(find.text('Correct! Moved to Learned.'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('shows the expected English phrase after a wrong answer', (
    tester,
  ) async {
    await pumpStartedScreen(tester);
    await tester.enterText(find.byType(TextField), 'wrong answer');
    await controller.submitAnswer();
    await tester.pump();

    expect(find.text('Not quite. Expected:\nexpected phrase'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });
}

class _FeedbackRecallTestController extends RecallTestController {
  _FeedbackRecallTestController(
    super.repositoryFuture, {
    required DateTime Function() clock,
  }) : super(clock: clock);

  @override
  Future<void> submitAnswer() async {
    final phrase = state.currentPhrase;
    if (phrase == null || state.isChecked || state.isSubmitting) {
      return;
    }
    final correct = isAnswerCorrect(state.userInput, phrase.englishText);
    state = state.copyWith(
      isChecked: true,
      lastAnswerCorrect: correct,
      learnedCount: correct ? state.learnedCount + 1 : state.learnedCount,
    );
  }
}
