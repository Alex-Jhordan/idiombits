import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/cycle_time_helper.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../../../phrases/data/phrase_repository.dart';
import '../../../phrases/domain/phrase_status.dart';
import '../../../phrases/presentation/providers/phrases_provider.dart';

final recallTestProvider =
    StateNotifierProvider<RecallTestController, RecallTestState>((ref) {
      return RecallTestController(ref.watch(phraseRepositoryProvider.future));
    });

class RecallTestState {
  const RecallTestState({
    this.testQueue = const [],
    this.currentIndex = 0,
    this.userInput = '',
    this.isChecked = false,
    this.lastAnswerCorrect = false,
    this.learnedCount = 0,
    this.isStarting = false,
    this.isSubmitting = false,
    this.hasStarted = false,
    this.errorMessage,
  });

  final List<Phrase> testQueue;
  final int currentIndex;
  final String userInput;
  final bool isChecked;
  final bool lastAnswerCorrect;
  final int learnedCount;
  final bool isStarting;
  final bool isSubmitting;
  final bool hasStarted;
  final String? errorMessage;

  Phrase? get currentPhrase =>
      currentIndex < testQueue.length ? testQueue[currentIndex] : null;

  bool get isComplete => hasStarted && currentIndex >= testQueue.length;

  RecallTestState copyWith({
    List<Phrase>? testQueue,
    int? currentIndex,
    String? userInput,
    bool? isChecked,
    bool? lastAnswerCorrect,
    int? learnedCount,
    bool? isStarting,
    bool? isSubmitting,
    bool? hasStarted,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return RecallTestState(
      testQueue: testQueue ?? this.testQueue,
      currentIndex: currentIndex ?? this.currentIndex,
      userInput: userInput ?? this.userInput,
      isChecked: isChecked ?? this.isChecked,
      lastAnswerCorrect: lastAnswerCorrect ?? this.lastAnswerCorrect,
      learnedCount: learnedCount ?? this.learnedCount,
      isStarting: isStarting ?? this.isStarting,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      hasStarted: hasStarted ?? this.hasStarted,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}

class RecallTestController extends StateNotifier<RecallTestState> {
  RecallTestController(this._repositoryFuture, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const RecallTestState());

  final Future<PhraseRepository> _repositoryFuture;
  final DateTime Function() _clock;
  int _sessionGeneration = 0;

  Future<bool> startTest() async {
    if (state.hasStarted || state.isStarting) {
      return false;
    }

    state = const RecallTestState(isStarting: true);
    try {
      final repository = await _repositoryFuture;
      if (getCurrentPhase(_clock()) != AppOperationalPhase.testWindow) {
        return _failToStart(
          'The daily test is available from 6:00 PM until midnight.',
        );
      }

      final availablePhrases = await repository
          .watchPhrasesByStatus(PhraseStatus.active)
          .first;
      if (availablePhrases.isEmpty) {
        return _failToStart('There are no active phrases to test.');
      }

      final startedAt = _clock();
      if (getCurrentPhase(startedAt) != AppOperationalPhase.testWindow) {
        return _failToStart(
          'The daily test is available from 6:00 PM until midnight.',
        );
      }

      final attemptStarted = await repository.startTestSession(
        startedAt: startedAt,
      );
      if (!attemptStarted) {
        return _failToStart("Today's test has already been used.");
      }

      final testSnapshot = await repository
          .watchPhrasesByStatus(PhraseStatus.active)
          .first;
      if (testSnapshot.isEmpty) {
        return _failToStart('There are no active phrases to test.');
      }

      _sessionGeneration++;
      state = RecallTestState(
        testQueue: List.unmodifiable(testSnapshot.take(5)),
        hasStarted: true,
      );
      return true;
    } catch (error) {
      return _failToStart('Could not start the test: $error');
    }
  }

  void setUserInput(String input) {
    if (!state.hasStarted || state.isChecked || state.isSubmitting) {
      return;
    }
    state = state.copyWith(userInput: input, clearErrorMessage: true);
  }

  Future<void> submitAnswer() async {
    final phrase = state.currentPhrase;
    if (phrase == null ||
        !state.hasStarted ||
        state.isChecked ||
        state.isSubmitting ||
        state.userInput.trim().isEmpty) {
      return;
    }

    final correct = isAnswerCorrect(state.userInput, phrase.englishText);
    if (!correct) {
      state = state.copyWith(
        isChecked: true,
        lastAnswerCorrect: false,
        clearErrorMessage: true,
      );
      return;
    }

    final generation = _sessionGeneration;
    state = state.copyWith(isSubmitting: true, clearErrorMessage: true);
    try {
      final repository = await _repositoryFuture;
      await repository.markPhraseAsLearned(phrase.id);
    } catch (error) {
      if (generation != _sessionGeneration || !state.hasStarted) {
        return;
      }
      try {
        final repository = await _repositoryFuture;
        final learnedPhrases = await repository
            .watchPhrasesByStatus(PhraseStatus.learned)
            .first;
        if (learnedPhrases.any(
          (learnedPhrase) => learnedPhrase.id == phrase.id,
        )) {
          state = state.copyWith(
            isSubmitting: false,
            isChecked: true,
            lastAnswerCorrect: true,
            learnedCount: state.learnedCount + 1,
            errorMessage:
                'Answer saved, but notifications could not be updated: $error',
          );
          return;
        }
      } catch (verificationError) {
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: 'Could not verify the saved answer: $verificationError',
        );
        return;
      }

      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Could not save this answer: $error',
      );
      return;
    }

    if (generation != _sessionGeneration || !state.hasStarted) {
      return;
    }
    state = state.copyWith(
      isSubmitting: false,
      isChecked: true,
      lastAnswerCorrect: true,
      learnedCount: state.learnedCount + 1,
      clearErrorMessage: true,
    );
  }

  void advanceToNextPhrase() {
    if (!state.isChecked || state.isSubmitting || state.isComplete) {
      return;
    }
    state = state.copyWith(
      currentIndex: state.currentIndex + 1,
      userInput: '',
      isChecked: false,
      lastAnswerCorrect: false,
      clearErrorMessage: true,
    );
  }

  void endSession() {
    _sessionGeneration++;
    state = const RecallTestState();
  }

  bool _failToStart(String message) {
    state = RecallTestState(errorMessage: message);
    return false;
  }
}
