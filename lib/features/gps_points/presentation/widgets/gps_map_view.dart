import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Top-half map showing parsed GPS points as a polyline + markers.
class GpsMapView extends StatefulWidget {
  const GpsMapView({
    super.key,
    required this.points,
    this.accentColor = const Color(0xFF1565C0),
  });

  final List<LatLng> points;
  final Color accentColor;

  @override
  State<GpsMapView> createState() => _GpsMapViewState();
}

class _GpsMapViewState extends State<GpsMapView> {
  final MapController _mapController = MapController();

  @override
  void didUpdateWidget(covariant GpsMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.points.isNotEmpty &&
        widget.points.length != oldWidget.points.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fitBounds());
    }
  }

  void _fitBounds() {
    if (widget.points.isEmpty) return;
    try {
      final bounds = LatLngBounds.fromPoints(widget.points);
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(40),
        ),
      );
    } catch (_) {
      // Map may not be ready yet.
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    final center = points.isNotEmpty
        ? points[points.length ~/ 2]
        : const LatLng(37.7749, -122.4194);

    // Subsample markers so dense tracks stay readable.
    final markerStep =
        points.length <= 40 ? 1 : (points.length / 40).ceil();
    final markers = <Marker>[
      for (var i = 0; i < points.length; i += markerStep)
        Marker(
          point: points[i],
          width: 10,
          height: 10,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: widget.accentColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
            ),
          ),
        ),
    ];

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 14,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        onMapReady: () {
          if (points.isNotEmpty) _fitBounds();
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.serialization_app',
        ),
        if (points.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: points,
                color: widget.accentColor.withValues(alpha: 0.75),
                strokeWidth: 3,
              ),
            ],
          ),
        if (markers.isNotEmpty) MarkerLayer(markers: markers),
      ],
    );
  }
}
