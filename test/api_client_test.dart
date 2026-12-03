import 'package:flutter_test/flutter_test.dart';
import 'package:retailos_app/core/network/api_client.dart';
import 'package:retailos_app/core/network/api_exception.dart';
import 'package:retailos_app/services/auth_service.dart';
import 'package:retailos_app/services/token_storage.dart';

import 'fake_backend.dart';

void main() {
  group('ApiClient', () {
    test('unwraps the data field of a success envelope', () async {
      final fake = FakeBackend();
      final api = ApiClient(httpClient: fake.client, baseUrl: 'http://test');

      final data = await api.post(
        '/api/v1/auth/login',
        authenticated: false,
        body: {'email': 'harish@retailos.in', 'password': 'password123'},
      );

      expect(data['user']['email'], 'harish@retailos.in');
      expect(data['tokens']['accessToken'], 'access-1');
    });

    test('throws ApiException carrying the server message on errors',
        () async {
      final fake = FakeBackend();
      final api = ApiClient(httpClient: fake.client, baseUrl: 'http://test');

      await expectLater(
        api.post(
          '/api/v1/auth/login',
          authenticated: false,
          body: {'email': 'harish@retailos.in', 'password': 'wrong'},
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.message, 'message', 'Invalid email or password.'),
        ),
      );
    });

    test('attaches the access token and refreshes + retries once on 401',
        () async {
      final fake = FakeBackend()..accessTokenExpired = true;
      final storage = InMemoryTokenStorage();
      await storage.saveTokens(
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
      );

      final api = ApiClient(httpClient: fake.client, baseUrl: 'http://test');
      // AuthService wires accessTokenProvider + refreshHandler.
      AuthService(api, storage);

      final data = await api.get('/api/v1/auth/me');

      expect(data['email'], 'harish@retailos.in');
      // The retry must carry the NEW access token from the refresh.
      expect(fake.lastMeAuthorization, 'Bearer access-2');
      expect(await storage.readAccessToken(), 'access-2');
      expect(await storage.readRefreshToken(), 'refresh-2');
      expect(
        fake.calls.where((c) => c == 'POST /api/v1/auth/refresh').length,
        1,
      );
      expect(fake.calls.where((c) => c == 'GET /api/v1/auth/me').length, 2);
    });

    test('surfaces connection failures as a network ApiException', () async {
      final fake = FakeBackend()..online = false;
      final api = ApiClient(httpClient: fake.client, baseUrl: 'http://test');

      await expectLater(
        api.post(
          '/api/v1/auth/login',
          authenticated: false,
          body: {'email': 'a@b.in', 'password': 'password123'},
        ),
        throwsA(
          isA<ApiException>().having((e) => e.isNetworkError, 'network', true),
        ),
      );
    });
  });
}
