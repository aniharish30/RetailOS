import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'api_exception.dart';

/// Supplies the current access token (or null when signed out).
typedef AccessTokenProvider = Future<String?> Function();

/// Attempts to refresh the token pair. Returns true when new tokens were
/// stored and the original request should be retried once.
typedef RefreshHandler = Future<bool> Function();

/// Centralized HTTP client for the RetailOS REST API.
///
/// Responsibilities:
/// - Builds URLs from [ApiConfig.baseUrl] (overridable for tests).
/// - JSON encodes request bodies and decodes the backend envelope
///   { success, message?, data } — callers receive the unwrapped `data`.
/// - Attaches `Authorization: Bearer <accessToken>` to authenticated
///   requests via [accessTokenProvider].
/// - On a 401 for an authenticated request, calls [refreshHandler] once
///   and retries the request once with the new token.
/// - Converts every failure into an [ApiException] whose message is safe
///   to show in the UI, including connectivity failures and timeouts.
///
/// The underlying [http.Client] is injectable so tests can use
/// package:http's MockClient — no real network is needed in unit tests.
class ApiClient {
  final http.Client _httpClient;
  final String baseUrl;
  final Duration requestTimeout;

  AccessTokenProvider? accessTokenProvider;
  RefreshHandler? refreshHandler;

  ApiClient({
    http.Client? httpClient,
    String? baseUrl,
    Duration? requestTimeout,
    this.accessTokenProvider,
    this.refreshHandler,
  })  : _httpClient = httpClient ?? http.Client(),
        baseUrl = baseUrl ?? ApiConfig.baseUrl,
        requestTimeout = requestTimeout ?? ApiConfig.requestTimeout;

  Future<Map<String, dynamic>> get(
    String path, {
    bool authenticated = true,
    Map<String, String>? headers,
  }) {
    return _request(
      'GET',
      path,
      authenticated: authenticated,
      headers: headers,
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
    Map<String, String>? headers,
  }) {
    return _request(
      'POST',
      path,
      body: body,
      authenticated: authenticated,
      headers: headers,
    );
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    required bool authenticated,
    Map<String, String>? headers,
    bool allowRefreshRetry = true,
  }) async {
    final requestHeaders = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (headers != null) ...headers,
    };

    if (authenticated && accessTokenProvider != null) {
      final token = await accessTokenProvider!();
      if (token != null && token.isNotEmpty) {
        requestHeaders['Authorization'] = 'Bearer $token';
      }
    }

    final uri = Uri.parse('$baseUrl$path');

    http.Response response;
    try {
      if (method == 'GET') {
        response = await _httpClient
            .get(uri, headers: requestHeaders)
            .timeout(requestTimeout);
      } else {
        response = await _httpClient
            .post(
              uri,
              headers: requestHeaders,
              body: body == null ? null : jsonEncode(body),
            )
            .timeout(requestTimeout);
      }
    } on TimeoutException {
      throw ApiException.timeout();
    } on http.ClientException catch (e) {
      throw ApiException.network(e);
    } catch (e) {
      // Platform transports surface connectivity failures with different
      // exception types (e.g. SocketException on mobile). Treat anything
      // that is not already an ApiException as a network failure.
      if (e is ApiException) rethrow;
      throw ApiException.network(e);
    }

    Map<String, dynamic>? envelope;
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          envelope = decoded;
        }
      } catch (_) {
        envelope = null;
      }
    }

    // Expired access token: refresh once, then retry the request once.
    if (response.statusCode == 401 &&
        authenticated &&
        allowRefreshRetry &&
        refreshHandler != null &&
        !path.contains('/auth/refresh')) {
      final refreshed = await refreshHandler!();
      if (refreshed) {
        return _request(
          method,
          path,
          body: body,
          authenticated: authenticated,
          headers: headers,
          allowRefreshRetry: false,
        );
      }
    }

    final success = envelope?['success'] == true;
    if (response.statusCode >= 400 || !success) {
      throw ApiException.fromEnvelope(response.statusCode, envelope);
    }

    final data = envelope?['data'];
    if (data is Map<String, dynamic>) {
      return data;
    }
    return <String, dynamic>{};
  }
}
