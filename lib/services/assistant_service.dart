import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/chat_message.dart';

/// Talks to the backend AI Assistant endpoints:
///
/// - GET  /api/v1/assistant/status
/// - POST /api/v1/assistant/chat
///
/// Both endpoints require authentication and a verified business
/// membership on the server, so every call sends the access token
/// (handled by ApiClient) plus the current business id in the
/// `x-business-id` header — the same tenant pattern the purchases API
/// uses. The server re-verifies membership; the header alone grants
/// nothing.
class AssistantService {
  final ApiClient api;

  AssistantService(this.api);

  /// True when the assistant is configured and reachable. Any failure
  /// (offline, not configured, not a member) is reported as false so
  /// the UI can show the assistant as unavailable instead of crashing.
  Future<bool> checkAvailable({required String businessId}) async {
    try {
      final data = await api.get(
        '/api/v1/assistant/status',
        headers: {'x-business-id': businessId},
      );
      return data['available'] == true;
    } catch (_) {
      return false;
    }
  }

  /// Sends one message and returns the assistant's reply text.
  /// Throws an ApiException with a user-safe message on failure.
  ///
  /// Server errors (5xx) are always re-mapped to a generic friendly
  /// message here — except 503, whose backend message is authored for
  /// users ("not configured on the server"). Raw server text for other
  /// 5xx responses is never shown in the chat, whatever the backend
  /// sent, so internal details can never leak into the UI.
  Future<String> sendMessage({
    required String message,
    required String businessId,
    String? screen,
    String? branchId,
    List<ChatMessage> history = const [],
  }) async {
    final Map<String, dynamic> data;
    try {
      data = await api.post(
        '/api/v1/assistant/chat',
        headers: {'x-business-id': businessId},
        body: {
          'message': message,
          if (screen != null) 'screen': screen,
          if (branchId != null) 'branchId': branchId,
          'history': history.map((m) => m.toHistoryJson()).toList(),
        },
      );
    } on ApiException catch (e) {
      if (e.statusCode != null && e.statusCode! >= 500 && e.statusCode != 503) {
        throw const ApiException(
          error: 'ServerError',
          message: 'Something went wrong on the server. Please try again.',
        );
      }
      rethrow;
    }

    final reply = data['reply']?.toString();
    if (reply == null || reply.isEmpty) {
      throw StateError('The assistant returned an empty response.');
    }
    return reply;
  }
}
