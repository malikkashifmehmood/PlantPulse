import 'dart:convert';

import '../../../core/models/plant_reminder.dart';
import '../../../core/storage/local_storage_service.dart';
import '../../../core/storage/storage_keys.dart';

class PlantReminderRepository {
  PlantReminderRepository(this._storage);

  final LocalStorageService _storage;

  String _keyForScope(String scope) {
    final normalizedScope = scope.trim();

    if (normalizedScope.isEmpty) {
      throw ArgumentError.value(scope, 'scope', 'Must not be empty.');
    }

    return '${StorageKeys.cachedReminders}_'
        '${Uri.encodeComponent(normalizedScope)}';
  }

  List<PlantReminder> loadReminders(String scope) {
    final json = _storage.readString(_keyForScope(scope));

    if (json == null || json.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(json);

      if (decoded is! List) {
        throw const FormatException('Stored reminders must be a list.');
      }

      return decoded.map<PlantReminder>((item) {
          if (item is! Map) {
            throw const FormatException('Invalid reminder record.');
          }

          return PlantReminder.fromJson(Map<String, dynamic>.from(item));
        }).toList()
        ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    } catch (_) {
      throw const FormatException(
        'Saved reminder data is invalid or cannot be decoded.',
      );
    }
  }

  List<PlantReminder> loadForPlant(String scope, String plantId) {
    return loadReminders(
      scope,
    ).where((reminder) => reminder.plantId == plantId).toList();
  }

  Future<void> saveReminder(String scope, PlantReminder reminder) async {
    final reminders = loadReminders(scope);
    final index = reminders.indexWhere((item) => item.id == reminder.id);

    if (index == -1) {
      reminders.add(reminder);
    } else {
      reminders[index] = reminder;
    }

    reminders.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    final encoded = jsonEncode(reminders.map((item) => item.toJson()).toList());

    await _storage.saveString(_keyForScope(scope), encoded);
  }

  Future<void> deleteReminder(String scope, String reminderId) async {
    final reminders = loadReminders(scope)
      ..removeWhere((reminder) => reminder.id == reminderId);

    final encoded = jsonEncode(reminders.map((item) => item.toJson()).toList());

    await _storage.saveString(_keyForScope(scope), encoded);
  }

  Future<void> deleteForPlant(String scope, String plantId) async {
    final reminders = loadReminders(scope)
      ..removeWhere((reminder) => reminder.plantId == plantId);

    final encoded = jsonEncode(reminders.map((item) => item.toJson()).toList());

    await _storage.saveString(_keyForScope(scope), encoded);
  }
}
