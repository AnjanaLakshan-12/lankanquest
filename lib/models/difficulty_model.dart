enum Difficulty {
  beginner('Beginner', 'I’m new—help me explore.'),
  intermediate('Intermediate', 'I know some places and history.'),
  advanced('Advanced', 'I know a lot—challenge me.');

  const Difficulty(this.label, this.description);
  final String label;
  final String description;
  static Difficulty parse(Object? value) =>
      values.firstWhere((d) => d.name == value, orElse: () => intermediate);
  int get mapSeconds => this == beginner ? 60 : 30;
  double get mapToleranceKm => switch (this) {
    beginner => 75,
    intermediate => 45,
    advanced => 20,
  };
  int get photoSeconds => this == beginner ? 30 : 20;
  int get timelineCount => switch (this) {
    beginner => 3,
    intermediate => 4,
    advanced => 6,
  };
  Difficulty? get next => this == advanced ? null : values[index + 1];
}

enum GameMode {
  kingdomQuiz('Kingdom Quiz'),
  quizzes('Quizzes'),
  photo('Photo detective'),
  map('Map expedition'),
  timeline('Historical timeline');

  const GameMode(this.label);
  final String label;
}

class LearningProfile {
  const LearningProfile({
    this.startingLevel = Difficulty.intermediate,
    this.onboardingComplete = false,
    this.choiceMade = false,
    this.onboardingVersion = 0,
    this.games = const {},
    this.assessment = const [],
    this.recentResults = const {},
  });
  const LearningProfile.newPlayer({
    this.startingLevel = Difficulty.beginner,
    this.choiceMade = false,
  }) : onboardingComplete = false,
       onboardingVersion = 0,
       games = const {},
       assessment = const [],
       recentResults = const {};
  final Difficulty startingLevel;
  final bool onboardingComplete;

  /// Written only when the player explicitly finishes or skips the starter flow.
  final int onboardingVersion;
  bool get needsStarterChallenge =>
      !onboardingComplete || onboardingVersion < 1;
  final bool choiceMade;
  final Map<GameMode, Difficulty> games;

  /// Each completed activity: 0 incorrect, 1 correct with help, 2 unassisted.
  final List<int> assessment;
  final Map<GameMode, List<bool>> recentResults;
  Difficulty forGame(GameMode game) => games[game] ?? startingLevel;
  Difficulty get suggestedLevel {
    final points = assessment.fold<int>(0, (sum, value) => sum + value);
    return points >= 10
        ? Difficulty.advanced
        : points >= 6
        ? Difficulty.intermediate
        : Difficulty.beginner;
  }

  Difficulty? suggestion(GameMode game) {
    final results = recentResults[game] ?? [];
    return results.length >= 5 && results.where((r) => r).length >= 4
        ? forGame(game).next
        : null;
  }

  LearningProfile copyWith({
    Difficulty? startingLevel,
    bool? onboardingComplete,
    int? onboardingVersion,
    bool? choiceMade,
    Map<GameMode, Difficulty>? games,
    List<int>? assessment,
    Map<GameMode, List<bool>>? recentResults,
  }) => LearningProfile(
    startingLevel: startingLevel ?? this.startingLevel,
    onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    onboardingVersion: onboardingVersion ?? this.onboardingVersion,
    choiceMade: choiceMade ?? this.choiceMade,
    games: games ?? this.games,
    assessment: assessment ?? this.assessment,
    recentResults: recentResults ?? this.recentResults,
  );
  LearningProfile choosing(GameMode game, Difficulty difficulty) => copyWith(
    games: {...games, game: difficulty},
    recentResults: {...recentResults, game: []},
  );
  Map<String, dynamic> toMap() => {
    'startingLevel': startingLevel.name,
    'onboardingComplete': onboardingComplete,
    'onboardingVersion': onboardingVersion,
    'choiceMade': choiceMade,
    'games': {for (final e in games.entries) e.key.name: e.value.name},
    'assessment': assessment,
    'recentResults': {
      for (final e in recentResults.entries) e.key.name: e.value,
    },
  };
  factory LearningProfile.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const LearningProfile();
    final games = map['games'] as Map? ?? {};
    final results = map['recentResults'] as Map? ?? {};
    return LearningProfile(
      startingLevel: Difficulty.parse(map['startingLevel']),
      onboardingComplete: map['onboardingComplete'] as bool? ?? false,
      // Preserve genuinely completed assessments from the earlier implementation,
      // but not the old implicit "complete" default for untouched profiles.
      onboardingVersion:
          (map['onboardingVersion'] as num?)?.toInt() ??
          (map['onboardingComplete'] == true &&
                  (map['assessment'] as List?)?.length == 6
              ? 1
              : 0),
      choiceMade: map['choiceMade'] as bool? ?? false,
      games: {
        for (final g in GameMode.values)
          if (games.containsKey(g.name)) g: Difficulty.parse(games[g.name]),
      },
      assessment: List<int>.from(map['assessment'] as List? ?? []),
      recentResults: {
        for (final g in GameMode.values)
          if (results[g.name] is List) g: List<bool>.from(results[g.name]),
      },
    );
  }
}
