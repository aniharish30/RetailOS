import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/auth_models.dart';
import 'token_storage.dart';

/// Talks to the backend auth endpoints:
///
/// - POST /api/v1/auth/register
/// - POST /api/v1/auth/login
/// - POST /api/v1/auth/refresh
/// - POST /api/v1/auth/logout
/// - GET  /api/v1/auth/me
/// - POST /api/v1/auth/change-password
///
/// Owns the token lifecycle: tokens are saved on register/login, the
/// ApiClient is wired so authenticated requests carry the access token
/// and a 401 triggers exactly one refresh + retry, and logout revokes
/// the refresh token on the server before clearing local storage.
class AuthService {
  final ApiClient api;
  final TokenStorage tokenStorage;

  AuthService(this.api, this.tokenStorage) {
    api.accessTokenProvider = tokenStorage.readAccessToken;
    api.refreshHandler = refreshTokens;
  }

  Future<AuthResult> register({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    final data = await api.post(
      '/api/v1/auth/register',
      authenticated: false,
      body: {
        'email': email,
        'password': password,
        'name': name,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      },
    );

    final result = AuthResult.fromData(data);
    await _saveTokens(result.tokens);
    return result;
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final data = await api.post(
      '/api/v1/auth/login',
      authenticated: false,
      body: {'email': email, 'password': password},
    );

    final result = AuthResult.fromData(data);
    await _saveTokens(result.tokens);
    return result;
  }

  /// Rotates the refresh token. Called by the ApiClient on a 401 and can
  /// be called directly. Returns false (and clears the session) when the
  /// stored refresh token is missing, revoked or expired.
  ///
  /// Note the backend's refresh response shape differs from login:
  /// data is { accessToken, refreshToken } directly, with no wrapper.
  Future<bool> refreshTokens() async {
    final refreshToken = await tokenStorage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      return false;
    }

    try {
      final data = await api.post(
        '/api/v1/auth/refresh',
        authenticated: false,
        body: {'refreshToken': refreshToken},
      );

      final tokens = AuthTokens.fromJson(data);
      if (tokens.accessToken.isEmpty || tokens.refreshToken.isEmpty) {
        return false;
      }

      await _saveTokens(tokens);
      return true;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await tokenStorage.clear();
      }
      return false;
    }
  }

  /// Revokes the session on the server (the backend logout endpoint
  /// revokes by the refresh token in the body; it is not behind the
  /// auth middleware) and always clears local tokens afterwards.
  Future<void> logout() async {
    final refreshToken = await tokenStorage.readRefreshToken();

    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await api.post(
          '/api/v1/auth/logout',
          authenticated: false,
          body: {'refreshToken': refreshToken},
        );
      }
    } catch (_) {
      // Local sign-out must succeed even if the server is unreachable;
      // the refresh token will expire on its own in that case.
    } finally {
      await tokenStorage.clear();
    }
  }

  /// GET /api/v1/auth/me — the current user with memberships, or an
  /// [ApiException] (401 when the session is gone, network error when
  /// the backend is unreachable).
  Future<AppUser> getCurrentUser() async {
    final data = await api.get('/api/v1/auth/me');
    return AppUser.fromJson(data);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await api.post(
      '/api/v1/auth/change-password',
      body: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  Future<bool> get hasStoredSession async {
    final refreshToken = await tokenStorage.readRefreshToken();
    return refreshToken != null && refreshToken.isNotEmpty;
  }

  Future<void> _saveTokens(AuthTokens tokens) {
    return tokenStorage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
  }
}
