import 'package:latlong2/latlong.dart';

/// Presentation-friendly result shared by both JSON and Protobuf screens.
class GpsFetchResult {
  const GpsFetchResult({
    required this.points,
    required this.payloadBytes,
    required this.deviceId,
    required this.sessionId,
    required this.pointCount,
  });

  /// Lat/lng pairs for the map (format-agnostic).
  final List<LatLng> points;
  final int payloadBytes;
  final String deviceId;
  final String sessionId;
  final int pointCount;
}
