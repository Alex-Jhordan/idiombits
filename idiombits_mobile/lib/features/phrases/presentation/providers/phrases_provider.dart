import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/notification_scheduler_service.dart';
import '../../data/phrase_repository.dart';

final appDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final database = await AppDatabase.open();
  ref.onDispose(database.close);
  return database;
});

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

final testStartedDateProvider = StreamProvider<String?>((ref) async* {
  final repository = await ref.watch(phraseRepositoryProvider.future);
  yield* repository.watchTestStartedDate();
});
