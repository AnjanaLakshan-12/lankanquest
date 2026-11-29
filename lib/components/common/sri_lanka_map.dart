import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Shared map boundary, including a small margin around the island.
class SriLankaMap extends StatelessWidget {
  const SriLankaMap({
    super.key,
    required this.mapController,
    required this.children,
    this.onTap,
    this.maxZoom = 14,
  });

  static final bounds = LatLngBounds(
    const LatLng(5.8, 79.5),
    const LatLng(9.9, 82.0),
  );

  final MapController mapController;
  final List<Widget> children;
  final TapCallback? onTap;
  final double maxZoom;

  static double minimumZoom(Size size) {
    const crs = Epsg3857();
    final northEast = crs.latLngToPoint(bounds.northEast, 0);
    final southWest = crs.latLngToPoint(bounds.southWest, 0);
    final scale = math.max(
      size.width / (northEast.x - southWest.x).abs(),
      size.height / (northEast.y - southWest.y).abs(),
    );
    // A slight inset avoids floating-point rejection at the exact boundary.
    return math.max(7.6, math.log(scale) / math.ln2 + 0.01);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final minZoom = minimumZoom(constraints.biggest);
      // flutter_map updates the viewport size without reapplying containment.
      // Recheck the camera after layout when rotating or resizing the window.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final camera = mapController.camera;
        mapController.move(camera.center, math.max(camera.zoom, minZoom));
      });
      return FlutterMap(
        mapController: mapController,
        options: MapOptions(
          initialCenter: bounds.center,
          initialZoom: minZoom,
          minZoom: minZoom,
          maxZoom: math.max(maxZoom, minZoom),
          cameraConstraint: CameraConstraint.contain(bounds: bounds),
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
          onTap: (position, point) {
            if (bounds.contains(point)) onTap?.call(position, point);
          },
        ),
        children: children,
      );
    },
  );
}
