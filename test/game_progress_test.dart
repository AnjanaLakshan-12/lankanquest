import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lankanquest/services/game_service.dart';

void main() {
  setUp(() => GameService.discoveredLocationIds.clear());

  test('victory saves XP, level and discovery together', () async {
    final db = FakeFirebaseFirestore();
    await db.collection('users').doc('player').set({'xp': 490});
    final earned = await GameService(firestore: db).awardVictoryXp(
      userId: 'player',
      locationId: 'sigiriya',
      basePoints: 100,
      speedBonus: 20,
    );
    final profile = (await db.collection('users').doc('player').get()).data()!;
    expect(earned, 120);
    expect(profile['xp'], 610);
    expect(profile['level'], 2);
    expect(profile['levelTitle'], 'Discoverer');
    final discovery = await db
        .collection('users')
        .doc('player')
        .collection('discoveries')
        .doc('sigiriya')
        .get();
    expect(discovery.data()?['pointsEarned'], 120);
    expect(GameService.isDiscovered('sigiriya'), isTrue);
  });

  test(
    'missing profile fails without reporting or unlocking a reward',
    () async {
      final db = FakeFirebaseFirestore();
      await expectLater(
        GameService(firestore: db).awardVictoryXp(
          userId: 'missing',
          locationId: 'sigiriya',
          basePoints: 100,
          speedBonus: 0,
        ),
        throwsStateError,
      );
      expect(GameService.discoveredLocationIds, isEmpty);
      final discovery = await db
          .collection('users')
          .doc('missing')
          .collection('discoveries')
          .doc('sigiriya')
          .get();
      expect(discovery.exists, isFalse);
    },
  );
}
