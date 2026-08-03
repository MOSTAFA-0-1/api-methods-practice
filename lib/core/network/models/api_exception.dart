/// Uniform network error thrown by [ApiHandler] regardless of cause.
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.message,
    this.uri,
  });

  final int statusCode;
  final String message;
  final Uri? uri;

  @override
  String toString() {
    final target = uri == null ? '' : ' [$uri]';
    return 'ApiException($statusCode)$target: $message';
  }
}
