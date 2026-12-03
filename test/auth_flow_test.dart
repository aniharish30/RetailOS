import 'package:flutter_test/flutter_test.dart';
import 'package:retailos_app/core/network/api_client.dart';
import 'package:retailos_app/core/network/api_exception.dart';
import 'package:retailos_app/services/auth_service.dart';
import 'package:retailos_app/services/auth_session_service.dart';
import 'package:retailos_app/services/onboarding_service.dart';
import 'package:retailos_app/services/token_storage.dart';

import 'fake_backend.dart';

/// Builds a full session stack (ApiClient + AuthService +
/// OnboardingService + AuthSessionService) over the fake backend,
/// sharing one in-memory token storage.
(AuthSessionService, InMemoryTokenStorage) makeSession(FakeBackend fake) {
  final storage = InMemoryTokenStorage();
  final api = ApiClient(httpClient: fake.client, baseUrl: 'http://test');
  final auth = AuthService(api, storage);
  final onboarding = OnboardingService(api);
  return (AuthSessionService(auth, onboarding), storage);
}

void main() {
  group('registration', () {
    test('registers, stores tokens and routes to onboarding', () async {
      final fake = FakeBackend();
      final (session, storage) = makeSession(fake);

      await session.signUp(
        email: 'harish@retailos.in',
        password: 'password123',
        name: 'Harish Kumar',
      );

      expect(session.status, SessionStatus.needsOnboarding);
      expect(session.user?.email, 'harish@retailos.in');
      expect(await storage.readAccessToken(), 'access-1');
      expect(await storage.readRefreshToken(), 'refresh-1');
    });

    test('duplicate email surfaces the backend 409 message', () async {
      final fake = FakeBackend();
      final (session, _) = makeSession(fake);

      await expectLater(
        session.signUp(
          email: 'taken@retailos.in',
          password: 'password123',
          name: 'Harish Kumar',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 409)
              .having(
                (e) => e.message,
                'message',
                'An account with this email address already exists.',
              ),
        ),
      );
    });
  });

  group('login', () {
    test('login with a business routes to the dashboard state', () async {
      final fake = FakeBackend()..hasBusiness = true;
      final (session, _) = makeSession(fake);

      await session.signIn(
        email: 'harish@retailos.in',
        password: 'password123',
      );

      expect(session.status, SessionStatus.authenticated);
      expect(session.currentBusiness?.name, 'Apex Supermarket');
      expect(session.currentBranch?.name, 'Main Branch');
      expect(session.user?.firstName, 'Harish');
    });

    test('login without a business routes to onboarding', () async {
      final fake = FakeBackend();
      final (session, _) = makeSession(fake);

      await session.signIn(
        email: 'harish@retailos.in',
        password: 'password123',
      );

      expect(session.status, SessionStatus.needsOnboarding);
    });

    test('invalid credentials throw the backend 401 message', () async {
      final fake = FakeBackend();
      final (session, _) = makeSession(fake);

      await expectLater(
        session.signIn(email: 'harish@retailos.in', password: 'wrong-pass'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Invalid email or password.',
          ),
        ),
      );
    });

    test('connection failure throws a network ApiException', () async {
      final fake = FakeBackend()..online = false;
      final (session, _) = makeSession(fake);

      await expectLater(
        session.signIn(
          email: 'harish@retailos.in',
          password: 'password123',
        ),
        throwsA(
          isA<ApiException>().having((e) => e.isNetworkError, 'network', true),
        ),
      );
    });
  });

  group('session restoration (app restart)', () {
    test('no stored session restores as unauthenticated', () async {
      final fake = FakeBackend();
      final (session, _) = makeSession(fake);

      await session.restoreSession();

      expect(session.status, SessionStatus.unauthenticated);
      expect(session.user, isNull);
    });

    test('stored session is validated via /auth/me and restored', () async {
      final fake = FakeBackend()..hasBusiness = true;
      final (first, storage) = makeSession(fake);
      await first.signIn(email: 'harish@retailos.in', password: 'password123');

      // Simulate an app restart: a brand-new session service over the
      // same stored tokens.
      final api = ApiClient(httpClient: fake.client, baseUrl: 'http://test');
      final restarted = AuthSessionService(
        AuthService(api, storage),
        OnboardingService(api),
      );
      fake.calls.clear();

      await restarted.restoreSession();

      expect(restarted.status, SessionStatus.authenticated);
      expect(restarted.user?.email, 'harish@retailos.in');
      expect(fake.calls, ['GET /api/v1/auth/me']);
    });

    test('expired access token is refreshed during restoration', () async {
      final fake = FakeBackend()..hasBusiness = true;
      final (first, storage) = makeSession(fake);
      await first.signIn(email: 'harish@retailos.in', password: 'password123');

      fake.accessTokenExpired = true;

      final api = ApiClient(httpClient: fake.client, baseUrl: 'http://test');
      final restarted = AuthSessionService(
        AuthService(api, storage),
        OnboardingService(api),
      );

      await restarted.restoreSession();

      expect(restarted.status, SessionStatus.authenticated);
      expect(await storage.readAccessToken(), 'access-2');
    });

    test('revoked refresh token restores as unauthenticated', () async {
      final fake = FakeBackend()
        ..hasBusiness = true
        ..accessTokenExpired = true;
      final storage = InMemoryTokenStorage();
      await storage.saveTokens(
        accessToken: 'access-1',
        refreshToken: 'bad-refresh',
      );

      final api = ApiClient(httpClient: fake.client, baseUrl: 'http://test');
      final session = AuthSessionService(
        AuthService(api, storage),
        OnboardingService(api),
      );

      await session.restoreSession();

      expect(session.status, SessionStatus.unauthenticated);
      expect(await storage.readRefreshToken(), isNull);
    });

    test('unreachable server restores as unauthenticated with an error',
        () async {
      final fake = FakeBackend();
      final (session, storage) = makeSession(fake);
      await storage.saveTokens(
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
      );
      fake.online = false;

      await session.restoreSession();

      expect(session.status, SessionStatus.unauthenticated);
      expect(session.lastError, isNotNull);
    });
  });

  group('logout', () {
    test('revokes on the server and clears local tokens', () async {
      final fake = FakeBackend()..hasBusiness = true;
      final (session, storage) = makeSession(fake);
      await session.signIn(email: 'harish@retailos.in', password: 'password123');
      fake.calls.clear();

      await session.signOut();

      expect(fake.calls, contains('POST /api/v1/auth/logout'));
      expect(await storage.readAccessToken(), isNull);
      expect(await storage.readRefreshToken(), isNull);
      expect(session.status, SessionStatus.unauthenticated);
      expect(session.user, isNull);
    });
  });

  group('onboarding', () {
    test('creates the business and session becomes authenticated', () async {
      final fake = FakeBackend();
      final (session, _) = makeSession(fake);
      await session.signUp(
        email: 'harish@retailos.in',
        password: 'password123',
        name: 'Harish Kumar',
      );
      expect(session.status, SessionStatus.needsOnboarding);

      final result = await session.completeOnboarding(
        name: 'Apex Supermarket',
        category: 'Supermarket',
        branchName: 'Main Branch',
        branchLocation: 'Indiranagar, Bangalore',
        branchPhone: '+919845012345',
      );

      expect(result.business.name, 'Apex Supermarket');
      expect(result.branch.name, 'Main Branch');
      expect(result.membershipRole, 'OWNER');
      expect(session.status, SessionStatus.authenticated);
      expect(session.currentBusiness?.name, 'Apex Supermarket');
      expect(session.currentBranch?.name, 'Main Branch');
    });
  });
}
