import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiombits_mobile/core/database/app_database.dart';
import 'package:idiombits_mobile/core/services/notification_scheduler_service.dart';
import 'package:idiombits_mobile/features/phrases/domain/phrase_status.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const notificationChannel = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );
  const timezoneChannel = MethodChannel('flutter_timezone');

  late AppDatabase database;
  late List<MethodCall> notificationCalls;
  late List<Map<String, Object?>> pendingRequests;
  late List<int> cancelledIds;
  late String timezoneIdentifier;
  late bool failScheduling;
  late NotificationSchedulerService scheduler;

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    notificationCalls = [];
    pendingRequests = [];
    cancelledIds = [];
    timezoneIdentifier = 'America/Los_Angeles';
    failScheduling = false;
    database = AppDatabase.forTesting();

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(notificationChannel, (call) async {
      notificationCalls.add(call);
      switch (call.method) {
        case 'initialize':
          return true;
        case 'pendingNotificationRequests':
          return pendingRequests
              .map((request) => Map<String, Object?>.from(request))
              .toList();
        case 'zonedSchedule':
          if (failScheduling) {
            throw PlatformException(
              code: 'schedule_failed',
              message: 'Test scheduling failure',
            );
          }
          final arguments = Map<Object?, Object?>.from(call.arguments as Map);
          pendingRequests.add({
            'id': arguments['id']! as int,
            'title': arguments['title']! as String,
            'body': arguments['body']! as String,
            'payload': arguments['payload']! as String,
          });
          return null;
        case 'cancel':
          final arguments = Map<Object?, Object?>.from(call.arguments as Map);
          final id = arguments['id']! as int;
          cancelledIds.add(id);
          pendingRequests.removeWhere((request) => request['id'] == id);
          return null;
      }
      return null;
    });
    messenger.setMockMethodCallHandler(timezoneChannel, (call) async {
      return {'identifier': timezoneIdentifier};
    });

    scheduler = NotificationSchedulerService(database);
    await scheduler.initialize();
  });

  tearDown(() async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(notificationChannel, null);
    messenger.setMockMethodCallHandler(timezoneChannel, null);
    debugDefaultTargetPlatformOverride = null;
    await database.close();
  });

  test('schedules evenly and preserves same-day alerts', () async {
    final firstPhrase = await _insertActivePhrase(database, 'uno', 'one');
    final secondPhrase = await _insertActivePhrase(database, 'dos', 'two');
    final phrases = [firstPhrase, secondPhrase];
    final localNow = _futureLocalTime(
      'America/Los_Angeles',
      daysAhead: 1,
      hour: 9,
    );
    final now = localNow.toUtc();

    await scheduler.syncDaytimeNotifications(phrases, now);

    var scheduleCalls = notificationCalls
        .where((call) => call.method == 'zonedSchedule')
        .toList();
    expect(scheduleCalls, hasLength(2));
    final firstArguments = Map<Object?, Object?>.from(
      scheduleCalls.first.arguments as Map,
    );
    final secondArguments = Map<Object?, Object?>.from(
      scheduleCalls.last.arguments as Map,
    );
    expect(
      firstArguments['scheduledDateTimeISO8601'],
      tz.TZDateTime(
        localNow.location,
        localNow.year,
        localNow.month,
        localNow.day,
        9,
        5,
      ).toIso8601String(),
    );
    expect(
      secondArguments['scheduledDateTimeISO8601'],
      tz.TZDateTime(
        localNow.location,
        localNow.year,
        localNow.month,
        localNow.day,
        17,
        55,
      ).toIso8601String(),
    );
    final platformSpecifics = Map<Object?, Object?>.from(
      firstArguments['platformSpecifics']! as Map,
    );
    expect(
      platformSpecifics['channelId'],
      NotificationSchedulerService.channelId,
    );
    expect(
      platformSpecifics['scheduleMode'],
      AndroidScheduleMode.exactAllowWhileIdle.name,
    );
    final channelArguments = Map<Object?, Object?>.from(
      notificationCalls
              .singleWhere((call) => call.method == 'createNotificationChannel')
              .arguments
          as Map,
    );
    expect(channelArguments['id'], NotificationSchedulerService.channelId);
    expect(channelArguments['importance'], Importance.low.value);
    expect(channelArguments['playSound'], isFalse);
    expect(channelArguments['enableVibration'], isFalse);
    expect(
      (await database.select(database.phrases).get()).map(
        (phrase) => phrase.lastNotificationScheduledDate,
      ),
      [_formatDate(localNow), _formatDate(localNow)],
    );

    await scheduler.syncDaytimeNotifications(phrases, now);

    scheduleCalls = notificationCalls
        .where((call) => call.method == 'zonedSchedule')
        .toList();
    expect(scheduleCalls, hasLength(2));
    expect(cancelledIds, isEmpty);
  });

  test('never schedules more than five active phrases', () async {
    final phrases = <Phrase>[];
    for (var index = 1; index <= 7; index++) {
      phrases.add(
        await _insertActivePhrase(database, 'spanish $index', 'english $index'),
      );
    }
    final localNow = _futureLocalTime(
      'America/Los_Angeles',
      daysAhead: 1,
      hour: 9,
    );

    await scheduler.syncDaytimeNotifications(phrases, localNow.toUtc());

    expect(
      notificationCalls.where((call) => call.method == 'zonedSchedule'),
      hasLength(5),
    );
  });

  test('does not schedule at or after 18:00 local time', () async {
    final phrase = await _insertActivePhrase(database, 'uno', 'one');
    final localNow = _futureLocalTime(
      'America/Los_Angeles',
      daysAhead: 1,
      hour: 18,
    );

    await scheduler.syncDaytimeNotifications([phrase], localNow.toUtc());

    expect(
      notificationCalls.where((call) => call.method == 'zonedSchedule'),
      isEmpty,
    );
    expect(
      (await database.select(database.phrases).getSingle())
          .lastNotificationScheduledDate,
      isNull,
    );
  });

  test('preserves same-day alerts across timezone changes', () async {
    final phrase = await _insertActivePhrase(database, 'uno', 'one');
    final localNow = _futureLocalTime(
      'America/Los_Angeles',
      daysAhead: 1,
      hour: 9,
    );
    final now = localNow.toUtc();

    await scheduler.syncDaytimeNotifications([phrase], now);
    timezoneIdentifier = 'America/New_York';
    await scheduler.syncDaytimeNotifications([phrase], now);
    expect(
      notificationCalls.where((call) => call.method == 'zonedSchedule'),
      hasLength(1),
    );
    expect(cancelledIds, isEmpty);

    final nextDayInNewTimezone = _futureLocalTime(
      'America/New_York',
      daysAhead: 2,
      hour: 12,
    );
    await scheduler.syncDaytimeNotifications([
      phrase,
    ], nextDayInNewTimezone.toUtc());

    final scheduleCalls = notificationCalls
        .where((call) => call.method == 'zonedSchedule')
        .toList();
    expect(scheduleCalls, hasLength(2));
    final rescheduledArguments = Map<Object?, Object?>.from(
      scheduleCalls.last.arguments as Map,
    );
    expect(
      rescheduledArguments['scheduledDateTimeISO8601'],
      tz.TZDateTime(
        nextDayInNewTimezone.location,
        nextDayInNewTimezone.year,
        nextDayInNewTimezone.month,
        nextDayInNewTimezone.day,
        15,
      ).toIso8601String(),
    );
    expect(cancelledIds, [0x40000001]);
  });

  test('does not persist the date when scheduling fails', () async {
    final phrase = await _insertActivePhrase(database, 'uno', 'one');
    final localNow = _futureLocalTime(
      'America/Los_Angeles',
      daysAhead: 1,
      hour: 9,
    );
    failScheduling = true;

    await expectLater(
      scheduler.syncDaytimeNotifications([phrase], localNow.toUtc()),
      throwsA(isA<PlatformException>()),
    );

    expect(
      (await database.select(database.phrases).getSingle())
          .lastNotificationScheduledDate,
      isNull,
    );
  });

  test('cancels obsolete alerts without affecting other IDs', () async {
    final phrase = await _insertActivePhrase(database, 'uno', 'one');
    final localNow = _futureLocalTime(
      'America/Los_Angeles',
      daysAhead: 1,
      hour: 9,
    );

    await scheduler.syncDaytimeNotifications([phrase], localNow.toUtc());
    pendingRequests.add({
      'id': 42,
      'title': 'Other notification',
      'body': 'Keep this',
      'payload': null,
    });

    await scheduler.syncDaytimeNotifications([], localNow.toUtc());

    expect(cancelledIds, [0x40000001]);
    expect(pendingRequests.map((request) => request['id']), [42]);
  });
}

tz.TZDateTime _futureLocalTime(
  String timezoneIdentifier, {
  required int daysAhead,
  required int hour,
}) {
  final location = tz.getLocation(timezoneIdentifier);
  final localNow = tz.TZDateTime.from(DateTime.now(), location);
  return tz.TZDateTime(
    location,
    localNow.year,
    localNow.month,
    localNow.day + daysAhead,
    hour,
  );
}

String _formatDate(tz.TZDateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

Future<Phrase> _insertActivePhrase(
  AppDatabase database,
  String spanish,
  String english,
) async {
  final id = await database
      .into(database.phrases)
      .insert(
        PhrasesCompanion.insert(
          spanishText: spanish,
          englishText: english,
          status: PhraseStatus.active,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );
  return (await (database.select(
    database.phrases,
  )..where((phrase) => phrase.id.equals(id))).getSingle());
}
