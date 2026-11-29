import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:lankanquest/utils/geo_distance.dart';
import 'package:lankanquest/models/user_model.dart';
import 'package:lankanquest/services/game_service.dart';

void main() {
  group('UserModel Tests', () {
    test(
      'calculateLevelTitle returns appropriate titles according to levels',
      () {
        expect(UserModel.calculateLevelTitle(1), 'Explorer');
        expect(UserModel.calculateLevelTitle(2), 'Discoverer');
        expect(UserModel.calculateLevelTitle(3), 'Historian');
        expect(UserModel.calculateLevelTitle(4), 'Scholar');
        expect(UserModel.calculateLevelTitle(5), 'Lanka Master');
      },
    );

    test('toMap and fromMap properly serialize player data', () {
      final user = UserModel(
        id: 'test-uid-123',
        name: 'Kasun Perera',
        email: 'kasun@test.com',
        xp: 250,
        level: 2,
        levelTitle: 'Discoverer',
        streak: 3,
        createdAt: DateTime(2026, 1, 1),
      );

      final map = user.toMap();
      expect(map['name'], 'Kasun Perera');
      expect(map['xp'], 250);
      expect(map['level'], 2);

      final reconstructed = UserModel.fromMap(map, 'test-uid-123');
      expect(reconstructed.id, 'test-uid-123');
      expect(reconstructed.name, 'Kasun Perera');
      expect(reconstructed.xp, 250);
      expect(reconstructed.levelTitle, 'Discoverer');
    });
  });

  group('GeoDistance & Game Engine Tests', () {
    test('calculateDistanceKm returns 0 for identical points', () {
      const point = LatLng(7.9570, 80.7603); // Sigiriya
      final distance = GeoDistance.calculateDistanceKm(point, point);
      expect(distance, 0.0);
    });

    test(
      'calculateDistanceKm calculates approximate distance across Sri Lanka',
      () {
        const colombo = LatLng(6.9271, 79.8612);
        const kandy = LatLng(7.2906, 80.6337);
        final distance = GeoDistance.calculateDistanceKm(colombo, kandy);

        // Real distance is ~95 to 110 km
        expect(distance, greaterThan(90.0));
        expect(distance, lessThan(120.0));
      },
    );

    test('getCompassBearingHint gives accurate directional hints', () {
      const southPoint = LatLng(6.0, 80.0);
      const northPoint = LatLng(8.0, 80.0);
      final hint = GeoDistance.getCompassBearingHint(southPoint, northPoint);
      expect(hint, 'North');
    });

    test('GameService.calculateLevel scales levels properly with XP', () {
      expect(GameService.calculateLevel(0), 1);
      expect(GameService.calculateLevel(499), 1);
      expect(GameService.calculateLevel(500), 2);
      expect(GameService.calculateLevel(1000), 3);
      expect(GameService.calculateLevel(2000), 4);
      expect(GameService.calculateLevel(3000), 5);
      expect(GameService.calculateLevel(5500), 5);
    });
  });
}
