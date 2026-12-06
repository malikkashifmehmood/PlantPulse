import 'package:flutter_test/flutter_test.dart';
import 'package:plantpulse/core/notifications/reminder_schedule_calculator.dart';

void main() {
  group('ReminderScheduleCalculator', () {
    test('does not schedule before a future start date', () {
      final result = ReminderScheduleCalculator.nextWeeklyOccurrence(
        start: DateTime(2026, 12, 9, 9),
        now: DateTime(2026, 12, 5, 10),
        weekday: DateTime.wednesday,
      );

      expect(result, DateTime.utc(2026, 12, 9, 9));
    });

    test('finds the next weekday when the start date is several weeks old', () {
      final result = ReminderScheduleCalculator.nextWeeklyOccurrence(
        start: DateTime(2026, 11, 4, 9),
        now: DateTime(2026, 12, 5, 10),
        weekday: DateTime.wednesday,
      );

      expect(result, DateTime.utc(2026, 12, 9, 9));
    });

    test('moves to next week when today scheduled time has passed', () {
      final result = ReminderScheduleCalculator.nextWeeklyOccurrence(
        start: DateTime(2026, 11, 25, 9),
        now: DateTime(2026, 12, 5, 10),
        weekday: DateTime.saturday,
      );

      expect(result, DateTime.utc(2026, 12, 12, 9));
    });

    test('keeps today when the scheduled time is still ahead', () {
      final result = ReminderScheduleCalculator.nextWeeklyOccurrence(
        start: DateTime(2026, 11, 25, 15),
        now: DateTime(2026, 12, 5, 10),
        weekday: DateTime.saturday,
      );

      expect(result, DateTime.utc(2026, 12, 5, 15));
    });

    test('rejects an invalid weekday', () {
      expect(
        () => ReminderScheduleCalculator.nextWeeklyOccurrence(
          start: DateTime(2026, 12, 1, 9),
          now: DateTime(2026, 12, 5, 10),
          weekday: 8,
        ),
        throwsArgumentError,
      );
    });
  });
}
