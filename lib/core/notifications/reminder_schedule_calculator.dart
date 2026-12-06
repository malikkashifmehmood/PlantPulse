class ReminderScheduleCalculator {
  static DateTime nextWeeklyOccurrence({
    required DateTime start,
    required DateTime now,
    required int weekday,
  }) {
    if (weekday < DateTime.monday || weekday > DateTime.sunday) {
      throw ArgumentError.value(
        weekday,
        'weekday',
        'Weekday must be between 1 and 7.',
      );
    }

    // Use UTC calendar fields to avoid depending on the computer's timezone.
    // The notification service converts the result back to the app timezone.
    final startDate = DateTime.utc(
      start.year,
      start.month,
      start.day,
      start.hour,
      start.minute,
    );

    final currentDate = DateTime.utc(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
      now.second,
    );

    final daysUntil = (weekday - startDate.weekday) % 7;

    var candidate = DateTime.utc(
      startDate.year,
      startDate.month,
      startDate.day + daysUntil,
      startDate.hour,
      startDate.minute,
    );

    while (!candidate.isAfter(currentDate)) {
      candidate = DateTime.utc(
        candidate.year,
        candidate.month,
        candidate.day + 7,
        candidate.hour,
        candidate.minute,
      );
    }

    return candidate;
  }
}
