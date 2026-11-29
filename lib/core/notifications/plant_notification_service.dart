import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/plant_reminder.dart';

class PlantNotificationService {
  PlantNotificationService();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );

    await _notifications.initialize(settings: settings);

    _initialized = true;
  }

  Future<bool> areNotificationsEnabled() async {
    await initialize();

    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (android == null) return false;

    return await android.areNotificationsEnabled() ?? false;
  }

  Future<bool> requestPermission() async {
    await initialize();

    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (android == null) return false;

    final alreadyEnabled = await android.areNotificationsEnabled() ?? false;

    if (alreadyEnabled) return true;

    final granted = await android.requestNotificationsPermission();

    if (granted == true) return true;

    return await android.areNotificationsEnabled() ?? false;
  }

  Future<void> scheduleReminder(PlantReminder reminder) async {
    await initialize();

    if (reminder.isCompleted) {
      await cancelReminder(reminder.id);
      return;
    }

    final now = tz.TZDateTime.now(tz.local);
    final scheduledAt = tz.TZDateTime.from(reminder.scheduledAt, tz.local);

    if (!scheduledAt.isAfter(now)) {
      throw ArgumentError.value(
        reminder.scheduledAt,
        'scheduledAt',
        'Reminder must be scheduled for a future date and time.',
      );
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'plant_care_reminders',
        'Plant care reminders',
        channelDescription:
            'Reminders for watering, treatment and plant care.',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );

    try {
      await _notifications.zonedSchedule(
        id: _notificationId(reminder.id),
        title: reminder.title,
        body: 'Plant: ${reminder.plantName}',
        scheduledDate: scheduledAt,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );

      final pending = await _notifications.pendingNotificationRequests();

      debugPrint('PLANTPULSE_NOTIFICATION: Scheduling succeeded.');
      debugPrint('PLANTPULSE_NOTIFICATION: Pending count: ${pending.length}');
      debugPrint(
        'PLANTPULSE_NOTIFICATION: Pending IDs: '
        '${pending.map((item) => item.id).toList()}',
      );
      debugPrint(
        'PLANTPULSE_NOTIFICATION: Scheduled time: $scheduledAt',
      );
    } catch (error, stackTrace) {
      debugPrint('PLANTPULSE_NOTIFICATION: Scheduling failed: $error');
      debugPrint('$stackTrace');
      rethrow;
    }
  }

  Future<void> cancelReminder(String reminderId) async {
    await initialize();
    await _notifications.cancel(id: _notificationId(reminderId));
  }

  int _notificationId(String reminderId) {
    var hash = 0x811c9dc5;

    for (final unit in reminderId.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }

    return hash;
  }
}
