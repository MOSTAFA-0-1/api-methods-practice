/// Envelope returned by binary helpers so callers can read response headers
/// (e.g. `X-Payload-Bytes`, `X-Payload-Format`) alongside the body bytes.
class ApiResponse<T> {
  const ApiResponse({
    required this.statusCode,
    required this.headers,
    required this.body,
  });

  final int statusCode;
  final Map<String, String> headers;
  final T body;
}
