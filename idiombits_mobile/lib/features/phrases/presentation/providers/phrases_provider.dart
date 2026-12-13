import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/notification_scheduler_service.dart';
import '../../../../core/utils/cycle_time_helper.dart';
import '../../data/phrase_repository.dart';
import '../../data/phrase_remote_datasource.dart';
import '../../domain/phrase_status.dart';

typedef AddPhraseAction = Future<void> Function(String spanishPhrase);

final appDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final database = await AppDatabase.open();
  ref.onDispose(database.close);
  return database;
});

final phraseRemoteDatasourceProvider = Provider<PhraseRemoteDatasource>(
  (ref) => PhraseRemoteDatasource(),
);

final notificationSchedulerServiceProvider =
    FutureProvider<NotificationSchedulerService>((ref) async {
      final database = await ref.watch(appDatabaseProvider.future);
      final service = NotificationSchedulerService(database);
      await service.initialize();
      return service;
    });

final phraseRepositoryProvider = FutureProvider<PhraseRepository>((ref) async {
  final database = await ref.watch(appDatabaseProvider.future);
  final notificationScheduler = await ref.watch(
    notificationSchedulerServiceProvider.future,
  );
  return PhraseRepository(
    database,
    notificationScheduler: notificationScheduler,
  );
});

final addPhraseActionProvider = Provider<AddPhraseAction>((ref) {
  final datasource = ref.watch(phraseRemoteDatasourceProvider);
  return (spanishPhrase) async {
    final englishPhrase = await datasource.fetchIdiomaticEnglish(spanishPhrase);
    final repository = await ref.read(phraseRepositoryProvider.future);
    await repository.addPhrase(spanishPhrase, englishPhrase);
  };
});

final testStartedDateProvider = StreamProvider<String?>((ref) async* {
  final repository = await ref.watch(phraseRepositoryProvider.future);
  yield* repository.watchTestStartedDate();
});

final activePhrasesProvider = StreamProvider<List<Phrase>>((ref) async* {
  final repository = await ref.watch(phraseRepositoryProvider.future);
  yield* repository.watchPhrasesByStatus(PhraseStatus.active);
});

final registeredPhrasesProvider = StreamProvider<List<Phrase>>((ref) async* {
  final repository = await ref.watch(phraseRepositoryProvider.future);
  yield* repository.watchPhrasesByStatus(PhraseStatus.registered);
});

final learnedPhrasesProvider = StreamProvider<List<Phrase>>((ref) async* {
  final repository = await ref.watch(phraseRepositoryProvider.future);
  yield* repository.watchPhrasesByStatus(PhraseStatus.learned);
});

final currentTimeProvider = StreamProvider<DateTime>((ref) async* {
  while (true) {
    final now = DateTime.now();
    yield now;
    await Future<void>.delayed(
      Duration(minutes: 1) -
          Duration(seconds: now.second, milliseconds: now.millisecond),
    );
  }
});

final testEligibilityProvider = Provider<AsyncValue<TestEligibility>>((ref) {
  final activePhrases = ref.watch(activePhrasesProvider);
  final testStartedDate = ref.watch(testStartedDateProvider);
  final currentTime = ref.watch(currentTimeProvider);

  if (activePhrases.hasError) {
    return AsyncValue<TestEligibility>.error(
      activePhrases.error!,
      activePhrases.stackTrace ?? StackTrace.current,
    );
  }
  if (testStartedDate.hasError) {
    return AsyncValue<TestEligibility>.error(
      testStartedDate.error!,
      testStartedDate.stackTrace ?? StackTrace.current,
    );
  }
  if (currentTime.hasError) {
    return AsyncValue<TestEligibility>.error(
      currentTime.error!,
      currentTime.stackTrace ?? StackTrace.current,
    );
  }
  if (!activePhrases.hasValue ||
      !testStartedDate.hasValue ||
      !currentTime.hasValue) {
    return const AsyncValue.loading();
  }

  return AsyncValue.data(
    getTestEligibility(
      activePhraseCount: activePhrases.requireValue.length,
      testStartedDate: testStartedDate.requireValue,
      now: currentTime.requireValue,
    ),
  );
});

enum TestBannerStatus {
  quietPeriod,
  passiveExposure,
  noActivePhrases,
  attempted,
  eligible,
}

class TestEligibility {
  const TestEligibility({
    required this.phase,
    required this.activePhraseCount,
    required this.status,
  });

  final AppOperationalPhase phase;
  final int activePhraseCount;
  final TestBannerStatus status;

  bool get canStartTest => status == TestBannerStatus.eligible;
}

TestEligibility getTestEligibility({
  required int activePhraseCount,
  required String? testStartedDate,
  required DateTime now,
}) {
  final phase = getCurrentPhase(now);
  final currentDate = getCurrentCycleDate(now);
  final TestBannerStatus status;
  if (activePhraseCount == 0) {
    status = TestBannerStatus.noActivePhrases;
  } else if (phase == AppOperationalPhase.quietPeriod) {
    status = TestBannerStatus.quietPeriod;
  } else if (phase == AppOperationalPhase.passiveExposure) {
    status = TestBannerStatus.passiveExposure;
  } else if (testStartedDate == currentDate) {
    status = TestBannerStatus.attempted;
  } else {
    status = TestBannerStatus.eligible;
  }

  return TestEligibility(
    phase: phase,
    activePhraseCount: activePhraseCount,
    status: status,
  );
}
