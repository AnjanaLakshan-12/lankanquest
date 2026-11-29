import 'location_model.dart';
import 'difficulty_model.dart';

enum ChallengeType { findIt, identifyIt, timeline }

class ChallengeModel {
  final String id;
  final LocationModel targetLocation;
  final String prompt;
  final String historicalHint;
  final double toleranceKm;
  final int timeLimitSeconds;

  const ChallengeModel({
    required this.id,
    required this.targetLocation,
    required this.prompt,
    required this.historicalHint,
    this.toleranceKm = 45.0, // 45 km radius tolerance for mobile finger taps
    this.timeLimitSeconds = 30,
  });

  /// Factory helper to build a Find It challenge from any LocationModel
  factory ChallengeModel.fromLocation(
    LocationModel location, {
    Difficulty difficulty = Difficulty.intermediate,
  }) {
    String clue;
    if (location.historicalFigures.isNotEmpty) {
      clue =
          'Locate ${location.name} on the map, associated with ${location.historicalFigures.first} during the ${location.historicalPeriod}.';
    } else {
      clue =
          'Locate ${location.name} in ${location.district} District on the Sri Lanka map.';
    }

    return ChallengeModel(
      id: 'challenge_${location.id}',
      targetLocation: location,
      prompt: difficulty == Difficulty.advanced
          ? 'Locate ${location.name} on the map.'
          : clue,
      timeLimitSeconds: difficulty.mapSeconds,
      toleranceKm: difficulty.mapToleranceKm,
      historicalHint:
          'Located in ${location.district} District • ${location.historicalPeriod}',
    );
  }
}
