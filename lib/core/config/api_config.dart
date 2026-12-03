import 'package:flutter/foundation.dart';

/// API environment configuration for the RetailOS backend.
///
/// The base URL can be overridden per environment at build/run time:
///
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000
///
/// Defaults are chosen for the common development setups:
/// - Flutter Web (Chrome): the browser runs on the host machine, so the
///   backend is reachable at http://localhost:5000
/// - Android emulator: the emulator's virtual network maps 10.0.2.2 to
///   the host machine's localhost, so http://10.0.2.2:5000
/// - iOS simulator / desktop: http://localhost:5000
/// - Physical device: there is no universal default. Pass the host
///   machine's LAN IP explicitly with --dart-define=API_BASE_URL, e.g.
///   http://192.168.1.10:5000, and make sure the backend is listening on
///   the LAN and the phone is on the same network.
///
/// No secrets or database credentials ever belong in this file. The app
/// only talks to the REST API; the API owns the database credentials.
class ApiConfig {
  ApiConfig._();

  static const String _definedBaseUrl =
      String.fromEnvironment('API_BASE_URL');

  /// Base URL of the backend, without a trailing slash and without the
  /// /api prefix (paths passed to ApiClient include /api/...).
  static String get baseUrl {
    if (_definedBaseUrl.isNotEmpty) {
      return _definedBaseUrl.endsWith('/')
          ? _definedBaseUrl.substring(0, _definedBaseUrl.length - 1)
          : _definedBaseUrl;
    }

    if (kIsWeb) {
      return 'http://localhost:5000';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:5000';
      default:
        return 'http://localhost:5000';
    }
  }

  /// Timeout applied to every API request.
  static const Duration requestTimeout = Duration(seconds: 15);
}
