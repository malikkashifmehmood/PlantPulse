import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:plantpulse/core/models/plant_reminder.dart';
import 'package:plantpulse/core/storage/local_storage_service.dart';
import 'package:plantpulse/features/reminders/data/plant_reminder_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late LocalStorageService storage;
  late PlantReminderRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    preferences = await SharedPreferences.getInstance();
    storage = LocalStorageService(preferences);
    repository = PlantReminderRepository(storage);
  });

  PlantReminder createReminder({
    String id = 'reminder-1',
    String plantId = 'plant-1',
    DateTime? scheduledAt,
  }) {
    return PlantReminder(
      id: id,
      plantId: plantId,
      plantName: 'Tomato',
      type: PlantReminderType.watering,
      title: 'Water tomato plant',
      scheduledAt: scheduledAt ?? DateTime(2026, 12, 1, 9),
      createdAt: DateTime(2026, 11, 27, 10),
    );
  }

  group('PlantReminderRepository', () {
    test('returns an empty list when no reminders exist', () {
      expect(repository.loadReminders('user-1'), isEmpty);
    });

    test('saves and loads a reminder', () async {
      final reminder = createReminder();

      await repository.saveReminder('user-1', reminder);

      final reminders = repository.loadReminders('user-1');

      expect(reminders, hasLength(1));
      expect(reminders.first.id, reminder.id);
      expect(reminders.first.plantId, reminder.plantId);
      expect(reminders.first.title, reminder.title);
    });

    test('sorts reminders by scheduled time', () async {
      final later = createReminder(
        id: 'later',
        scheduledAt: DateTime(2026, 12, 3),
      );
      final earlier = createReminder(
        id: 'earlier',
        scheduledAt: DateTime(2026, 12, 1),
      );

      await repository.saveReminder('user-1', later);
      await repository.saveReminder('user-1', earlier);

      final reminders = repository.loadReminders('user-1');

      expect(reminders.map((item) => item.id).toList(), ['earlier', 'later']);
    });

    test('updates an existing reminder instead of duplicating it', () async {
      final reminder = createReminder();

      await repository.saveReminder('user-1', reminder);
      await repository.saveReminder(
        'user-1',
        reminder.copyWith(title: 'Water after checking the soil'),
      );

      final reminders = repository.loadReminders('user-1');

      expect(reminders, hasLength(1));
      expect(reminders.first.title, 'Water after checking the soil');
    });

    test('loads reminders for one plant only', () async {
      await repository.saveReminder(
        'user-1',
        createReminder(id: 'one', plantId: 'plant-1'),
      );
      await repository.saveReminder(
        'user-1',
        createReminder(id: 'two', plantId: 'plant-2'),
      );

      final reminders = repository.loadForPlant('user-1', 'plant-1');

      expect(reminders, hasLength(1));
      expect(reminders.first.id, 'one');
    });

    test('deletes one reminder without deleting others', () async {
      await repository.saveReminder('user-1', createReminder(id: 'one'));
      await repository.saveReminder('user-1', createReminder(id: 'two'));

      await repository.deleteReminder('user-1', 'one');

      final reminders = repository.loadReminders('user-1');

      expect(reminders, hasLength(1));
      expect(reminders.first.id, 'two');
    });

    test('deletes all reminders belonging to one plant', () async {
      await repository.saveReminder(
        'user-1',
        createReminder(id: 'one', plantId: 'plant-1'),
      );
      await repository.saveReminder(
        'user-1',
        createReminder(id: 'two', plantId: 'plant-1'),
      );
      await repository.saveReminder(
        'user-1',
        createReminder(id: 'three', plantId: 'plant-2'),
      );

      await repository.deleteForPlant('user-1', 'plant-1');

      final reminders = repository.loadReminders('user-1');

      expect(reminders, hasLength(1));
      expect(reminders.first.id, 'three');
    });

    test('keeps reminders isolated between user scopes', () async {
      await repository.saveReminder('user-1', createReminder());

      expect(repository.loadReminders('user-1'), hasLength(1));
      expect(repository.loadReminders('user-2'), isEmpty);
    });

    test('rejects an empty user scope', () {
      expect(() => repository.loadReminders('  '), throwsArgumentError);
    });
  });
}
