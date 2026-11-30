import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lankanquest/data/sri_lanka_locations.dart';
import 'package:lankanquest/models/location_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const models = {
    'dalada_maligawa': 'sri_dalada_maligawa.glb',
    'gal_vihara': 'gal_viharaya.glb',
  };

  for (final entry in models.entries) {
    test('${entry.key} discovery points to a bundled GLB', () async {
      final landmark = defaultStarterLocations.firstWhere(
        (location) => location.id == entry.key,
      );
      expect(landmark.arModel, entry.value);

      final model = await rootBundle.load('assets/models/${landmark.arModel}');
      expect(model.getUint32(0), 0x676C5446); // glTF magic bytes
      expect(model.getUint32(4, Endian.little), 2);
      expect(model.getUint32(8, Endian.little), model.lengthInBytes);
    });
  }

  test('older synced temple records use the bundled GLB', () {
    final byId = LocationModel.fromMap({'name': 'Temple'}, 'dalada_maligawa');
    final byName = LocationModel.fromMap({
      'name': 'Sri Dalada Maligawa',
    }, 'cloud-generated-id');

    expect(byId.arModel, 'sri_dalada_maligawa.glb');
    expect(byName.arModel, 'sri_dalada_maligawa.glb');
  });

  test('synced Gal Vihara records use the bundled GLB', () {
    final byId = LocationModel.fromMap({
      'name': 'Rock temple',
      'arModel': 'old.glb',
    }, 'gal_vihara');
    expect(byId.arModel, 'gal_viharaya.glb');

    for (final name in ['Gal Vihara', 'Gal Viharaya']) {
      final byName = LocationModel.fromMap({
        'name': name,
      }, 'cloud-generated-id');
      expect(byName.arModel, 'gal_viharaya.glb');
    }
  });
}
