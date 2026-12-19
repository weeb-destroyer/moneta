import 'dart:async';

import 'package:data/src/session/session_repository.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:test/test.dart';

import '../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  late MockGoTrueClient goTrueClient;
  late MockSupabaseSession supabaseSession;

  const sampleUser = supabase.User(
    id: 'uid-123',
    appMetadata: <String, dynamic>{},
    userMetadata: <String, dynamic>{
      'full_name': '  Alice Nguyen  ',
      'avatar_url': '  https://example.com/avatar.png  ',
    },
    aud: 'authenticated',
    email: '  alice@moneta.app  ',
    createdAt: '2026-12-19T00:00:00Z',
  );

  const minimalUser = supabase.User(
    id: 'uid-456',
    appMetadata: <String, dynamic>{},
    userMetadata: <String, dynamic>{'name': '   ', 'picture': ''},
    aud: 'authenticated',
    email: '   ',
    createdAt: '2026-12-19T00:00:00Z',
  );

  setUp(() {
    goTrueClient = MockGoTrueClient();
    supabaseSession = MockSupabaseSession();
  });

  group('signInWithGoogle', () {
    test('launches Google OAuth with platformDefault on web and maps current user when present', () async {
      supabase.OAuthProvider? capturedProvider;
      String? capturedRedirectTo;
      supabase.LaunchMode? capturedMode;
      Map<String, String>? capturedParams;
      final repository = SessionRepositoryImpl.forPlatform(
        goTrueClient,
        isWeb: true,
        webRedirectOrigin: 'http://localhost:8080',
        launchOAuth: (provider, {redirectTo, required authScreenLaunchMode, required queryParams}) async {
          capturedProvider = provider;
          capturedRedirectTo = redirectTo;
          capturedMode = authScreenLaunchMode;
          capturedParams = queryParams;
          return true;
        },
      );
      when(goTrueClient.currentUser).thenReturn(sampleUser);

      final result = await repository.signInWithGoogle().run();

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
      expect(capturedProvider, supabase.OAuthProvider.google);
      expect(capturedRedirectTo, 'http://localhost:8080');
      expect(capturedMode, supabase.LaunchMode.platformDefault);
      expect(capturedParams, const {'prompt': 'select_account'});
    });

    test('launches Google OAuth with externalApplication on non-web and returns pending session', () async {
      String? capturedRedirectTo;
      supabase.LaunchMode? capturedMode;
      final repository = SessionRepositoryImpl.forPlatform(
        goTrueClient,
        isWeb: false,
        launchOAuth: (provider, {redirectTo, required authScreenLaunchMode, required queryParams}) async {
          capturedRedirectTo = redirectTo;
          capturedMode = authScreenLaunchMode;
          return true;
        },
      );
      when(goTrueClient.currentUser).thenReturn(null);

      final result = await repository.signInWithGoogle().run();

      result.match(
        (failure) => fail('Expected a session, got $failure.'),
        (session) => expect(session, const Session(userId: '')),
      );
      expect(capturedRedirectTo, isNull);
      expect(capturedMode, supabase.LaunchMode.externalApplication);
    });

    test('maps launched=false to SessionSignInCancelledFailure', () async {
      final repository = SessionRepositoryImpl.forPlatform(
        goTrueClient,
        isWeb: true,
        launchOAuth: (_, {redirectTo, required authScreenLaunchMode, required queryParams}) async => false,
      );

      final result = await repository.signInWithGoogle().run();

      result.match(
        (failure) => expect(failure, isA<SessionSignInCancelledFailure>()),
        (_) => fail('Expected cancellation failure.'),
      );
    });

    test('maps user_banned AuthException to SessionUserDisabledFailure', () async {
      final repository = SessionRepositoryImpl.forPlatform(
        goTrueClient,
        isWeb: true,
        launchOAuth: (_, {redirectTo, required authScreenLaunchMode, required queryParams}) async =>
            throw const supabase.AuthException('User is banned', code: 'user_banned'),
      );

      final result = await repository.signInWithGoogle().run();

      result.match((failure) {
        expect(failure, isA<SessionUserDisabledFailure>());
        expect(failure.type, FailureType.custom);
      }, (_) => fail('Expected disabled-account failure.'));
    });

    for (final code in ['identity_already_exists', 'email_exists']) {
      test('maps $code AuthException to SessionAccountExistsWithDifferentCredentialFailure', () async {
        final repository = SessionRepositoryImpl.forPlatform(
          goTrueClient,
          isWeb: true,
          launchOAuth: (_, {redirectTo, required authScreenLaunchMode, required queryParams}) async =>
              throw supabase.AuthException('Conflict', code: code),
        );

        final result = await repository.signInWithGoogle().run();

        result.match((failure) {
          expect(failure, isA<SessionAccountExistsWithDifferentCredentialFailure>());
          expect(failure.type, FailureType.custom);
        }, (_) => fail('Expected provider-conflict failure.'));
      });
    }

    test('maps AuthRetryableFetchException to a network SessionDefaultFailure', () async {
      final repository = SessionRepositoryImpl.forPlatform(
        goTrueClient,
        isWeb: true,
        launchOAuth: (_, {redirectTo, required authScreenLaunchMode, required queryParams}) async =>
            throw supabase.AuthRetryableFetchException(message: 'Offline'),
      );

      final result = await repository.signInWithGoogle().run();

      result.match((failure) {
        expect(failure, isA<SessionDefaultFailure>());
        expect(failure.type, FailureType.network);
      }, (_) => fail('Expected network failure.'));
    });

    test('maps unmapped AuthException to unknown SessionDefaultFailure', () async {
      final repository = SessionRepositoryImpl.forPlatform(
        goTrueClient,
        isWeb: true,
        launchOAuth: (_, {redirectTo, required authScreenLaunchMode, required queryParams}) async =>
            throw const supabase.AuthException('Unexpected', code: 'unexpected_failure'),
      );

      final result = await repository.signInWithGoogle().run();

      result.match((failure) {
        expect(failure, isA<SessionDefaultFailure>());
        expect(failure.type, FailureType.unknown);
        expect(failure.debugMessage, contains('unexpected_failure'));
      }, (_) => fail('Expected default failure.'));
    });
  });

  group('getCurrent', () {
    test('returns null when no Supabase user is signed in', () async {
      final repository = SessionRepositoryImpl.forPlatform(goTrueClient, isWeb: true);
      when(goTrueClient.currentUser).thenReturn(null);

      final result = await repository.getCurrent().run();

      result.match((failure) => fail('Expected null session, got $failure.'), (session) => expect(session, isNull));
    });

    test('returns mapped Session and omits blank metadata fields', () async {
      final repository = SessionRepositoryImpl.forPlatform(goTrueClient, isWeb: true);
      when(goTrueClient.currentUser).thenReturn(minimalUser);

      final result = await repository.getCurrent().run();

      result.match(
        (failure) => fail('Expected current session, got $failure.'),
        (session) => expect(session, const Session(userId: 'uid-456')),
      );
    });
  });

  group('revoke', () {
    test('signs out of Supabase Auth and returns unit', () async {
      final repository = SessionRepositoryImpl.forPlatform(goTrueClient, isWeb: true);
      when(goTrueClient.signOut()).thenAnswer((_) async {});

      final result = await repository.revoke().run();

      result.match((failure) => fail('Expected sign-out success, got $failure.'), (value) => expect(value, unit));
      verify(goTrueClient.signOut()).called(1);
    });

    test('maps Supabase sign-out network error to network failure', () async {
      final repository = SessionRepositoryImpl.forPlatform(goTrueClient, isWeb: true);
      when(goTrueClient.signOut()).thenThrow(supabase.AuthRetryableFetchException(message: 'Offline'));

      final result = await repository.revoke().run();

      result.match((failure) {
        expect(failure, isA<SessionDefaultFailure>());
        expect(failure.type, FailureType.network);
      }, (_) => fail('Expected sign-out failure.'));
    });
  });

  group('watchStatus', () {
    test('maps onAuthStateChange events to authenticated and unauthenticated statuses', () async {
      final repository = SessionRepositoryImpl.forPlatform(goTrueClient, isWeb: true);
      when(goTrueClient.onAuthStateChange).thenAnswer(
        (_) => Stream<supabase.AuthState>.fromIterable([
          supabase.AuthState(supabase.AuthChangeEvent.signedIn, supabaseSession),
          const supabase.AuthState(supabase.AuthChangeEvent.signedOut, null),
        ]),
      );

      final events = await repository.watchStatus().toList();

      expect(events, hasLength(2));
      expect(events[0].getOrElse((_) => SessionStatus.unauthenticated), SessionStatus.authenticated);
      expect(events[1].getOrElse((_) => SessionStatus.authenticated), SessionStatus.unauthenticated);
    });

    test('maps stream errors to Left and continues emitting subsequent auth states', () async {
      final repository = SessionRepositoryImpl.forPlatform(goTrueClient, isWeb: true);
      final controller = StreamController<supabase.AuthState>();
      addTearDown(controller.close);
      when(goTrueClient.onAuthStateChange).thenAnswer((_) => controller.stream);
      final eventsFuture = repository.watchStatus().take(2).toList();

      controller
        ..addError(supabase.AuthRetryableFetchException(message: 'Stream error'))
        ..add(supabase.AuthState(supabase.AuthChangeEvent.signedIn, supabaseSession));
      final events = await eventsFuture;

      events[0].match((failure) {
        expect(failure, isA<SessionDefaultFailure>());
        expect(failure.type, FailureType.network);
      }, (_) => fail('Expected a stream failure.'));
      expect(events[1].getOrElse((_) => SessionStatus.unauthenticated), SessionStatus.authenticated);
    });
  });
}
