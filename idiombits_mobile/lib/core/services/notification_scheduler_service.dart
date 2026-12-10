import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationSchedulerService {
  NotificationSchedulerService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String channelId = 'passive_phrase_exposure';
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    channelId,
    'Passive phrase exposure',
    description: 'Silent reminders to review active phrases during the day.',
    importance: Importance.low,
    playSound: false,
    enableVibration: false,
  );

  final FlutterLocalNotificationsPlugin _plugin;

  Future<void> initialize() async {
    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: initializationSettings);

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(_channel);
  }

  Future<bool> requestPermissions() async {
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
}