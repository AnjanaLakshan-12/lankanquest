import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lankanquest/data/sri_lanka_locations.dart';
import 'package:lankanquest/models/location_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the temple discovery points to the bundled GLB', () async {
    final temple = defaultStarterLocations.firstWhere(
      (location) => location.id == 'dalada_maligawa',
    );
    expect(temple.arModel, 'sri_dalada_maligawa.glb');

    final model = await rootBundle.load('assets/models/${temple.arModel}');
    expect(model.getUint32(0), 0x676C5446); // glTF magic bytes
    expect(model.getUint32(4, Endian.little), 2);
    expect(model.getUint32(8, Endian.little), model.lengthInBytes);
  });

  test('older synced temple records use the bundled GLB', () {
    final byId = LocationModel.fromMap({'name': 'Temple'}, 'dalada_maligawa');
    final byName = LocationModel.fromMap({
      'name': 'Sri Dalada Maligawa',
    }, 'cloud-generated-id');

    expect(byId.arModel, 'sri_dalada_maligawa.glb');
    expect(byName.arModel, 'sri_dalada_maligawa.glb');
  });
}
