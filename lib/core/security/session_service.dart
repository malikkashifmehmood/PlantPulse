import 'package:firebase_auth/firebase_auth.dart';

import '../storage/local_storage_service.dart';

class SessionService {
  SessionService({
    required FirebaseAuth? auth,
    required LocalStorageService storage,
  }) : _auth = auth,
       _storage = storage;

  final FirebaseAuth? _auth;
  final LocalStorageService _storage;

  static const String _sessionPrefix = 'security.session.last_activity.';

  String _key(String uid) => '$_sessionPrefix$uid';

  Future<void> markActivity() async {
    final user = _auth?.currentUser;

    if (user == null || user.isAnonymous) return;

    await _storage.saveString(
      _key(user.uid),
      DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }

  Future<bool> hasAuthenticatedSession() async {
    final user = _auth?.currentUser;

    return user != null && !user.isAnonymous;
  }

  Future<bool> validateOnResume() async {
    final user = _auth?.currentUser;

    if (user == null || user.isAnonymous) {
      return true;
    }

    await markActivity();
    return true;
  }

  Future<void> startSession() async {
    await markActivity();
  }

  Future<void> endSession({String? uid}) async {
    final sessionUid = uid ?? _auth?.currentUser?.uid;

    if (sessionUid != null) {
      await _storage.remove(_key(sessionUid));
    }
  }

  Future<void> logout() async {
    final uid = _auth?.currentUser?.uid;

    try {
      await _auth?.signOut();

      // Remove only the session record, preserving application data.
      if (uid != null) {
        await _storage.remove(_key(uid));
      }
    } catch (_) {
      throw Exception('Unable to complete sign out securely.');
    }
  }

  bool get isSessionActive {
    final user = _auth?.currentUser;
    return user != null && !user.isAnonymous;
  }
}

