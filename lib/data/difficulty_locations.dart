import '../models/difficulty_model.dart';
import '../models/location_model.dart';

/// Keep all landmarks available, but put easier or more demanding sites first.
/// Existing catalog tags are Easy / Medium / Hard; unknown tags use Medium.
List<LocationModel> locationsForDifficulty(
  List<LocationModel> locations,
  Difficulty difficulty,
) {
  final ordered = List<LocationModel>.of(locations)..shuffle();
  if (difficulty == Difficulty.intermediate) return ordered;
  int rank(LocationModel location) =>
      switch (location.difficulty.toLowerCase()) {
        'easy' => 0,
        'hard' => 2,
        _ => 1,
      };
  ordered.sort(
    (a, b) => difficulty == Difficulty.beginner
        ? rank(a).compareTo(rank(b))
        : rank(b).compareTo(rank(a)),
  );
  return ordered;
}
