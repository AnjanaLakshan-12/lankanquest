import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:lankanquest/components/common/sri_lanka_map.dart';

void main() {
  for (final size in [const Size(390, 700), const Size(1000, 500)]) {
    testWidgets('map stays inside Sri Lanka at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final controller = MapController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: SriLankaMap(mapController: controller, children: const []),
        ),
      );
      void expectContained() {
        final visible = controller.camera.visibleBounds;
        // Visible tile bounds are rounded to pixels by flutter_map.
        expect(
          visible.north,
          lessThanOrEqualTo(SriLankaMap.bounds.north + 0.01),
        );
        expect(
          visible.south,
          greaterThanOrEqualTo(SriLankaMap.bounds.south - 0.01),
        );
        expect(visible.east, lessThanOrEqualTo(SriLankaMap.bounds.east + 0.01));
        expect(
          visible.west,
          greaterThanOrEqualTo(SriLankaMap.bounds.west - 0.01),
        );
      }

      expectContained();
      // Attempts to jump to India or zoom out to the world stay in bounds.
      controller.move(const LatLng(28.6, 77.2), 2);
      await tester.pump();
      expectContained();
      controller.move(const LatLng(6.9, 79.9), 12);
      await tester.pump();
      expect(controller.camera.zoom, 12);
      expectContained();
      await tester.drag(find.byType(FlutterMap), const Offset(3000, 3000));
      await tester.pumpAndSettle();
      expectContained();
      tester.view.physicalSize = Size(size.height, size.width);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expectContained();
      controller.move(SriLankaMap.bounds.center, 2);
      await tester.pump();
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expectContained();
    });
  }
}
