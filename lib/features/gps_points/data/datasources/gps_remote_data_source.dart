import 'dart:convert';

import 'package:serialization_app/core/network/api_handler.dart';
import 'package:serialization_app/core/network/endpoints.dart';
import 'package:serialization_app/core/network/models/api_exception.dart';
import 'package:serialization_app/core/protobuf_generated/gps.pb.dart';
import 'package:serialization_app/features/gps_points/data/models/gps_batch_result.dart';
import 'package:serialization_app/features/gps_points/data/models/gps_point_json_model.dart';

/// Remote data source for GPS batch endpoints (JSON and Protobuf).
class GpsRemoteDataSource {
  GpsRemoteDataSource({ApiHandler? apiHandler})
      : _api = apiHandler ?? ApiHandler();

  final ApiHandler _api;

  static const int defaultCount = 500;
  static const int defaultIntervalMs = 100;
  static const String defaultSessionId = 'default';
  static const String defaultDeviceId = 'mock-device';

  /// Fetches and parses a JSON GPS track from `GET /gps/batch`.
  Future<JsonBatchResult> fetchJsonBatch({
    int count = defaultCount,
    int intervalMs = defaultIntervalMs,
    String sessionId = defaultSessionId,
    String deviceId = defaultDeviceId,
  }) async {
    final response = await _api.getBytes(
      ApiEndpoints.gpsBatch,
      queryParameters: {
        'count': count,
        'intervalMs': intervalMs,
        'sessionId': sessionId,
        'deviceId': deviceId,
        'format': 'json',
      },
      accept: 'application/json',
    );

    final decoded = jsonDecode(utf8.decode(response.body));
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(
        statusCode: 0,
        message: 'Expected a JSON object for GET /gps/batch',
      );
    }

    final track = GpsTrackJsonModel.fromJson(decoded);
    final payloadBytes =
        _reportedBytes(response.headers) ?? response.body.length;

    return JsonBatchResult(track: track, payloadBytes: payloadBytes);
  }

  /// Fetches raw protobuf bytes and decodes them with [GpsTrack.fromBuffer].
  Future<ProtobufBatchResult> fetchProtobufBatch({
    int count = defaultCount,
    int intervalMs = defaultIntervalMs,
    String sessionId = defaultSessionId,
    String deviceId = defaultDeviceId,
  }) async {
    final response = await _api.getBytes(
      ApiEndpoints.gpsBatch,
      queryParameters: {
        'count': count,
        'intervalMs': intervalMs,
        'sessionId': sessionId,
        'deviceId': deviceId,
        'format': 'protobuf',
      },
      accept: 'application/x-protobuf',
    );

    final track = GpsTrack.fromBuffer(response.body);
    final payloadBytes =
        _reportedBytes(response.headers) ?? response.body.length;

    return ProtobufBatchResult(track: track, payloadBytes: payloadBytes);
  }

  int? _reportedBytes(Map<String, String> headers) {
    final raw = headers['x-payload-bytes'];
    if (raw == null) return null;
    return int.tryParse(raw);
  }
}
