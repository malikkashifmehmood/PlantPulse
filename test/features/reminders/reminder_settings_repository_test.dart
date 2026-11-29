import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:plantpulse/core/storage/local_storage_service.dart';
import 'package:plantpulse/features/reminders/data/reminder_settings_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ReminderSettingsRepository', () {
    late SharedPreferences preferences;
    late ReminderSettingsRepository repository;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      preferences = await SharedPreferences.getInstance();

      repository = ReminderSettingsRepository(LocalStorageService(preferences));
    });

    test('reminders are disabled by default', () {
      expect(repository.areRemindersEnabled('guest'), isFalse);
    });

    test('enabled preference is persisted', () async {
      await repository.setRemindersEnabled('guest', true);

      expect(repository.areRemindersEnabled('guest'), isTrue);
    });

    test('disabled preference is persisted', () async {
      await repository.setRemindersEnabled('guest', true);
      await repository.setRemindersEnabled('guest', false);

      expect(repository.areRemindersEnabled('guest'), isFalse);
    });

    test('preferences are isolated between accounts', () async {
      await repository.setRemindersEnabled('user-a', true);

      expect(repository.areRemindersEnabled('user-a'), isTrue);
      expect(repository.areRemindersEnabled('user-b'), isFalse);
    });

    test('guest and signed-in preferences are isolated', () async {
      await repository.setRemindersEnabled('guest', true);

      expect(repository.areRemindersEnabled('guest'), isTrue);
      expect(repository.areRemindersEnabled('user-a'), isFalse);
    });

    test('empty account scope is rejected', () {
      expect(() => repository.areRemindersEnabled(' '), throwsArgumentError);
    });
  });
}
