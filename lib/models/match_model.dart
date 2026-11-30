import 'difficulty_model.dart';

enum MatchStatus { waiting, playing, completed, cancelled }

class MatchModel {
  final String id;
  final String roomCode;
  final String hostId;
  final String hostName;
  final String category;
  final String gameMode;
  final Difficulty difficulty;
  final int totalRounds;
  final int currentRound;
  final MatchStatus status;
  final List<String> locationIds;
  final DateTime createdAt;

  const MatchModel({
    required this.id,
    required this.roomCode,
    required this.hostId,
    required this.hostName,
    this.category = 'All Categories',
    this.gameMode = 'map',
    this.difficulty = Difficulty.intermediate,
    this.totalRounds = 3,
    this.currentRound = 1,
    this.status = MatchStatus.waiting,
    required this.locationIds,
    required this.createdAt,
  });

  String get gameModeLabel => switch (gameMode) {
    'photo' => 'Photo Detective',
    'kingdomQuiz' => 'Kingdom Quiz',
    _ => 'Map Expedition',
  };

  factory MatchModel.fromMap(Map<String, dynamic> map, String id) {
    return MatchModel(
      id: id,
      difficulty: Difficulty.parse(map['difficulty']),
      roomCode: map['roomCode'] as String? ?? '',
      hostId: map['hostId'] as String? ?? '',
      hostName: map['hostName'] as String? ?? 'Host Explorer',
      category: map['category'] as String? ?? 'All Categories',
      gameMode: map['gameMode'] as String? ?? 'map',
      totalRounds: (map['totalRounds'] as num?)?.toInt() ?? 3,
      currentRound: (map['currentRound'] as num?)?.toInt() ?? 1,
      status: _parseStatus(map['status'] as String?),
      locationIds:
          (map['locationIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'roomCode': roomCode,
      'hostId': hostId,
      'hostName': hostName,
      'category': category,
      'gameMode': gameMode,
      'difficulty': difficulty.name,
      'totalRounds': totalRounds,
      'currentRound': currentRound,
      'status': status.name,
      'locationIds': locationIds,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static MatchStatus _parseStatus(String? statusStr) {
    switch (statusStr) {
      case 'playing':
        return MatchStatus.playing;
      case 'completed':
        return MatchStatus.completed;
      case 'cancelled':
        return MatchStatus.cancelled;
      default:
        return MatchStatus.waiting;
    }
  }

  MatchModel copyWith({
    int? currentRound,
    MatchStatus? status,
    List<String>? locationIds,
  }) {
    return MatchModel(
      id: id,
      difficulty: difficulty,
      roomCode: roomCode,
      hostId: hostId,
      hostName: hostName,
      category: category,
      gameMode: gameMode,
      totalRounds: totalRounds,
      currentRound: currentRound ?? this.currentRound,
      status: status ?? this.status,
      locationIds: locationIds ?? this.locationIds,
      createdAt: createdAt,
    );
  }
}

class MatchPlayerModel {
  final String id;
  final String name;
  final int score;
  final bool hasAnswered;
  final bool hasLeft;
  final DateTime joinedAt;

  const MatchPlayerModel({
    required this.id,
    required this.name,
    this.score = 0,
    this.hasAnswered = false,
    this.hasLeft = false,
    required this.joinedAt,
  });

  factory MatchPlayerModel.fromMap(Map<String, dynamic> map, String id) {
    return MatchPlayerModel(
      id: id,
      name: map['name'] as String? ?? 'Explorer',
      score: (map['score'] as num?)?.toInt() ?? 0,
      hasAnswered: map['hasAnswered'] as bool? ?? false,
      hasLeft: map['hasLeft'] as bool? ?? false,
      joinedAt: map['joinedAt'] != null
          ? DateTime.tryParse(map['joinedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'score': score,
      'hasAnswered': hasAnswered,
      if (hasLeft) 'hasLeft': true,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }
}
