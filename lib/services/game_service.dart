import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/quest_model.dart';
import '../models/user_model.dart';
import 'badge_service.dart';
import 'quest_service.dart';

class GameService {
  GameService({FirebaseFirestore? firestore}) : _database = firestore;
  final FirebaseFirestore? _database;
  FirebaseFirestore get _firestore => _database ?? FirebaseFirestore.instance;

  /// In-memory cache of discovered locations for instant UI reactivity
  static final Set<String> discoveredLocationIds = {};

  static bool isDiscovered(String locationId) =>
      discoveredLocationIds.contains(locationId);

  static void markDiscovered(String locationId) {
    discoveredLocationIds.add(locationId);
  }

  /// Updates player's XP, level, and unlocks discovery in Cloud Firestore
  Future<int> awardVictoryXp({
    required String userId,
    required String locationId,
    required int basePoints,
    required int speedBonus,
    QuestType questType = QuestType.findLocation,
  }) async {
    final totalEarnedXp = basePoints + speedBonus;
    if (userId.isEmpty || userId == 'guest' || totalEarnedXp <= 0) {
      throw StateError('A signed-in player and positive reward are required.');
    }
    final userDocRef = _firestore.collection('users').doc(userId);
    final newXp = await _firestore.runTransaction<int>((transaction) async {
      final snapshot = await transaction.get(userDocRef);
      if (!snapshot.exists) throw StateError('Player profile is missing.');
      final currentXp = (snapshot.data()?['xp'] as num?)?.toInt() ?? 0;
      final newXp = currentXp + totalEarnedXp;
      final newLevel = calculateLevel(newXp);
      final newTitle = UserModel.calculateLevelTitle(newLevel);
      transaction.update(userDocRef, {
        'xp': newXp,
        'level': newLevel,
        'levelTitle': newTitle,
      });

      transaction.set(userDocRef.collection('discoveries').doc(locationId), {
        'locationId': locationId,
        'unlockedAt': DateTime.now().toIso8601String(),
        'pointsEarned': totalEarnedXp,
      });
      return newXp;
    });
    markDiscovered(locationId);
    QuestService().recordQuestAction(questType);
    try {
      await BadgeService().checkAndAwardBadges(
        userId: userId,
        totalXp: newXp,
        discoveredCount: discoveredLocationIds.length,
        speedBonusEarned: speedBonus > 0,
        completedTimeline: questType == QuestType.timeline,
      );
    } catch (error) {
      // XP is already committed; an optional badge failure must not invite a
      // second XP award.
      debugPrint('Badge update failed after saving XP: $error');
    }
    return totalEarnedXp;
  }

  /// Calculates player level from total XP points
  static int calculateLevel(int totalXp) {
    if (totalXp >= 3000) return 5;
    if (totalXp >= 2000) return 4;
    if (totalXp >= 1000) return 3;
    if (totalXp >= 500) return 2;
    return 1;
  }
}
