import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/notification_model.dart';
import 'notification_service.dart';

class BadgeService {
  BadgeService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // In-memory set of unlocked badge IDs for instant UI reactivity
  static final Set<String> unlockedBadgeIds = {};

  static bool isBadgeUnlocked(String badgeId) =>
      unlockedBadgeIds.contains(badgeId);

  /// Streams user unlocked badges from Cloud Firestore in real time
  Stream<Set<String>> streamUnlockedBadgeIds(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('badges')
        .snapshots()
        .map((snapshot) {
          final ids = snapshot.docs.map((d) => d.id).toSet();
          ids.addAll(unlockedBadgeIds);
          unlockedBadgeIds.addAll(ids);
          return ids;
        });
  }

  /// Unlocks a badge in-memory and persists to Cloud Firestore
  Future<bool> unlockBadge({
    required String userId,
    required String badgeId,
  }) async {
    if (unlockedBadgeIds.contains(badgeId)) return false; // Already unlocked

    unlockedBadgeIds.add(badgeId);

    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('badges')
          .doc(badgeId)
          .set({
            'badgeId': badgeId,
            'unlockedAt': DateTime.now().toIso8601String(),
          });

      // Send royal honor unlocked notification
      await NotificationService().sendNotification(
        userId: userId,
        title: '🏆 New Royal Honor Unlocked!',
        body: 'You earned a prestigious badge in your collection! Visit your Royal Badge Showcase.',
        type: NotificationType.honorUnlocked,
        data: {'badgeId': badgeId},
      );

      return true;
    } catch (e) {
      return true; // Still marked in-memory
    }
  }

  /// Automatically inspects player conditions and triggers unlocks
  Future<List<String>> checkAndAwardBadges({
    required String userId,
    required int totalXp,
    required int discoveredCount,
    bool completedTimeline = false,
    bool completedMultiplayer = false,
    bool speedBonusEarned = false,
    int streak = 0,
    bool listenedPodcast = false,
    bool inspectedAr = false,
  }) async {
    final newlyUnlocked = <String>[];

    if (discoveredCount >= 1 && !isBadgeUnlocked('first_discovery')) {
      await unlockBadge(userId: userId, badgeId: 'first_discovery');
      newlyUnlocked.add('first_discovery');
    }

    if (discoveredCount >= 3 && !isBadgeUnlocked('geo_explorer')) {
      await unlockBadge(userId: userId, badgeId: 'geo_explorer');
      newlyUnlocked.add('geo_explorer');
    }

    if (speedBonusEarned && !isBadgeUnlocked('speed_finder')) {
      await unlockBadge(userId: userId, badgeId: 'speed_finder');
      newlyUnlocked.add('speed_finder');
    }

    if (completedTimeline && !isBadgeUnlocked('chronology_master')) {
      await unlockBadge(userId: userId, badgeId: 'chronology_master');
      newlyUnlocked.add('chronology_master');
    }

    if (completedMultiplayer && !isBadgeUnlocked('multiplayer_champion')) {
      await unlockBadge(userId: userId, badgeId: 'multiplayer_champion');
      newlyUnlocked.add('multiplayer_champion');
    }

    if (streak >= 3 && !isBadgeUnlocked('streak_keeper')) {
      await unlockBadge(userId: userId, badgeId: 'streak_keeper');
      newlyUnlocked.add('streak_keeper');
    }

    if (inspectedAr && !isBadgeUnlocked('sigiriya_vanguard')) {
      await unlockBadge(userId: userId, badgeId: 'sigiriya_vanguard');
      newlyUnlocked.add('sigiriya_vanguard');
    }

    if (listenedPodcast && !isBadgeUnlocked('podcast_scholar')) {
      await unlockBadge(userId: userId, badgeId: 'podcast_scholar');
      newlyUnlocked.add('podcast_scholar');
    }

    if (totalXp >= 2500 && !isBadgeUnlocked('lanka_master')) {
      await unlockBadge(userId: userId, badgeId: 'lanka_master');
      newlyUnlocked.add('lanka_master');
    }

    return newlyUnlocked;
  }
}
