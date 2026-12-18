import 'dart:async';

import 'package:data/src/session/session_repository.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';
import 'package:test/test.dart';

import '../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  late MockFirebaseAuth firebaseAuth;
  late MockFirebaseUserCredential credential;
  late MockFirebaseUser firebaseUser;
  late SessionRepositoryImpl webRepository;
  late SessionRepositoryImpl nativeRepository;

  setUp(() {
    firebaseAuth = MockFirebaseAuth();
    credential = MockFirebaseUserCredential();
    firebaseUser = MockFirebaseUser();
    webRepository = SessionRepositoryImpl.forPlatform(firebaseAuth, isWeb: true);
    nativeRepository = SessionRepositoryImpl.forPlatform(firebaseAuth, isWeb: false);
  });

  group('signInWithGoogle', () {
    test('uses signInWithPopup on web and maps normalized Firebase user fields', () async {
      when(firebaseUser.uid).thenReturn('uid-123');
      when(firebaseUser.email).thenReturn('  alice@moneta.app  ');
      when(firebaseUser.displayName).thenReturn('  Alice Nguyen  ');
      when(firebaseUser.photoURL).thenReturn('  https://example.com/avatar.png  ');
      when(credential.user).thenReturn(firebaseUser);
      when(firebaseAuth.signInWithPopup(any)).thenAnswer((_) async => credential);

      final result = await webRepository.signInWithGoogle().run();

      result.match((failure) => fail('Expected a session, got $failure.'), (session) {
        expect(
          session,
          const Session(
            userId: 'uid-123',
            email: 'alice@moneta.app',
            displayName: 'Alice Nguyen',
            photoUrl: 'https://example.com/avatar.png',
          ),
        );
      });
      final provider = verify(firebaseAuth.signInWithPopup(captureAny)).captured.single;
      expect(provider, isA<firebase_auth.GoogleAuthProvider>());
      expect((provider as firebase_auth.GoogleAuthProvider).parameters['prompt'], 'select_account');
      verifyNever(firebaseAuth.signInWithProvider(any));
    });

    test('uses signInWithProvider on non-web platforms and omits blank profile fields', () async {
      when(firebaseUser.uid).thenReturn('uid-456');
      when(firebaseUser.email).thenReturn('   ');
      when(firebaseUser.displayName).thenReturn('');
      when(firebaseUser.photoURL).thenReturn(null);
      when(credential.user).thenReturn(firebaseUser);
      when(firebaseAuth.signInWithProvider(any)).thenAnswer((_) async => credential);

      final result = await nativeRepository.signInWithGoogle().run();

      result.match((failure) => fail('Expected a session, got $failure.'), (session) {
        expect(session, const Session(userId: 'uid-456'));
      });
      verify(firebaseAuth.signInWithProvider(any)).called(1);
      verifyNever(firebaseAuth.signInWithPopup(any));
    });

    test('fails with default failure when credential contains no user', () async {
      when(credential.user).thenReturn(null);
      when(firebaseAuth.signInWithPopup(any)).thenAnswer((_) async => credential);

      final result = await webRepository.signInWithGoogle().run();

      result.match((failure) {
        expect(failure, isA<SessionDefaultFailure>());
        expect(failure.type, FailureType.unknown);
      }, (_) => fail('Expected sign-in failure when user is null.'));
    });

    for (final code in ['popup-closed-by-user', 'cancelled-popup-request', 'web-context-cancelled']) {
      test('maps Firebase error code $code to SessionSignInCancelledFailure', () async {
        when(firebaseAuth.signInWithPopup(any)).thenThrow(firebase_auth.FirebaseAuthException(code: code));

        final result = await webRepository.signInWithGoogle().run();

        result.match(
          (failure) => expect(failure, isA<SessionSignInCancelledFailure>()),
          (_) => fail('Expected cancellation failure.'),
        );
      });
    }

    for (final (code, expectedType) in <(String, Type)>[
      ('popup-blocked', SessionPopupBlockedFailure),
      ('user-disabled', SessionUserDisabledFailure),
      ('account-exists-with-different-credential', SessionAccountExistsWithDifferentCredentialFailure),
    ]) {
      test('maps Firebase error code $code to $expectedType', () async {
        when(firebaseAuth.signInWithPopup(any)).thenThrow(firebase_auth.FirebaseAuthException(code: code));

        final result = await webRepository.signInWithGoogle().run();

        result.match((failure) {
          expect(failure.runtimeType, expectedType);
          expect(failure.type, FailureType.custom);
        }, (_) => fail('Expected mapped Firebase failure.'));
      });
    }

    test('maps network-request-failed to a network SessionDefaultFailure', () async {
      when(
        firebaseAuth.signInWithPopup(any),
      ).thenThrow(firebase_auth.FirebaseAuthException(code: 'network-request-failed', message: 'Offline'));

      final result = await webRepository.signInWithGoogle().run();

      result.match((failure) {
        expect(failure, isA<SessionDefaultFailure>());
        expect(failure.type, FailureType.network);
      }, (_) => fail('Expected network failure.'));
    });

    test('maps unmapped FirebaseAuthException to unknown SessionDefaultFailure', () async {
      when(
        firebaseAuth.signInWithPopup(any),
      ).thenThrow(firebase_auth.FirebaseAuthException(code: 'internal-error', message: 'Unexpected'));

      final result = await webRepository.signInWithGoogle().run();

      result.match((failure) {
        expect(failure, isA<SessionDefaultFailure>());
        expect(failure.type, FailureType.unknown);
        expect(failure.debugMessage, contains('internal-error'));
      }, (_) => fail('Expected default failure.'));
    });
  });

  group('getCurrent', () {
    test('returns null when no Firebase user is signed in', () async {
      when(firebaseAuth.currentUser).thenReturn(null);

      final result = await webRepository.getCurrent().run();

      result.match((failure) => fail('Expected null session, got $failure.'), (session) => expect(session, isNull));
    });

    test('returns mapped Session when a Firebase user is signed in', () async {
      when(firebaseUser.uid).thenReturn('uid-789');
      when(firebaseUser.email).thenReturn('user@moneta.app');
      when(firebaseUser.displayName).thenReturn('Moneta Member');
      when(firebaseUser.photoURL).thenReturn(null);
      when(firebaseAuth.currentUser).thenReturn(firebaseUser);

      final result = await webRepository.getCurrent().run();

      result.match(
        (failure) => fail('Expected current session, got $failure.'),
        (session) =>
            expect(session, const Session(userId: 'uid-789', email: 'user@moneta.app', displayName: 'Moneta Member')),
      );
    });
  });

  group('revoke', () {
    test('signs out of Firebase Auth and returns unit', () async {
      when(firebaseAuth.signOut()).thenAnswer((_) async {});

      final result = await webRepository.revoke().run();

      result.match((failure) => fail('Expected sign-out success, got $failure.'), (value) => expect(value, unit));
      verify(firebaseAuth.signOut()).called(1);
    });

    test('maps Firebase sign-out network error to network failure', () async {
      when(
        firebaseAuth.signOut(),
      ).thenThrow(firebase_auth.FirebaseAuthException(code: 'network-request-failed', message: 'Offline'));

      final result = await webRepository.revoke().run();

      result.match((failure) {
        expect(failure, isA<SessionDefaultFailure>());
        expect(failure.type, FailureType.network);
      }, (_) => fail('Expected sign-out failure.'));
    });
  });

  group('watchStatus', () {
    test('maps authStateChanges users to authenticated and unauthenticated statuses', () async {
      when(
        firebaseAuth.authStateChanges(),
      ).thenAnswer((_) => Stream<firebase_auth.User?>.fromIterable([firebaseUser, null]));

      final events = await webRepository.watchStatus().toList();

      expect(events, hasLength(2));
      expect(events[0].getOrElse((_) => SessionStatus.unauthenticated), SessionStatus.authenticated);
      expect(events[1].getOrElse((_) => SessionStatus.authenticated), SessionStatus.unauthenticated);
    });

    test('maps stream errors to Left and continues emitting subsequent auth states', () async {
      final controller = StreamController<firebase_auth.User?>();
      addTearDown(controller.close);
      when(firebaseAuth.authStateChanges()).thenAnswer((_) => controller.stream);
      final eventsFuture = webRepository.watchStatus().take(2).toList();

      controller
        ..addError(firebase_auth.FirebaseAuthException(code: 'network-request-failed', message: 'Stream error'))
        ..add(firebaseUser);
      final events = await eventsFuture;

      events[0].match((failure) {
        expect(failure, isA<SessionDefaultFailure>());
        expect(failure.type, FailureType.network);
      }, (_) => fail('Expected a stream failure.'));
      expect(events[1].getOrElse((_) => SessionStatus.unauthenticated), SessionStatus.authenticated);
    });
  });
}
