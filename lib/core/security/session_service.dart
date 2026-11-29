import 'package:firebase_auth/firebase_auth.dart';

import '../storage/local_storage_service.dart';
import 'security_constants.dart';

class SessionService {
  SessionService({
    required FirebaseAuth? auth,
    required LocalStorageService storage,
  }) : _auth = auth,
       _storage = storage;

  final FirebaseAuth? _auth;
  final LocalStorageService _storage;

  static const String _sessionPrefix = 'security.session.last_activity.';

  DateTime? _lastActivity;
  String? _activeUid;

  String _key(String uid) => '$_sessionPrefix$uid';

  Future<void> markActivity() async {
    final user = _auth?.currentUser;

    if (user == null || user.isAnonymous) return;

    final now = DateTime.now();

    _activeUid = user.uid;
    _lastActivity = now;

    await _storage.saveString(
      _key(user.uid),
      now.millisecondsSinceEpoch.toString(),
    );
  }

  Future<bool> hasAuthenticatedSession() async {
    final user = _auth?.currentUser;

    if (user == null || user.isAnonymous) {
      return false;
    }

    try {
      final stored = _storage.readString(_key(user.uid));

      if (stored == null) {
        return false;
      }

      final timestamp = int.tryParse(stored);

      if (timestamp == null) {
        await endSession(uid: user.uid);
        return false;
      }

      final lastActivity = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final elapsed = DateTime.now().difference(lastActivity);

      if (elapsed.isNegative ||
          elapsed >= SecurityConstants.sessionTimeout) {
        await endSession(uid: user.uid);
        return false;
      }

      _activeUid = user.uid;
      _lastActivity = lastActivity;

      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> validateOnResume() async {
    final user = _auth?.currentUser;

    if (user == null || user.isAnonymous) {
      return true;
    }

    final valid = await hasAuthenticatedSession();

    if (!valid) {
      await logout();
      return false;
    }

    await markActivity();
    return true;
  }

  Future<void> startSession() async {
    final user = _auth?.currentUser;

    if (user == null || user.isAnonymous) return;

    final now = DateTime.now();

    _activeUid = user.uid;
    _lastActivity = now;

    await _storage.saveString(
      _key(user.uid),
      now.millisecondsSinceEpoch.toString(),
    );
  }

  Future<void> endSession({String? uid}) async {
    final sessionUid = uid ?? _activeUid ?? _auth?.currentUser?.uid;

    _lastActivity = null;
    _activeUid = null;

    if (sessionUid != null) {
      await _storage.remove(_key(sessionUid));
    }
  }

  Future<void> logout() async {
    final uid = _activeUid ?? _auth?.currentUser?.uid;

    try {
      await _auth?.signOut();
      await endSession(uid: uid);
    } catch (_) {
      throw Exception('Unable to complete sign out securely.');
    }
  }

  bool get isSessionActive {
    final lastActivity = _lastActivity;

    if (lastActivity == null) return false;

    final elapsed = DateTime.now().difference(lastActivity);

    return !elapsed.isNegative &&
        elapsed < SecurityConstants.sessionTimeout;
  }
}
