import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/plant_reminder.dart';
import 'reminder_schedule_calculator.dart';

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

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

  Future<bool> areNotificationsEnabled() async {
    if (!Platform.isAndroid) return false;

    await initialize();

    final android = _android;
    if (android == null) return false;

    return await android.areNotificationsEnabled() ?? false;
  }

  Future<bool> requestPermission() async {
    if (!Platform.isAndroid) return false;

    await initialize();

    final android = _android;
    if (android == null) return false;

    final alreadyEnabled = await android.areNotificationsEnabled() ?? false;
    if (alreadyEnabled) return true;

    final granted = await android.requestNotificationsPermission();
    if (granted == true) return true;

    return await android.areNotificationsEnabled() ?? false;
  }

  Future<bool> canScheduleExactNotifications() async {
    if (!Platform.isAndroid) return false;

    await initialize();

    final android = _android;
    if (android == null) return false;

    try {
      return await android.canScheduleExactNotifications() ?? false;
    } catch (error) {
      debugPrint(
        'PLANTPULSE_NOTIFICATION: Exact-alarm permission check failed: $error',
      );
      return false;
    }
  }

  Future<bool> requestExactAlarmsPermission() async {
    if (!Platform.isAndroid) return false;

    await initialize();

    final android = _android;
    if (android == null) return false;

    if (await canScheduleExactNotifications()) return true;

    try {
      await android.requestExactAlarmsPermission();
      return await android.canScheduleExactNotifications() ?? false;
    } catch (error) {
      debugPrint(
        'PLANTPULSE_NOTIFICATION: Exact-alarm permission request failed: $error',
      );
      return false;
    }
  }

  Future<void> scheduleReminder(PlantReminder reminder) async {
    await initialize();

    // Remove previous schedules first. This also prevents duplicate alarms
    // when a reminder is edited or scheduled again.
    await cancelReminder(reminder.id);

    if (reminder.isCompleted || reminder.isPaused) {
      debugPrint('PLANTPULSE_NOTIFICATION: Reminder is completed or paused.');
      return;
    }

    if (reminder.repeatFrequency == PlantReminderFrequency.weekly &&
        reminder.repeatDays.isEmpty) {
      throw ArgumentError(
        'A weekly reminder must have at least one selected weekday.',
      );
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'plant_care_reminders',
        'Plant care reminders',
        channelDescription: 'Reminders for watering, treatment and plant care.',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );

    final exactAllowed = await canScheduleExactNotifications();

    final scheduleMode =
        exactAllowed
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle;

    final now = tz.TZDateTime.now(tz.local);
    final scheduledAt = tz.TZDateTime.from(reminder.scheduledAt, tz.local);

    try {
      switch (reminder.repeatFrequency) {
        case PlantReminderFrequency.none:
          if (!scheduledAt.isAfter(now)) {
            throw ArgumentError.value(
              reminder.scheduledAt,
              'scheduledAt',
              'Reminder must be scheduled for a future date and time.',
            );
          }

          await _notifications.zonedSchedule(
            id: _notificationId(reminder.id),
            title: reminder.title,
            body: 'Plant: ${reminder.plantName}',
            scheduledDate: scheduledAt,
            notificationDetails: details,
            androidScheduleMode: scheduleMode,
          );
          break;

        case PlantReminderFrequency.daily:
          final firstDailyOccurrence =
              scheduledAt.isAfter(now)
                  ? scheduledAt
                  : _nextDailyOccurrence(scheduledAt, now);

          await _notifications.zonedSchedule(
            id: _notificationId(reminder.id),
            title: reminder.title,
            body: 'Plant: ${reminder.plantName}',
            scheduledDate: firstDailyOccurrence,
            notificationDetails: details,
            androidScheduleMode: scheduleMode,
            matchDateTimeComponents: DateTimeComponents.time,
          );
          break;

        case PlantReminderFrequency.weekly:
          for (final weekday in reminder.repeatDays.toSet()) {
            if (weekday < DateTime.monday || weekday > DateTime.sunday) {
              throw ArgumentError.value(
                weekday,
                'repeatDays',
                'Weekday must be between 1 and 7.',
              );
            }

            final nextOccurrence = _nextWeeklyOccurrence(
              scheduledAt,
              now,
              weekday,
            );

            await _notifications.zonedSchedule(
              id: _weekdayNotificationId(reminder.id, weekday),
              title: reminder.title,
              body: 'Plant: ${reminder.plantName}',
              scheduledDate: nextOccurrence,
              notificationDetails: details,
              androidScheduleMode: scheduleMode,
              matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
            );
          }
          break;
      }

      final pending = await _notifications.pendingNotificationRequests();

      debugPrint('PLANTPULSE_NOTIFICATION: Scheduling succeeded.');
      debugPrint(
        'PLANTPULSE_NOTIFICATION: Frequency: '
        '${reminder.repeatFrequency.name}',
      );
      debugPrint(
        'PLANTPULSE_NOTIFICATION: Mode: '
        '${exactAllowed ? 'exactAllowWhileIdle' : 'inexactAllowWhileIdle'}',
      );
      debugPrint('PLANTPULSE_NOTIFICATION: Pending count: ${pending.length}');
      debugPrint('PLANTPULSE_NOTIFICATION: Scheduled reminder: ${reminder.id}');
    } catch (error, stackTrace) {
      // Do not leave a partially scheduled weekly reminder behind.
      await cancelReminder(reminder.id);

      debugPrint('PLANTPULSE_NOTIFICATION: Scheduling failed: $error');
      debugPrint('$stackTrace');
      rethrow;
    }
  }

  tz.TZDateTime _nextDailyOccurrence(
    tz.TZDateTime original,
    tz.TZDateTime now,
  ) {
    var candidate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      original.hour,
      original.minute,
    );

    if (!candidate.isAfter(now)) {
      candidate = tz.TZDateTime(
        tz.local,
        candidate.year,
        candidate.month,
        candidate.day + 1,
        candidate.hour,
        candidate.minute,
      );
    }

    return candidate;
  }

  tz.TZDateTime _nextWeeklyOccurrence(
    tz.TZDateTime start,
    tz.TZDateTime now,
    int weekday,
  ) {
    final next = ReminderScheduleCalculator.nextWeeklyOccurrence(
      start: start,
      now: now,
      weekday: weekday,
    );

    return tz.TZDateTime(
      tz.local,
      next.year,
      next.month,
      next.day,
      next.hour,
      next.minute,
    );
  }

  Future<void> cancelReminder(String reminderId) async {
    await initialize();

    await _notifications.cancel(id: _notificationId(reminderId));

    // Weekly reminders have one notification ID per weekday.
    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
      await _notifications.cancel(
        id: _weekdayNotificationId(reminderId, weekday),
      );
    }
  }

  int _weekdayNotificationId(String reminderId, int weekday) {
    return _notificationId('${reminderId}_weekday_$weekday');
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
