import 'difficulty_model.dart';

enum Kingdom {
  anuradhapura('Anuradhapura', 'Sacred trees, stupas and ancient rulers'),
  polonnaruwa('Polonnaruwa', 'Reservoirs, stone sculptures and royal cities'),
  kandy('Kandy', 'Hill-country traditions and the last royal capital');

  const Kingdom(this.label, this.description);
  final String label;
  final String description;
  String get badgeId => 'kingdom_${name}_master';
}

class KingdomQuestion {
  const KingdomQuestion({
    required this.id,
    required this.kingdom,
    required this.prompt,
    required this.answers,
    required this.correctIndex,
    required this.explanation,
    this.locationId,
    this.difficulty = Difficulty.intermediate,
    this.hint = 'Think about the kingdom’s places, rulers and traditions.',
  });

  final String id;
  final Kingdom kingdom;
  final String prompt;
  final List<String> answers;
  final int correctIndex;
  final String explanation;
  final String? locationId;
  final Difficulty difficulty;
  final String hint;
}
