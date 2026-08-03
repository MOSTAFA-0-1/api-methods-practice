import 'package:flutter/foundation.dart';
import 'package:serialization_app/features/gps_points/data/repositories/gps_repository.dart';
import 'package:serialization_app/features/gps_points/presentation/models/gps_screen_state.dart';

/// JSON screen: one `/gps/batch?format=json` request on open, with timing.
class JsonScreenProvider extends ChangeNotifier {
  JsonScreenProvider({required GpsRepository repository})
      : _repository = repository;

  final GpsRepository _repository;

  GpsScreenState _state = const GpsScreenState(isLoading: true);
  GpsScreenState get state => _state;

  Future<void> load() async {
    _state = const GpsScreenState(isLoading: true);
    notifyListeners();

    final stopwatch = Stopwatch()..start();
    try {
      final result = await _repository.fetchJsonTrack();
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
