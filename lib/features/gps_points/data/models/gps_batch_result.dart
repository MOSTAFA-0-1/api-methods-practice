import 'package:serialization_app/core/protobuf_generated/gps.pb.dart';
import 'package:serialization_app/features/gps_points/data/models/gps_point_json_model.dart';

/// Result of a JSON `/gps/batch` fetch (request + parse already done).
class JsonBatchResult {
  const JsonBatchResult({
    required this.track,
    required this.payloadBytes,
  });

  final GpsTrackJsonModel track;
  final int payloadBytes;
}

/// Result of a Protobuf `/gps/batch` fetch (request + parse already done).
class ProtobufBatchResult {
  const ProtobufBatchResult({
    required this.track,
    required this.payloadBytes,
  });

  final GpsTrack track;
  final int payloadBytes;
}
