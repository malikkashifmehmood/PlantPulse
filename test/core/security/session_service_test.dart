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

    test('accepts an authenticated user without a stored session', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'missing-session-user'),
        signedIn: true,
      );

      final session = SessionService(auth: auth, storage: storage);

      expect(await session.hasAuthenticatedSession(), isTrue);
      expect(session.isSessionActive, isTrue);
    });

    test('accepts an authenticated user with an old session timestamp',
        () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'old-session-user'),
        signedIn: true,
      );

      final oldTimestamp = DateTime.now()
          .subtract(const Duration(days: 10))
          .millisecondsSinceEpoch
          .toString();

      await storage.saveString(
        'security.session.last_activity.old-session-user',
        oldTimestamp,
      );

      final session = SessionService(auth: auth, storage: storage);

      expect(await session.hasAuthenticatedSession(), isTrue);
      expect(session.isSessionActive, isTrue);
      expect(
        storage.readString(
          'security.session.last_activity.old-session-user',
        ),
        oldTimestamp,
      );
    });

    test('accepts an authenticated user with malformed old session data',
        () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'malformed-session-user'),
        signedIn: true,
      );

      await storage.saveString(
        'security.session.last_activity.malformed-session-user',
        'invalid-timestamp',
      );

      final session = SessionService(auth: auth, storage: storage);

      expect(await session.hasAuthenticatedSession(), isTrue);
      expect(session.isSessionActive, isTrue);
    });

    test('does not sign out guests when app resumes', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'guest-user', isAnonymous: true),
        signedIn: true,
      );

      final session = SessionService(auth: auth, storage: storage);

      expect(await session.validateOnResume(), isTrue);
      expect(auth.currentUser, isNotNull);
      expect(session.isSessionActive, isFalse);
    });

    test('does not sign out authenticated users when session is missing',
        () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'resume-user'),
        signedIn: true,
      );

      final session = SessionService(auth: auth, storage: storage);

      final valid = await session.validateOnResume();

      expect(valid, isTrue);
      expect(auth.currentUser, isNotNull);
    });

    test('keeps an authenticated user active when app resumes', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'valid-resume-user'),
        signedIn: true,
      );

      final session = SessionService(auth: auth, storage: storage);

      await session.startSession();

      expect(await session.validateOnResume(), isTrue);
      expect(session.isSessionActive, isTrue);
    });

    test('returns false when no Firebase user is signed in', () async {
      final auth = MockFirebaseAuth();

      final session = SessionService(auth: auth, storage: storage);

      expect(await session.hasAuthenticatedSession(), isFalse);
      expect(session.isSessionActive, isFalse);
    });

    test('explicit sign out ends Firebase authentication', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'logout-user'),
        signedIn: true,
      );

      final session = SessionService(auth: auth, storage: storage);

      await session.startSession();
      await session.logout();

      expect(auth.currentUser, isNull);
      expect(
        storage.readString('security.session.last_activity.logout-user'),
        isNull,
      );
    });
  });
}
