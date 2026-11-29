import 'dart:async';
import 'dart:convert';

import '../storage/local_storage_service.dart';
import 'security_constants.dart';

class LoginAttemptGuard {
  LoginAttemptGuard({
    LocalStorageService? storage,
    String? accountKey,
  }) : _storage = storage,
       _storageKey = accountKey == null
           ? null
           : 'security.login_attempts.${accountKey.trim().toLowerCase()}';

  final LocalStorageService? _storage;
  final String? _storageKey;

  int _failedAttempts = 0;
  DateTime? _lockedUntil;
  Future<void> _pendingWrites = Future<void>.value();

  int get failedAttempts => _failedAttempts;

  bool get isLocked {
    final lockedUntil = _lockedUntil;

    if (lockedUntil == null) {
      return false;
    }

    if (DateTime.now().isBefore(lockedUntil)) {
      return true;
    }

    _lockedUntil = null;
    _failedAttempts = 0;
    _persist();
    return false;
  }

  Duration? get remainingLockout {
    final lockedUntil = _lockedUntil;

    if (lockedUntil == null || !isLocked) {
      return null;
    }

    return lockedUntil.difference(DateTime.now());
  }

  Future<void> initialize() async {
    if (_storage == null || _storageKey == null) {
      return;
    }

    try {
      final stored = _storage.readString(_storageKey);

      if (stored == null || stored.isEmpty) {
        return;
      }

      final data = jsonDecode(stored);

      if (data is! Map<String, dynamic>) {
        await _storage.remove(_storageKey);
        return;
      }

      final attempts = data['failedAttempts'];
      final lockedUntilMillis = data['lockedUntil'];

      if (attempts is! int ||
          attempts < 0 ||
          (lockedUntilMillis != null && lockedUntilMillis is! int)) {
        await _storage.remove(_storageKey);
        return;
      }

      _failedAttempts = attempts;
      _lockedUntil = lockedUntilMillis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(lockedUntilMillis);

      if (!isLocked && _failedAttempts >= SecurityConstants.maxLoginAttempts) {
        _failedAttempts = 0;
        await _storage.remove(_storageKey);
      }
    } catch (_) {
      _failedAttempts = 0;
      _lockedUntil = null;
    }
  }

  void recordFailedAttempt() {
    if (isLocked) {
      return;
    }

    _failedAttempts++;

    if (_failedAttempts >= SecurityConstants.maxLoginAttempts) {
      _lockedUntil = DateTime.now().add(
        SecurityConstants.loginLockoutDuration,
      );
    }

    _persist();
  }

  void recordSuccessfulLogin() {
    _failedAttempts = 0;
    _lockedUntil = null;
    _persist(clear: true);
  }

  void reset() {
    _failedAttempts = 0;
    _lockedUntil = null;
    _persist(clear: true);
  }

  void _persist({bool clear = false}) {
    if (_storage == null || _storageKey == null) {
      return;
    }

    _pendingWrites = _pendingWrites
        .catchError((_) {})
        .then((_) async {
          if (clear) {
            await _storage.remove(_storageKey);
            return;
          }

          final data = jsonEncode({
            'failedAttempts': _failedAttempts,
            'lockedUntil': _lockedUntil?.millisecondsSinceEpoch,
          });

          await _storage.saveString(_storageKey, data);
        });

    unawaited(_pendingWrites.catchError((_) {}));
  }
}

