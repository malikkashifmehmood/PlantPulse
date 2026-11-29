import 'package:firebase_auth/firebase_auth.dart';

import '../storage/local_storage_service.dart';
import 'session_service.dart';

class SecurityService {
  SecurityService({
    FirebaseAuth? auth,
    required LocalStorageService storage,
  }) : session = SessionService(auth: auth, storage: storage);

  final SessionService session;

  Future<void> recordUserActivity() {
    return session.markActivity();
  }

  Future<bool> validateSessionOnResume() {
    return session.validateOnResume();
  }

  Future<bool> isAuthenticated() {
    return session.hasAuthenticatedSession();
  }

  Future<void> startSession() {
    return session.startSession();
  }

  Future<void> endSession() {
    return session.endSession();
  }

  Future<void> signOut() {
    return session.logout();
  }
}
