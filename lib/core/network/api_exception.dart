/// An error returned by, or caused by calling, the RetailOS API.
///
/// The backend error envelope is:
///   { "success": false, "error": "<ErrorName>", "message": "<human readable>" }
///
/// [message] is always safe to show to the user: for server errors it is
/// the backend's own message; for transport failures it is a friendly
/// connectivity message created by the API client.
class ApiException implements Exception {
  /// HTTP status code, or null for transport failures (no response).
  final int? statusCode;

  /// Backend error name (e.g. "ValidationError"), "NetworkError" for
  /// connectivity failures, or "TimeoutError" for timeouts.
  final String error;

  /// Human-readable message, safe to display in the UI.
  final String message;

  const ApiException({
    required this.error,
    required this.message,
    this.statusCode,
  });

  factory ApiException.fromEnvelope(int statusCode, Map<String, dynamic>? body) {
    final serverError = body?['error']?.toString();
    final serverMessage = body?['message']?.toString();
    return ApiException(
      statusCode: statusCode,
      error: serverError ?? 'HttpError',
      message: (serverMessage != null && serverMessage.isNotEmpty)
          ? serverMessage
          : 'Request failed with status $statusCode.',
    );
  }

  factory ApiException.network(Object cause) {
    return const ApiException(
      error: 'NetworkError',
      message:
          'Cannot reach the RetailOS server. Check that the backend is running and that you are connected, then try again.',
    );
  }

  factory ApiException.timeout() {
    return const ApiException(
      error: 'TimeoutError',
      message: 'The server took too long to respond. Please try again.',
    );
  }

  bool get isUnauthorized => statusCode == 401;
  bool get isNetworkError => error == 'NetworkError';
  bool get isTimeout => error == 'TimeoutError';

  @override
  String toString() => 'ApiException($statusCode, $error): $message';
}
