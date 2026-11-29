import 'location_model.dart';

class AiRecommendationModel {
  final String weakestCategory;
  final double weakestAccuracy;
  final String strongestCategory;
  final double strongestAccuracy;
  final String coachingAdvice;
  final String questTitle;
  final LocationModel targetLocation;
  final String suggestedDifficulty;

  const AiRecommendationModel({
    required this.weakestCategory,
    required this.weakestAccuracy,
    required this.strongestCategory,
    required this.strongestAccuracy,
    required this.coachingAdvice,
    required this.questTitle,
    required this.targetLocation,
    required this.suggestedDifficulty,
  });
}
