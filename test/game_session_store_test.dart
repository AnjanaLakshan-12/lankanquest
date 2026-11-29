import 'package:flutter_test/flutter_test.dart';
import 'package:lankanquest/data/kingdom_questions.dart';
import 'package:lankanquest/data/sri_lanka_locations.dart';
import 'package:lankanquest/models/kingdom_quiz_model.dart';
import 'package:lankanquest/services/game_session_store.dart';

void main() {
  test('locations and kingdom question banks provide 10 items per mode', () {
    expect(defaultStarterLocations.length, 10);
    expect(
      defaultStarterLocations.map((l) => l.id).toSet().length,
      10,
    );

    for (final kingdom in Kingdom.values) {
      final count = kingdomQuestions.where((q) => q.kingdom == kingdom).length;
      expect(count, 10);
    }
  });

  test('GameSessionStore saves at question 5 and resumes at question 6 per user', () async {
    final store = GameSessionStore.instance;
    await store.clear(userId: 'anjana', modeKey: 'photo');
    await store.clear(userId: 'other', modeKey: 'photo');

    final ids = defaultStarterLocations.map((l) => l.id).toList();
    await store.save(
      userId: 'anjana',
      modeKey: 'photo',
      session: SavedGameSession(
        itemIds: ids,
        currentIndex: 5,
        score: 460,
        difficultyName: 'intermediate',
      ),
    );

    final resumed = await store.load(userId: 'anjana', modeKey: 'photo');
    expect(resumed, isNotNull);
    expect(resumed!.currentIndex, 5); // Question 6 (1-indexed)
    expect(resumed.score, 460);
    expect(resumed.itemIds.length, 10);

    // Other players remain unaffected
    expect(await store.load(userId: 'other', modeKey: 'photo'), isNull);

    // Completing the final question clears the session
    await store.save(
      userId: 'anjana',
      modeKey: 'photo',
      session: SavedGameSession(
        itemIds: ids,
        currentIndex: 10,
        score: 900,
        difficultyName: 'intermediate',
      ),
    );
    expect(await store.load(userId: 'anjana', modeKey: 'photo'), isNull);
  });
}
