import 'package:flutter_test/flutter_test.dart';
import 'package:plantpulse/core/models/plant_reminder.dart';

void main() {
  final scheduledAt = DateTime(2026, 12, 1, 9);
  final createdAt = DateTime(2026, 11, 27, 10);

  PlantReminder createReminder() {
    return PlantReminder(
      id: 'reminder-1',
      plantId: 'plant-1',
      plantName: 'Tomato',
      type: PlantReminderType.watering,
      title: 'Water tomato plant',
      notes: 'Check soil before watering.',
      scheduledAt: scheduledAt,
      createdAt: createdAt,
    );
  }

  group('PlantReminder', () {
    test('serializes and restores a reminder', () {
      final reminder = createReminder();

      final restored = PlantReminder.fromJson(reminder.toJson());

      expect(restored.id, reminder.id);
      expect(restored.plantId, reminder.plantId);
      expect(restored.plantName, reminder.plantName);
      expect(restored.type, reminder.type);
      expect(restored.title, reminder.title);
      expect(restored.notes, reminder.notes);
      expect(restored.scheduledAt, reminder.scheduledAt);
      expect(restored.createdAt, reminder.createdAt);
      expect(restored.isCompleted, isFalse);
      expect(restored.completedAt, isNull);
    });

    test('restores completed reminder details', () {
      final completedAt = DateTime(2026, 12, 1, 9, 30);

      final reminder = createReminder().copyWith(
        isCompleted: true,
        completedAt: completedAt,
      );

      final restored = PlantReminder.fromJson(reminder.toJson());

      expect(restored.isCompleted, isTrue);
      expect(restored.completedAt, completedAt);
    });

    test('supports all reminder types', () {
      for (final type in PlantReminderType.values) {
        final reminder = PlantReminder(
          id: 'reminder-${type.name}',
          plantId: 'plant-1',
          plantName: 'Tomato',
          type: type,
          title: 'Test reminder',
          scheduledAt: scheduledAt,
          createdAt: createdAt,
        );

        final restored = PlantReminder.fromJson(reminder.toJson());

        expect(restored.type, type);
      }
    });

    test('clears completion date when requested', () {
      final reminder = createReminder().copyWith(
        isCompleted: true,
        completedAt: scheduledAt,
      );

      final updated = reminder.copyWith(
        isCompleted: false,
        clearCompletedAt: true,
      );

      expect(updated.isCompleted, isFalse);
      expect(updated.completedAt, isNull);
    });

    test('rejects an unknown reminder type', () {
      final json = createReminder().toJson()..['type'] = 'unknown';

      expect(() => PlantReminder.fromJson(json), throwsFormatException);
    });

    test('rejects invalid reminder dates', () {
      final json = createReminder().toJson()..['scheduledAt'] = 'not-a-date';

      expect(() => PlantReminder.fromJson(json), throwsFormatException);
    });

    test('rejects missing required fields', () {
      expect(
        () => PlantReminder.fromJson({'id': 'reminder-1'}),
        throwsFormatException,
      );
    });
  });
}
