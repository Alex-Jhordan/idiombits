import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as tz;

import '../database/app_database.dart';
import '../../features/phrases/domain/phrase_status.dart';

class NotificationSchedulerService {
  NotificationSchedulerService(
    this._database, {
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String channelId = 'passive_phrase_exposure';
  static const String _channelName = 'Passive phrase exposure';
  static const String _channelDescription =
      'Silent reminders to review active phrases during the day.';
  static const String _payloadPrefix = 'idiombits-passive-v1';
  // Keep passive notification IDs in a range reserved for this scheduler.
  static const int _notificationIdPrefix = 0x40000000;
  static const int _maximumPhraseId = 0x3fffffff;
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    channelId,
    _channelName,
    description: _channelDescription,
    importance: Importance.low,
    playSound: false,
    enableVibration: false,
  );
  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.low,
      priority: Priority.low,
      playSound: false,
      enableVibration: false,
    ),
  );

  final AppDatabase _database;
  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _initialization;
  Future<void> _syncGate = Future<void>.value();

  Future<void> initialize() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    timezone_data.initializeTimeZones();
    await _refreshLocalTimezone();

    final initialized = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    if (initialized == false) {
      throw StateError('The local notifications plugin failed to initialize.');
    }

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(_channel);
  }

  Future<bool> requestPermissions() async {
    await initialize();
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) {
      return false;
    }

    final notificationsGranted =
        await androidPlugin.requestNotificationsPermission() ?? false;
    final exactAlarmsGranted =
        await androidPlugin.requestExactAlarmsPermission() ?? false;
    return notificationsGranted && exactAlarmsGranted;
  }

  Future<bool> arePermissionsGranted() async {
    await initialize();
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) {
      return false;
    }

    final notificationsGranted =
        await androidPlugin.areNotificationsEnabled() ?? false;
    final exactAlarmsGranted =
        await androidPlugin.canScheduleExactNotifications() ?? false;
    return notificationsGranted && exactAlarmsGranted;
  }

  Future<void> syncDaytimeNotifications(
    List<Phrase> activePhrases,
    DateTime now,
  ) async {
    await initialize();

    final previousSync = _syncGate;
    final releaseSync = Completer<void>();
    _syncGate = releaseSync.future;
    await previousSync;
    try {
      await _syncDaytimeNotifications(activePhrases, now);
    } finally {
      releaseSync.complete();
    }
  }

  Future<void> _syncDaytimeNotifications(
    List<Phrase> activePhrases,
    DateTime now,
  ) async {
    await _refreshLocalTimezone();
    final localNow = tz.TZDateTime.from(now, tz.local);
    final today = _formatDate(localNow);
    final active =
        activePhrases
            .where((phrase) => phrase.status == PhraseStatus.active)
            .toList()
          ..sort((left, right) {
            final creationOrder = left.createdAt.compareTo(right.createdAt);
            return creationOrder != 0
                ? creationOrder
                : left.id.compareTo(right.id);
          });
    final schedulablePhrases = active.take(5).toList();
    final phrasesById = {
      for (final phrase in schedulablePhrases) phrase.id: phrase,
    };
    final notificationIds = {
      for (final phrase in schedulablePhrases)
        phrase.id: _notificationIdForPhrase(phrase.id),
    };
    final pendingRequests = await _plugin.pendingNotificationRequests();
    final validPendingIds = <int>{};

    for (final request in pendingRequests) {
      final phraseId = _phraseIdForNotificationId(request.id);
      if (phraseId == null) {
        continue;
      }

      final phrase = phrasesById[phraseId];
      if (phrase == null) {
        await _plugin.cancel(id: request.id);
        continue;
      }

      final payload = _parsePayload(request.payload);
      if (payload?.date == today) {
        validPendingIds.add(request.id);
        if (phrase.lastNotificationScheduledDate != today) {
          final markerUpdated = await _persistScheduledDate(phrase.id, today);
          if (!markerUpdated) {
            await _plugin.cancel(id: request.id);
            validPendingIds.remove(request.id);
          }
        }
        continue;
      }

      await _plugin.cancel(id: request.id);
    }

    if (schedulablePhrases.isEmpty || localNow.hour >= 18) {
      return;
    }

    final phrasesToSchedule = schedulablePhrases.where((phrase) {
      final notificationId = notificationIds[phrase.id]!;
      return !validPendingIds.contains(notificationId) &&
          phrase.lastNotificationScheduledDate != today;
    }).toList();
    if (phrasesToSchedule.isEmpty) {
      return;
    }

    final startOfWindow = tz.TZDateTime(
      tz.local,
      localNow.year,
      localNow.month,
      localNow.day,
      9,
    );
    final endOfWindow = tz.TZDateTime(
      tz.local,
      localNow.year,
      localNow.month,
      localNow.day,
      17,
      55,
    );
    final earliestAllowed = localNow.add(const Duration(minutes: 5));
    final start = earliestAllowed.isAfter(startOfWindow)
        ? earliestAllowed
        : startOfWindow;
    if (start.isAfter(endOfWindow)) {
      return;
    }

    final scheduledTimes = distributeNotificationTimes(
      start,
      endOfWindow,
      phrasesToSchedule.length,
    );
    for (var index = 0; index < phrasesToSchedule.length; index++) {
      final phrase = phrasesToSchedule[index];
      final notificationId = notificationIds[phrase.id]!;
      await _plugin.zonedSchedule(
        id: notificationId,
        title: phrase.englishText,
        body: phrase.spanishText,
        scheduledDate: scheduledTimes[index],
        notificationDetails: _notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: _createPayload(today),
      );

      final markerUpdated = await _persistScheduledDate(phrase.id, today);
      if (!markerUpdated) {
        await _plugin.cancel(id: notificationId);
      }
    }
  }

  Future<void> _refreshLocalTimezone() async {
    final timezoneIdentifier =
        (await FlutterTimezone.getLocalTimezone()).identifier;
    tz.setLocalLocation(tz.getLocation(timezoneIdentifier));
  }

  Future<bool> _persistScheduledDate(int phraseId, String localDate) async {
    final updatedRows =
        await (_database.update(_database.phrases)..where(
              (phrase) =>
                  phrase.id.equals(phraseId) &
                  phrase.status.equalsValue(PhraseStatus.active),
            ))
            .write(
              PhrasesCompanion(lastNotificationScheduledDate: Value(localDate)),
            );
    return updatedRows == 1;
  }

  int _notificationIdForPhrase(int phraseId) {
    if (phraseId < 1 || phraseId > _maximumPhraseId) {
      throw RangeError.range(
        phraseId,
        1,
        _maximumPhraseId,
        'phraseId',
        'Phrase ID is outside the reserved passive-notification ID range.',
      );
    }
    return _notificationIdPrefix + phraseId;
  }

  int? _phraseIdForNotificationId(int notificationId) {
    if (notificationId <= _notificationIdPrefix ||
        notificationId > _notificationIdPrefix + _maximumPhraseId) {
      return null;
    }
    return notificationId - _notificationIdPrefix;
  }

  String _createPayload(String date) => '$_payloadPrefix|$date';

  _ScheduledNotificationPayload? _parsePayload(String? payload) {
    if (payload == null) {
      return null;
    }
    final parts = payload.split('|');
    if (parts.length != 2 || parts.first != _payloadPrefix) {
      return null;
    }
    return _ScheduledNotificationPayload(parts[1]);
  }

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

class _ScheduledNotificationPayload {
  const _ScheduledNotificationPayload(this.date);

  final String date;
}

List<tz.TZDateTime> distributeNotificationTimes(
  tz.TZDateTime start,
  tz.TZDateTime end,
  int count,
) {
  if (count < 1) {
    return const [];
  }
  if (count == 1) {
    return [
      start.add(
        Duration(microseconds: end.difference(start).inMicroseconds ~/ 2),
      ),
    ];
  }

  final totalMicroseconds = end.difference(start).inMicroseconds;
  return List.generate(
    count,
    (index) => start.add(
      Duration(microseconds: totalMicroseconds * index ~/ (count - 1)),
    ),
  );
}
