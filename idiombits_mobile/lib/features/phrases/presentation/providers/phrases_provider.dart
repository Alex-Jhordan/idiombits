import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/phrase_repository.dart';

final appDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final database = await AppDatabase.open();
  ref.onDispose(database.close);
  return database;
});

final testStartedDateProvider = StreamProvider<String?>((ref) async* {
  final database = await ref.watch(appDatabaseProvider.future);
  yield* PhraseRepository(database).watchTestStartedDate();
});
