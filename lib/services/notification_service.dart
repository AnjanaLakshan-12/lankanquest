import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/notification_model.dart';
import '../models/user_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _userNotifications(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications');
  }

  /// Real-time stream of user notifications, newest first.
  Stream<List<NotificationModel>> streamNotifications(String userId) {
    return _userNotifications(userId)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return NotificationModel.fromMap(doc.data(), doc.id);
          }).toList();
        });
  }

  /// Real-time count of unread notifications for the notification bell badge.
  Stream<int> streamUnreadCount(String userId) {
    return _userNotifications(userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Sends a notification to a specific user.
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    required NotificationType type,
    Map<String, dynamic>? data,
  }) async {
    try {
      final docRef = _userNotifications(userId).doc();
      final notification = NotificationModel(
        id: docRef.id,
        userId: userId,
        title: title,
        body: body,
        type: type,
        data: data ?? {},
        timestamp: DateTime.now(),
        isRead: false,
      );

      await docRef.set(notification.toMap());
    } catch (_) {
      // Graceful error handling for offline or permission hiccups
    }
  }

  /// Marks a specific notification as read.
  Future<void> markAsRead(String userId, String notificationId) async {
    try {
      await _userNotifications(userId)
          .doc(notificationId)
          .update({'isRead': true});
    } catch (_) {}
  }

  /// Marks all unread notifications as read.
  Future<void> markAllAsRead(String userId) async {
    try {
      final unreadDocs = await _userNotifications(userId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (final doc in unreadDocs.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (_) {}
  }

  /// Deletes a specific notification.
  Future<void> deleteNotification(String userId, String notificationId) async {
    try {
      await _userNotifications(userId).doc(notificationId).delete();
    } catch (_) {}
  }

  /// Clears all notifications for the user.
  Future<void> clearAll(String userId) async {
    try {
      final allDocs = await _userNotifications(userId).get();
      final batch = _firestore.batch();
      for (final doc in allDocs.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (_) {}
  }

  /// Checks and automatically delivers streak & quest reminders if none were sent recently.
  Future<void> checkStreakAndQuestAlerts(UserModel user) async {
    try {
      final recent = await _userNotifications(user.id)
          .where('type', isEqualTo: NotificationType.streakReminder.name)
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      final now = DateTime.now();

      if (recent.docs.isNotEmpty) {
        final lastSent = DateTime.tryParse(
          recent.docs.first.data()['timestamp']?.toString() ?? '',
        );
        if (lastSent != null && now.difference(lastSent).inHours < 12) {
          // Alert was sent less than 12 hours ago, skip
          return;
        }
      }

      // If user has a streak active, encourage them to maintain it
      if (user.streak > 0) {
        await sendNotification(
          userId: user.id,
          title: '🔥 Keep Your ${user.streak}-Day Streak Alive!',
          body: 'Complete your daily expedition quests today to defend your flame and unlock bonus XP!',
          type: NotificationType.streakReminder,
          data: {'route': 'home_quests'},
        );
      } else {
        // Welcome reminder to start a streak
        await sendNotification(
          userId: user.id,
          title: '📜 Today\'s Expedition Quests Are Live!',
          body: '3 new history quests await your discovery. Complete them today to ignite your explorer streak!',
          type: NotificationType.streakReminder,
          data: {'route': 'home_quests'},
        );
      }
    } catch (_) {}
  }
}
