import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Storage for the auth token pair.
///
/// Abstracted behind an interface so services can be unit tested with
/// [InMemoryTokenStorage] and so the platform implementation can change
/// without touching auth logic.
abstract class TokenStorage {
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });

  Future<String?> readAccessToken();
  Future<String?> readRefreshToken();
  Future<void> clear();
}

/// Production storage backed by flutter_secure_storage:
/// - Android: EncryptedSharedPreferences backed by the Keystore
/// - iOS/macOS: Keychain
/// - Windows/Linux: platform secure credential stores
/// - Web: flutter_secure_storage stores values in browser local storage.
///   That is the package's web implementation and is NOT encrypted at
///   rest by the OS; it is the standard option available to Flutter Web
///   today and is recorded here honestly rather than hidden.
class SecureTokenStorage implements TokenStorage {
  static const _accessTokenKey = 'retailos_access_token';
  static const _refreshTokenKey = 'retailos_refresh_token';

  final FlutterSecureStorage _storage;

  SecureTokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  @override
  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  @override
  Future<String?> readRefreshToken() => _storage.read(key: _refreshTokenKey);

  @override
  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }
}

/// In-memory storage for tests. Never used by the running app.
class InMemoryTokenStorage implements TokenStorage {
  String? _accessToken;
  String? _refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  @override
  Future<String?> readAccessToken() async => _accessToken;

  @override
  Future<String?> readRefreshToken() async => _refreshToken;

  @override
  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
  }
}
