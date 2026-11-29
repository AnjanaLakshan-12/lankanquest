import 'package:flutter/material.dart';

/// Supported types of quests in LankaQuest
enum QuestType {
  findLocation,
  timeline,
  identify,
  multiplayer,
  arView,
  kingdomQuiz,
}

/// Represents a daily quest that a student can complete for bonus XP.
class DailyQuest {
  final String id;
  final String title;
  final String description;
  final QuestType type;
  final int targetCount;
  int currentProgress;
  final int xpReward;
  bool isClaimed;
  final IconData icon;

  DailyQuest({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.targetCount,
    this.currentProgress = 0,
    required this.xpReward,
    this.isClaimed = false,
    required this.icon,
  });

  bool get isCompleted => currentProgress >= targetCount;

  double get progressFraction {
    if (targetCount == 0) return 1.0;
    return (currentProgress / targetCount).clamp(0.0, 1.0);
  }

  DailyQuest copyWith({int? currentProgress, bool? isClaimed}) {
    return DailyQuest(
      id: id,
      title: title,
      description: description,
      type: type,
      targetCount: targetCount,
      currentProgress: currentProgress ?? this.currentProgress,
      xpReward: xpReward,
      isClaimed: isClaimed ?? this.isClaimed,
      icon: icon,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.name,
      'targetCount': targetCount,
      'currentProgress': currentProgress,
      'xpReward': xpReward,
      'isClaimed': isClaimed,
    };
  }

  factory DailyQuest.fromMap(Map<String, dynamic> map, IconData icon) {
    return DailyQuest(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      type: QuestType.values.firstWhere(
        (t) => t.name == map['type'],
        orElse: () => QuestType.findLocation,
      ),
      targetCount: (map['targetCount'] as num).toInt(),
      currentProgress: (map['currentProgress'] as num?)?.toInt() ?? 0,
      xpReward: (map['xpReward'] as num).toInt(),
      isClaimed: map['isClaimed'] as bool? ?? false,
      icon: icon,
    );
  }
}
