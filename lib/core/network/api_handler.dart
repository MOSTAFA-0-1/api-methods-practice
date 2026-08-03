import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:serialization_app/core/network/models/api_exception.dart';
import 'package:serialization_app/core/network/models/api_response.dart';

import 'endpoints.dart';

/// Shared HTTP client: base URL, headers, status checks, JSON and binary GETs.
class ApiHandler {
  ApiHandler({
    http.Client? client,
    String? baseUrl,
    Duration timeout = const Duration(seconds: 30),
    Map<String, String>? defaultHeaders,
  })  : _client = client ?? http.Client(),
        _baseUrl = _stripTrailingSlash(baseUrl ?? ApiEndpoints.baseUrl),
        _timeout = timeout,
        _defaultHeaders = {
          'Accept': 'application/json',
          // Required for the Vercel deployment protection gate.
          'x-vercel-protection-bypass': 'UDrQ0mrBwP8UsaNtWn8awXWWnnKUCvX8',
          ...?defaultHeaders,
        };

  final http.Client _client;
  final String _baseUrl;
  final Duration _timeout;
  final Map<String, String> _defaultHeaders;

  /// GET a JSON body and decode it to `Map` / `List`.
  Future<dynamic> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final response = await _send(
      'GET',
      path,
      queryParameters: queryParameters,
      headers: headers,
      accept: 'application/json',
    );
    return _decodeJson(response);
  }

  /// GET raw bytes — used for protobuf-encoded responses.
  Future<ApiResponse<Uint8List>> getBytes(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    String accept = 'application/x-protobuf',
  }) async {
    final response = await _send(
      'GET',
      path,
      queryParameters: queryParameters,
      headers: headers,
      accept: accept,
    );
    return ApiResponse<Uint8List>(
      statusCode: response.statusCode,
      headers: response.headers,
      body: response.bodyBytes,
    );
  }

  void dispose() => _client.close();

  Future<http.Response> _send(
    String method,
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    String? accept,
    String? body,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final mergedHeaders = <String, String>{
      ..._defaultHeaders,
      'Accept': ?accept,
      ...?headers,
    };

    try {
      final request = http.Request(method, uri)..headers.addAll(mergedHeaders);
      if (body != null) request.body = body;

      final streamed = await _client.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          statusCode: response.statusCode,
          message: _extractErrorMessage(response),
          uri: uri,
        );
      }
      return response;
    } on TimeoutException {
      throw ApiException(
        statusCode: 0,
        message: 'Request timed out after ${_timeout.inSeconds}s',
        uri: uri,
      );
    } on ApiException {
      rethrow;
    } catch (error) {
      throw ApiException(
        statusCode: 0,
        message: 'Network error: $error',
        uri: uri,
      );
    }
  }

  Uri _buildUri(String path, Map<String, dynamic>? query) {
    final full = path.startsWith('http') ? path : '$_baseUrl$path';
    final base = Uri.parse(full);
    if (query == null || query.isEmpty) return base;
    return base.replace(
      queryParameters: {
        ...base.queryParameters,
        for (final entry in query.entries)
          if (entry.value != null) entry.key: entry.value.toString(),
      },
    );
  }

  dynamic _decodeJson(http.Response response) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } on FormatException catch (error) {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Malformed JSON response: ${error.message}',
        uri: response.request?.url,
      );
    }
  }

  String _extractErrorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map && decoded['error'] is String) {
        return decoded['error'] as String;
      }
    } catch (_) {
      // Not JSON — fall through to raw body.
    }
    return response.body.isEmpty
        ? 'HTTP ${response.statusCode}'
        : response.body;
  }

  static String _stripTrailingSlash(String url) {
    if (url.endsWith('/')) return url.substring(0, url.length - 1);
    return url;
  }
}
