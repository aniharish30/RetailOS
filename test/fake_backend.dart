import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A fake RetailOS backend for tests, built on package:http's MockClient.
///
/// It reproduces the REAL backend response envelopes and shapes verified
/// against the Express controllers/services on the develop branch:
///
/// - register / login: data = { user: {...}, tokens: { accessToken, refreshToken } }
/// - refresh:          data = { accessToken, refreshToken } (flat)
/// - me:               data = the user object directly
/// - onboarding:       data = { business, membership, branch }
///
/// No real network or database is involved.
class FakeBackend {
  /// When false, every request throws an http.ClientException,
  /// simulating an unreachable server.
  bool online = true;

  /// Whether the "current" user already has a business (memberships).
  bool hasBusiness = false;

  /// When true, /auth/me rejects the access token with 401 until a
  /// refresh has happened, simulating an expired access token.
  bool accessTokenExpired = false;

  /// Ordered log of "METHOD path" for assertions.
  final List<String> calls = [];

  /// Authorization header of the most recent /auth/me call.
  String? lastMeAuthorization;

  http.Client get client => MockClient(_handle);

  Map<String, dynamic> _userJson() {
    return {
      'id': 'user-1',
      'email': 'harish@retailos.in',
      'name': 'Harish Kumar',
      'phone': '+919845012345',
      'isActive': true,
      'createdAt': '2026-12-01T00:00:00.000Z',
      'memberships': hasBusiness
          ? [
              {
                'id': 'mem-1',
                'role': 'OWNER',
                'isDefault': true,
                'business': {
                  'id': 'biz-1',
                  'name': 'Apex Supermarket',
                  'slug': 'apex-supermarket',
                  'category': 'Supermarket',
                  'currency': 'INR',
                  'branches': [
                    {
                      'id': 'branch-1',
                      'businessId': 'biz-1',
                      'name': 'Main Branch',
                      'code': 'BR-01',
                      'location': 'Indiranagar, Bangalore',
                      'phone': '+919845012345',
                      'isDefault': true,
                    },
                  ],
                },
              },
            ]
          : <dynamic>[],
    };
  }

  http.Response _json(int status, Map<String, dynamic> body) {
    return http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    );
  }

  http.Response _error(int status, String error, String message) {
    return _json(status, {
      'success': false,
      'error': error,
      'message': message,
    });
  }

  Future<http.Response> _handle(http.BaseRequest request) async {
    if (!online) {
      throw http.ClientException('Connection failed', request.url);
    }

    final req = request as http.Request;
    final path = req.url.path;
    calls.add('${req.method} $path');

    Map<String, dynamic> body = {};
    if (req.body.isNotEmpty) {
      final decoded = jsonDecode(req.body);
      if (decoded is Map<String, dynamic>) body = decoded;
    }

    switch ('${req.method} $path') {
      case 'POST /api/v1/auth/register':
        if (body['email'] == 'taken@retailos.in') {
          return _error(
            409,
            'Conflict',
            'An account with this email address already exists.',
          );
        }
        return _json(201, {
          'success': true,
          'message': 'Account registered successfully.',
          'data': {
            'user': _userJson(),
            'tokens': {
              'accessToken': 'access-1',
              'refreshToken': 'refresh-1',
            },
          },
        });

      case 'POST /api/v1/auth/login':
        if (body['password'] != 'password123') {
          return _error(
            401,
            'Unauthorized',
            'Invalid email or password.',
          );
        }
        return _json(200, {
          'success': true,
          'message': 'Authenticated successfully.',
          'data': {
            'user': _userJson(),
            'tokens': {
              'accessToken': 'access-1',
              'refreshToken': 'refresh-1',
            },
          },
        });

      case 'POST /api/v1/auth/refresh':
        if (body['refreshToken'] == 'bad-refresh') {
          return _error(
            401,
            'Unauthorized',
            'Refresh token was revoked or has already been used.',
          );
        }
        accessTokenExpired = false;
        // Real backend shape: flat tokens, no wrapper object.
        return _json(200, {
          'success': true,
          'message': 'Token refreshed successfully.',
          'data': {
            'accessToken': 'access-2',
            'refreshToken': 'refresh-2',
          },
        });

      case 'POST /api/v1/auth/logout':
        return _json(200, {
          'success': true,
          'message': 'Session ended successfully.',
        });

      case 'GET /api/v1/auth/me':
        lastMeAuthorization = req.headers['Authorization'];
        if (accessTokenExpired) {
          return _error(401, 'TokenExpired', 'Access token has expired.');
        }
        if (lastMeAuthorization == null ||
            !lastMeAuthorization!.startsWith('Bearer ')) {
          return _error(
            401,
            'Unauthorized',
            'Authentication token is missing or malformed.',
          );
        }
        return _json(200, {'success': true, 'data': _userJson()});

      case 'POST /api/v1/onboarding/business':
        hasBusiness = true;
        return _json(201, {
          'success': true,
          'message':
              'Business, owner membership, and default branch created successfully.',
          'data': {
            'business': {
              'id': 'biz-1',
              'name': body['name'],
              'slug': 'apex-supermarket',
              'category': body['category'],
              'currency': body['currency'] ?? 'INR',
              'createdAt': '2026-12-01T00:00:00.000Z',
            },
            'membership': {
              'id': 'mem-1',
              'role': 'OWNER',
              'isDefault': true,
            },
            'branch': {
              'id': 'branch-1',
              'businessId': 'biz-1',
              'name': body['branchName'] ?? 'Main Branch',
              'code': 'BR-01',
              'location': body['branchLocation'],
              'phone': body['branchPhone'],
              'isDefault': true,
            },
          },
        });

      case 'POST /api/v1/auth/change-password':
        return _json(200, {
          'success': true,
          'message': 'Password changed successfully.',
        });

      default:
        return _error(404, 'Not Found', 'Cannot ${req.method} $path');
    }
  }
}
