import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/notification_model.dart';
import '../models/quest_model.dart';
import '../models/user_model.dart';
import 'game_service.dart';
import 'notification_service.dart';

class QuestService {
  static final QuestService _instance = QuestService._internal();
  factory QuestService() => _instance;
  QuestService._internal();

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  // In-memory cache for fast local reactivity
  List<DailyQuest>? _cachedQuests;
  String? _cachedDateKey;

  void resetSession() {
    _cachedQuests = null;
    _cachedDateKey = null;
  }

  /// Pool of available daily quest templates
  static final List<DailyQuest> _questPool = [
    DailyQuest(
      id: 'q_kingdom_1',
      title: 'Kingdom Scholar',
      description: 'Complete one Kingdom Quiz.',
      type: QuestType.kingdomQuiz,
      targetCount: 1,
      xpReward: 60,
      icon: Icons.castle_outlined,
    ),
    DailyQuest(
      id: 'q_find_1',
      title: 'Heritage Cartographer',
      description: 'Pin any ancient heritage site within range.',
      type: QuestType.findLocation,
      targetCount: 1,
      xpReward: 60,
      icon: Icons.map_rounded,
    ),
    DailyQuest(
      id: 'q_timeline_1',
      title: 'Time Traveler',
      description: 'Complete a historical timeline challenge.',
      type: QuestType.timeline,
      targetCount: 1,
      xpReward: 70,
      icon: Icons.history_toggle_off_rounded,
    ),
    DailyQuest(
      id: 'q_identify_1',
      title: 'Artifact Detective',
      description: 'Identify an ancient ruin or statue in photo detective.',
      type: QuestType.identify,
      targetCount: 1,
      xpReward: 50,
      icon: Icons.image_search_rounded,
    ),
    DailyQuest(
      id: 'q_multiplayer_1',
      title: 'Arena Gladiator',
      description: 'Compete in a 1v1 live multiplayer battle.',
      type: QuestType.multiplayer,
      targetCount: 1,
      xpReward: 100,
      icon: Icons.flash_on_rounded,
    ),
    DailyQuest(
      id: 'q_find_2',
      title: 'Double Discovery',
      description: 'Locate 2 ancient kingdoms or monuments on the map.',
      type: QuestType.findLocation,
      targetCount: 2,
      xpReward: 120,
      icon: Icons.explore_rounded,
    ),
    DailyQuest(
      id: 'q_ar_1',
      title: '3D Relic Inspector',
      description: 'Examine any ancient 3D artifact in the AR viewer.',
      type: QuestType.arView,
      targetCount: 1,
      xpReward: 60,
      icon: Icons.view_in_ar_rounded,
    ),
  ];

  /// Get today's 3 quests (automatically rotates every midnight)
  List<DailyQuest> getTodayQuests() {
    final now = DateTime.now();
    final todayKey = '${now.year}-${now.month}-${now.day}';

    if (_cachedQuests != null && _cachedDateKey == todayKey) {
      return _cachedQuests!;
    }

    // Deterministic selection based on day of year
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final startIndex = (dayOfYear * 3) % _questPool.length;

    final selected = <DailyQuest>[];
    for (int i = 0; i < 3; i++) {
      final template = _questPool[(startIndex + i) % _questPool.length];
      selected.add(
        DailyQuest(
          id: '${template.id}_$todayKey',
          title: template.title,
          description: template.description,
          type: template.type,
          targetCount: template.targetCount,
          currentProgress: 0,
          xpReward: template.xpReward,
          isClaimed: false,
          icon: template.icon,
        ),
      );
    }

    _cachedQuests = selected;
    _cachedDateKey = todayKey;
    return _cachedQuests!;
  }

  /// Record user game actions (e.g. completed a FindIt game or Timeline challenge)
  void recordQuestAction(QuestType type, {int count = 1}) {
    final quests = getTodayQuests();
    bool changed = false;

    for (final q in quests) {
      if (q.type == type && !q.isCompleted) {
        q.currentProgress = (q.currentProgress + count).clamp(0, q.targetCount);
        changed = true;
      }
    }

    if (changed) {
      _cachedQuests = quests;
    }
  }

  /// Claim XP reward for a completed quest
  Future<int> claimReward({
    required String questId,
    required String userId,
  }) async {
    final quests = getTodayQuests();
    final index = quests.indexWhere((q) => q.id == questId);
    if (index == -1) return 0;

    final quest = quests[index];
    if (!quest.isCompleted || quest.isClaimed) return 0;

    final userDocRef = _firestore.collection('users').doc(userId);
    final claimRef = userDocRef.collection('questClaims').doc(questId);
    final earnedXp = await _firestore.runTransaction<int>((transaction) async {
      final snapshot = await transaction.get(userDocRef);
      final claimed = await transaction.get(claimRef);
      if (claimed.exists) return 0;
      if (!snapshot.exists) throw StateError('Player profile is missing.');
      final currentXp = (snapshot.data()?['xp'] as num?)?.toInt() ?? 0;
      final newXp = currentXp + quest.xpReward;
      final newLevel = GameService.calculateLevel(newXp);
      final newTitle = UserModel.calculateLevelTitle(newLevel);

      transaction.update(userDocRef, {
        'xp': newXp,
        'level': newLevel,
        'levelTitle': newTitle,
      });
      transaction.set(claimRef, {
        'questId': questId,
        'xp': quest.xpReward,
        'claimedAt': FieldValue.serverTimestamp(),
      });
      return quest.xpReward;
    });
    quest.isClaimed = true;
    if (earnedXp == 0) return 0;
    try {
      // Notify user in activity feed
      await NotificationService().sendNotification(
        userId: userId,
        title: '📜 Quest Claimed: ${quest.title}',
        body: 'You successfully completed the quest and earned +$earnedXp XP!',
        type: NotificationType.questCompleted,
        data: {'questId': quest.id},
      );
    } catch (error) {
      debugPrint('Quest notification failed after saving reward: $error');
    }

    return earnedXp;
  }

  /// Check and update daily login streak
  Future<int> checkAndUpdateStreak(String userId, int currentStreak) async {
    try {
      final userDocRef = _firestore.collection('users').doc(userId);
      final snapshot = await userDocRef.get();
      if (!snapshot.exists || snapshot.data() == null) return currentStreak;

      final data = snapshot.data()!;
      final lastActiveString = data['lastActiveDate'] as String?;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      int updatedStreak = currentStreak;

      if (lastActiveString != null) {
        final lastActive = DateTime.tryParse(lastActiveString);
        if (lastActive != null) {
          final lastActiveDate = DateTime(
            lastActive.year,
            lastActive.month,
            lastActive.day,
          );
          final diffDays = today.difference(lastActiveDate).inDays;

          if (diffDays == 1) {
            // Logged in consecutive day!
            updatedStreak = currentStreak + 1;
          } else if (diffDays > 1) {
            // Missed a day, streak resets to 1
            updatedStreak = 1;
          }
          // If diffDays == 0, already logged in today, keep current streak
        }
      } else {
        // First recorded login
        updatedStreak = currentStreak > 0 ? currentStreak : 1;
      }

      await userDocRef.update({
        'streak': updatedStreak,
        'lastActiveDate': today.toIso8601String(),
      });

      return updatedStreak;
    } catch (_) {
      return currentStreak;
    }
  }
}
