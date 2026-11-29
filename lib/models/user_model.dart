import 'difficulty_model.dart';

/// Represents a player profile in LankaQuest.
class UserModel {
  final String id;
  final String name;
  final String email;
  final int xp;
  final int level;
  final String levelTitle;
  final int streak;
  final String avatarId;
  final String explorerCode;
  final List<String> friendIds;
  final DateTime createdAt;
  final LearningProfile learning;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.xp = 0,
    this.level = 1,
    this.levelTitle = 'Explorer',
    this.streak = 1,
    this.avatarId = 'avatar_scout',
    String? explorerCode,
    this.friendIds = const [],
    required this.createdAt,
    this.learning = const LearningProfile(),
  }) : explorerCode =
           explorerCode ??
           (id.length >= 4
               ? 'LQ-${id.substring(0, 4).toUpperCase()}'
               : 'LQ-1001');

  /// Factory constructor to parse data from Cloud Firestore document
  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    final defaultCode = id.length >= 4
        ? 'LQ-${id.substring(0, 4).toUpperCase()}'
        : 'LQ-1001';

    return UserModel(
      learning: LearningProfile.fromMap(
        map['learning'] == null
            ? null
            : Map<String, dynamic>.from(map['learning'] as Map),
      ),
      id: id,
      name: map['name'] as String? ?? 'Explorer',
      email: map['email'] as String? ?? '',
      xp: (map['xp'] as num?)?.toInt() ?? 0,
      level: (map['level'] as num?)?.toInt() ?? 1,
      levelTitle: map['levelTitle'] as String? ?? 'Explorer',
      streak: (map['streak'] as num?)?.toInt() ?? 1,
      avatarId: map['avatarId'] as String? ?? 'avatar_scout',
      explorerCode: map['explorerCode'] as String? ?? defaultCode,
      friendIds: map['friendIds'] != null
          ? List<String>.from(map['friendIds'] as List)
          : const [],
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  /// Convert model to a Map to store in Cloud Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'learning': learning.toMap(),
      'email': email,
      'xp': xp,
      'level': level,
      'levelTitle': levelTitle,
      'streak': streak,
      'avatarId': avatarId,
      'explorerCode': explorerCode,
      'friendIds': friendIds,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Helper to calculate the level title from the player's level number
  static String calculateLevelTitle(int level) {
    switch (level) {
      case 1:
        return 'Explorer';
      case 2:
        return 'Discoverer';
      case 3:
        return 'Historian';
      case 4:
        return 'Scholar';
      default:
        return 'Lanka Master';
    }
  }

  UserModel copyWith({
    String? name,
    String? email,
    int? xp,
    int? level,
    String? levelTitle,
    int? streak,
    String? avatarId,
    String? explorerCode,
    List<String>? friendIds,
    LearningProfile? learning,
  }) {
    return UserModel(
      id: id,
      learning: learning ?? this.learning,
      name: name ?? this.name,
      email: email ?? this.email,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      levelTitle: levelTitle ?? this.levelTitle,
      streak: streak ?? this.streak,
      avatarId: avatarId ?? this.avatarId,
      explorerCode: explorerCode ?? this.explorerCode,
      friendIds: friendIds ?? this.friendIds,
      createdAt: createdAt,
    );
  }
}
