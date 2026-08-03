/// A single GPS fix deserialized from the JSON `/gps/batch` response.
class GpsPointJsonModel {
  const GpsPointJsonModel({
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.accuracy,
    required this.speed,
    required this.bearing,
    required this.timestampMs,
  });

  final double latitude;
  final double longitude;
  final double altitude;
  final double accuracy;
  final double speed;
  final double bearing;
  final int timestampMs;

  factory GpsPointJsonModel.fromJson(Map<String, dynamic> json) {
    return GpsPointJsonModel(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      altitude: (json['altitude'] as num).toDouble(),
      accuracy: (json['accuracy'] as num).toDouble(),
      speed: (json['speed'] as num).toDouble(),
      bearing: (json['bearing'] as num).toDouble(),
      timestampMs: (json['timestamp_ms'] as num).toInt(),
    );
  }
}

/// A batch of GPS points from the JSON `/gps/batch` response.
class GpsTrackJsonModel {
  const GpsTrackJsonModel({
    required this.points,
    required this.deviceId,
    required this.sessionId,
  });

  final List<GpsPointJsonModel> points;
  final String deviceId;
  final String sessionId;

  factory GpsTrackJsonModel.fromJson(Map<String, dynamic> json) {
    final rawPoints = json['points'] as List<dynamic>? ?? const [];
    return GpsTrackJsonModel(
      points: rawPoints
          .map((e) => GpsPointJsonModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      deviceId: json['device_id'] as String? ?? '',
      sessionId: json['session_id'] as String? ?? '',
    );
  }
}
