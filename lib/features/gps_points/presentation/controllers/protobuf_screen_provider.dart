import 'package:flutter/foundation.dart';
import 'package:serialization_app/features/gps_points/data/repositories/gps_repository.dart';
import 'package:serialization_app/features/gps_points/presentation/models/gps_screen_state.dart';

/// Protobuf screen: one `/gps/batch?format=protobuf` request on open, with timing.
///
/// Decodes via generated `GpsTrack.fromBuffer` inside the data layer.
class ProtobufScreenProvider extends ChangeNotifier {
  ProtobufScreenProvider({required GpsRepository repository})
      : _repository = repository;

  final GpsRepository _repository;

  GpsScreenState _state = const GpsScreenState(isLoading: true);
  GpsScreenState get state => _state;

  Future<void> load() async {
    _state = const GpsScreenState(isLoading: true);
    notifyListeners();

    final stopwatch = Stopwatch()..start();
    try {
      final result = await _repository.fetchProtobufTrack();
      stopwatch.stop();
      _state = GpsScreenState(
        points: result.points,
        responseTimeMs: stopwatch.elapsedMilliseconds,
        payloadBytes: result.payloadBytes,
        pointCount: result.pointCount,
      );
    } catch (e) {
      stopwatch.stop();
      _state = GpsScreenState(
        error: e.toString(),
        responseTimeMs: stopwatch.elapsedMilliseconds,
      );
    }
    notifyListeners();
  }
}
