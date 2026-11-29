import '../../../core/storage/local_storage_service.dart';

class ReminderSettingsRepository {
  ReminderSettingsRepository(this._storage);

  final LocalStorageService _storage;

  String _keyForScope(String scope) {
    final normalizedScope = scope.trim();

    if (normalizedScope.isEmpty) {
      throw ArgumentError.value(scope, 'scope', 'Must not be empty.');
    }

    return 'plantpulse_reminders_enabled_'
        '${Uri.encodeComponent(normalizedScope)}';
  }

  String _permissionRequestedKeyForScope(String scope) {
    final normalizedScope = scope.trim();

    if (normalizedScope.isEmpty) {
      throw ArgumentError.value(scope, 'scope', 'Must not be empty.');
    }

    return 'plantpulse_notification_permission_requested_'
        '${Uri.encodeComponent(normalizedScope)}';
  }

  bool areRemindersEnabled(String scope) {
    return _storage.readString(_keyForScope(scope)) == 'true';
  }

  Future<void> setRemindersEnabled(String scope, bool enabled) async {
    await _storage.saveString(_keyForScope(scope), enabled.toString());
  }

  bool hasRequestedNotificationPermission(String scope) {
    return _storage.readString(_permissionRequestedKeyForScope(scope)) ==
        'true';
  }

  Future<void> setNotificationPermissionRequested(String scope) async {
    await _storage.saveString(_permissionRequestedKeyForScope(scope), 'true');
  }
}
