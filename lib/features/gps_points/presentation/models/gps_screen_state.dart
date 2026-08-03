import 'package:latlong2/latlong.dart';

/// Shared loading / metrics state for a single GPS data screen.
class GpsScreenState {
  const GpsScreenState({
    this.isLoading = false,
    this.error,
    this.points = const [],
    this.responseTimeMs,
    this.payloadBytes,
    this.pointCount,
  });

  final bool isLoading;
  final String? error;
  final List<LatLng> points;
  final int? responseTimeMs;
  final int? payloadBytes;
  final int? pointCount;

  static const String devToolsNote =
      'Open Flutter DevTools (CPU Profiler + Memory) while this screen is open '
      'to isolate CPU and heap usage for this format. Use pushReplacement '
      'navigation so the previous screen is disposed.';
}
