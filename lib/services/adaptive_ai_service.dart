import '../data/sri_lanka_locations.dart';
import '../models/ai_recommendation_model.dart';
import '../models/location_model.dart';

class AdaptiveAiService {
  // Session accuracy is based only on answers the current player submitted.
  static final Map<LocationCategory, int> _attempts = {};
  static final Map<LocationCategory, int> _correct = {};

  static Map<LocationCategory, double> get categoryMastery => Map.unmodifiable({
    for (final entry in _attempts.entries)
      entry.key: (_correct[entry.key] ?? 0) / entry.value,
  });

  static void resetSession() {
    _attempts.clear();
    _correct.clear();
  }

  static void recordAnswer({
    required LocationCategory category,
    required bool isCorrect,
  }) {
    _attempts[category] = (_attempts[category] ?? 0) + 1;
    if (isCorrect) _correct[category] = (_correct[category] ?? 0) + 1;
  }

  /// In-app Adaptive Learning Engine:
  /// Analyzes strengths & weaknesses and generates personalized quest recommendations.
  AiRecommendationModel generatePersonalizedRecommendation() {
    final accuracy = categoryMastery;
    if (accuracy.isEmpty) {
      final location = sriLankaLocations.first;
      return AiRecommendationModel(
        weakestCategory: '',
        weakestAccuracy: 0,
        strongestCategory: '',
        strongestAccuracy: 0,
        coachingAdvice: 'Complete a Find It challenge to get recommendations based on your answers in this session.',
        questTitle: 'Start exploring',
        targetLocation: location,
        suggestedDifficulty: 'Getting started',
      );
    }
    // 1. Identify weakest and strongest categories
    LocationCategory weakestCategory = accuracy.keys.first;
    LocationCategory strongestCategory = accuracy.keys.first;

    double lowestAcc = 1.0;
    double highestAcc = 0.0;

    accuracy.forEach((category, acc) {
      if (acc < lowestAcc) {
        lowestAcc = acc;
        weakestCategory = category;
      }
      if (acc > highestAcc) {
        highestAcc = acc;
        strongestCategory = category;
      }
    });

    // 2. Select flagship location for the weakest category
    final recommendedLocation = sriLankaLocations.firstWhere(
      (loc) => loc.category == weakestCategory,
      orElse: () => sriLankaLocations.first,
    );

    // 3. Compute Adaptive Difficulty
    String difficulty;
    if (lowestAcc < 0.50) {
      difficulty = 'Beginner / Guided';
    } else if (lowestAcc <= 0.75) {
      difficulty = 'Intermediate';
    } else {
      difficulty = 'Mastery / Advanced';
    }

    // 4. Generate dynamic pedagogical advice
    final advice = _generateCoachingMessage(
      strongest: _getCategoryLabel(strongestCategory),
      strongestPct: (highestAcc * 100).toInt(),
      weakest: _getCategoryLabel(weakestCategory),
      weakestPct: (lowestAcc * 100).toInt(),
      targetName: recommendedLocation.name,
      difficulty: difficulty,
    );

    return AiRecommendationModel(
      weakestCategory: _getCategoryLabel(weakestCategory),
      weakestAccuracy: lowestAcc,
      strongestCategory: _getCategoryLabel(strongestCategory),
      strongestAccuracy: highestAcc,
      coachingAdvice: advice,
      questTitle: '${recommendedLocation.name} Adaptive Expedition',
      targetLocation: recommendedLocation,
      suggestedDifficulty: difficulty,
    );
  }

  String _generateCoachingMessage({
    required String strongest,
    required int strongestPct,
    required String weakest,
    required int weakestPct,
    required String targetName,
    required String difficulty,
  }) {
    return 'In this session, your accuracy is $strongestPct% in $strongest. '
        'Try practicing $weakest ($weakestPct%). '
        'Next suggested place: $targetName.';
  }

  String _getCategoryLabel(LocationCategory cat) {
    switch (cat) {
      case LocationCategory.history:
        return 'History & Kingdoms';
      case LocationCategory.archaeology:
        return 'Archaeology';
      case LocationCategory.riversAndLakes:
        return 'Rivers & Lakes';
      case LocationCategory.natureAndLandmarks:
        return 'Nature & Landmarks';
    }
  }
}
