import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:plantpulse/core/security/session_service.dart';
import 'package:plantpulse/core/storage/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SessionService', () {
    late SharedPreferences preferences;
    late LocalStorageService storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      preferences = await SharedPreferences.getInstance();
      storage = LocalStorageService(preferences);
    });

    test('starts a session for an authenticated user', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'session-user'),
        signedIn: true,
      );

      final session = SessionService(auth: auth, storage: storage);

      await session.startSession();

      expect(session.isSessionActive, isTrue);
      expect(
        storage.readString('security.session.last_activity.session-user'),
        isNotNull,
      );
    });

    test('rejects an authenticated user with no stored session', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'missing-session-user'),
        signedIn: true,
      );

      final session = SessionService(auth: auth, storage: storage);

      expect(await session.hasAuthenticatedSession(), isFalse);
      expect(session.isSessionActive, isFalse);
    });

    test('rejects an expired session', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'expired-session-user'),
        signedIn: true,
      );

      final oldTimestamp = DateTime.now()
          .subtract(const Duration(minutes: 31))
          .millisecondsSinceEpoch
          .toString();

      await storage.saveString(
        'security.session.last_activity.expired-session-user',
        oldTimestamp,
      );

      final session = SessionService(auth: auth, storage: storage);

      expect(await session.hasAuthenticatedSession(), isFalse);
      expect(
        storage.readString(
          'security.session.last_activity.expired-session-user',
        ),
        isNull,
      );
    });

    test('rejects malformed session timestamps', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'malformed-session-user'),
        signedIn: true,
      );

      await storage.saveString(
        'security.session.last_activity.malformed-session-user',
        'invalid-timestamp',
      );

      final session = SessionService(auth: auth, storage: storage);

      expect(await session.hasAuthenticatedSession(), isFalse);
    });

    test('does not apply authenticated session timeout to guests', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'guest-user', isAnonymous: true),
        signedIn: true,
      );

      final session = SessionService(auth: auth, storage: storage);

      expect(await session.validateOnResume(), isTrue);
      expect(session.isSessionActive, isFalse);
    });

    test('signs out an authenticated user when session is missing on resume',
        () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'resume-user'),
        signedIn: true,
      );

      final session = SessionService(auth: auth, storage: storage);

      final valid = await session.validateOnResume();

      expect(valid, isFalse);
      expect(auth.currentUser, isNull);
    });

    test('keeps a valid session active when app resumes', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'valid-resume-user'),
        signedIn: true,
      );

      final session = SessionService(auth: auth, storage: storage);

      await session.startSession();

      expect(await session.validateOnResume(), isTrue);
      expect(session.isSessionActive, isTrue);
    });
  });
}

