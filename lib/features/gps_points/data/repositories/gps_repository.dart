import 'package:latlong2/latlong.dart';
import 'package:serialization_app/features/gps_points/data/datasources/gps_remote_data_source.dart';
import 'package:serialization_app/features/gps_points/data/models/gps_fetch_result.dart';

/// Concrete GPS repository — single class (no abstract / impl split).
///
/// Talks to [GpsRemoteDataSource] and maps both formats into [GpsFetchResult].
class GpsRepository {
  GpsRepository({GpsRemoteDataSource? remoteDataSource})
      : _remote = remoteDataSource ?? GpsRemoteDataSource();

  final GpsRemoteDataSource _remote;

  Future<GpsFetchResult> fetchJsonTrack({
    int count = GpsRemoteDataSource.defaultCount,
  }) async {
    final result = await _remote.fetchJsonBatch(count: count);
    return GpsFetchResult(
      points: result.track.points
          .map((p) => LatLng(p.latitude, p.longitude))
          .toList(),
      payloadBytes: result.payloadBytes,
      deviceId: result.track.deviceId,
      sessionId: result.track.sessionId,
      pointCount: result.track.points.length,
    );
  }

  Future<GpsFetchResult> fetchProtobufTrack({
    int count = GpsRemoteDataSource.defaultCount,
  }) async {
    final result = await _remote.fetchProtobufBatch(count: count);
    return GpsFetchResult(
      points: result.track.points
          .map((p) => LatLng(p.latitude, p.longitude))
          .toList(),
      payloadBytes: result.payloadBytes,
      deviceId: result.track.deviceId,
      sessionId: result.track.sessionId,
      pointCount: result.track.points.length,
    );
  }
}
