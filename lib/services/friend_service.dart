import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/friend_request_model.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';
import 'notification_service.dart';

class FriendService {
  static final FriendService _instance = FriendService._internal();
  factory FriendService() => _instance;
  FriendService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Real-time stream of pending friend requests sent TO the current user
  Stream<List<FriendRequestModel>> getIncomingRequestsStream(
    String currentUserId,
  ) {
    return _firestore
        .collection('friend_requests')
        .where('toUserId', isEqualTo: currentUserId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => FriendRequestModel.fromMap(doc.data(), doc.id))
              .where((req) => req.status == 'pending')
              .toList();
        });
  }

  /// Real-time stream of friends list for the current user
  Stream<List<UserModel>> getFriendsStream(List<String> friendIds) {
    if (friendIds.isEmpty) {
      return Stream.value(<UserModel>[]);
    }

    // Firestore allows 'whereIn' queries up to 30 items
    final queryIds = friendIds.take(30).toList();

    return _firestore
        .collection('users')
        .where(FieldPath.documentId, whereIn: queryIds)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => UserModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  /// Find another explorer by Explorer Code (e.g. LQ-7821 or 7821) or Student Email
  Future<UserModel?> findUserByCodeOrEmail(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return null;

    final upper = cleanQuery.toUpperCase();
    final lower = cleanQuery.toLowerCase();

    // 1. Search by Explorer Code (exact uppercase)
    final codeSnapshot = await _firestore
        .collection('users')
        .where('explorerCode', isEqualTo: upper)
        .limit(1)
        .get();

    if (codeSnapshot.docs.isNotEmpty) {
      final doc = codeSnapshot.docs.first;
      return UserModel.fromMap(doc.data(), doc.id);
    }

    // 1b. If user omitted "LQ-" prefix, try adding it
    if (!upper.startsWith('LQ-') && !cleanQuery.contains('@')) {
      final prefixedSnapshot = await _firestore
          .collection('users')
          .where('explorerCode', isEqualTo: 'LQ-$upper')
          .limit(1)
          .get();

      if (prefixedSnapshot.docs.isNotEmpty) {
        final doc = prefixedSnapshot.docs.first;
        return UserModel.fromMap(doc.data(), doc.id);
      }
    }

    // 2. Search by Email (lowercase)
    final emailSnapshot = await _firestore
        .collection('users')
        .where('email', isEqualTo: lower)
        .limit(1)
        .get();

    if (emailSnapshot.docs.isNotEmpty) {
      final doc = emailSnapshot.docs.first;
      return UserModel.fromMap(doc.data(), doc.id);
    }

    // 2b. Fallback: exact-case email if stored with mixed case
    if (cleanQuery != lower) {
      final exactEmailSnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: cleanQuery)
          .limit(1)
          .get();

      if (exactEmailSnapshot.docs.isNotEmpty) {
        final doc = exactEmailSnapshot.docs.first;
        return UserModel.fromMap(doc.data(), doc.id);
      }
    }

    return null;
  }

  /// Send a friend request to a target explorer
  /// Returns null on success, or an error message string
  Future<String?> sendFriendRequest({
    required UserModel fromUser,
    required String targetQuery,
  }) async {
    try {
      if (FirebaseAuth.instance.currentUser == null) {
        return 'Please sign in to send friend requests.';
      }

      final targetUser = await findUserByCodeOrEmail(targetQuery);
      if (targetUser == null) {
        return 'No explorer found with code or email "$targetQuery".';
      }

      if (targetUser.id == fromUser.id) {
        return 'You cannot send a friend request to yourself.';
      }

      if (fromUser.friendIds.contains(targetUser.id)) {
        return '${targetUser.name} is already your adventure friend!';
      }

      // Check if a request is already pending (single-field query to avoid index errors)
      final outgoing = await _firestore
          .collection('friend_requests')
          .where('fromUserId', isEqualTo: fromUser.id)
          .get();

      final alreadyPending = outgoing.docs.any((doc) {
        final data = doc.data();
        return data['toUserId'] == targetUser.id &&
            data['status'] == 'pending';
      });

      if (alreadyPending) {
        return 'You already sent a request to ${targetUser.name}. Awaiting their reply!';
      }

      // Check if the target already sent us a request!
      final incoming = await _firestore
          .collection('friend_requests')
          .where('toUserId', isEqualTo: fromUser.id)
          .get();

      final reverseDocs = incoming.docs.where((doc) {
        final data = doc.data();
        return data['fromUserId'] == targetUser.id &&
            data['status'] == 'pending';
      }).toList();

      if (reverseDocs.isNotEmpty) {
        // Automatically accept since both want to be friends!
        final reverseRequest = FriendRequestModel.fromMap(
          reverseDocs.first.data(),
          reverseDocs.first.id,
        );
        await acceptFriendRequest(reverseRequest);
        return null;
      }

      // Create new friend request
      await _firestore.collection('friend_requests').add({
        'fromUserId': fromUser.id,
        'fromUserName': fromUser.name,
        'fromUserAvatarId': fromUser.avatarId,
        'fromUserLevel': fromUser.level,
        'fromUserTitle': fromUser.levelTitle,
        'toUserId': targetUser.id,
        'status': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
      });

      // Send in-app notification to the target user
      await NotificationService().sendNotification(
        userId: targetUser.id,
        title: '👥 Adventure Friend Request',
        body:
            '${fromUser.name} (LVL ${fromUser.level} · ${fromUser.levelTitle}) wants to connect!',
        type: NotificationType.friendRequest,
        data: {'fromUserId': fromUser.id, 'fromUserName': fromUser.name},
      );

      return null;
    } on FirebaseException catch (e) {
      debugPrint('Friend request FirebaseException: ${e.code} - ${e.message}');
      if (e.code == 'permission-denied') {
        return 'Permission denied by Firestore rules. Please ensure you are signed in.';
      }
      return 'Could not send friend request (${e.code}). Check your connection.';
    } catch (e) {
      debugPrint('Friend request error: $e');
      return 'Could not send friend request. Check your connection.';
    }
  }

  /// Accept an incoming friend request
  Future<void> acceptFriendRequest(FriendRequestModel request) async {
    try {
      final batch = _firestore.batch();

      // 1. Mark request accepted
      final reqDoc = _firestore.collection('friend_requests').doc(request.id);
      batch.update(reqDoc, {'status': 'accepted'});

      // 2. Add sender to receiver's friendIds
      final receiverDoc = _firestore.collection('users').doc(request.toUserId);
      batch.update(receiverDoc, {
        'friendIds': FieldValue.arrayUnion([request.fromUserId]),
      });

      // 3. Add receiver to sender's friendIds
      final senderDoc = _firestore.collection('users').doc(request.fromUserId);
      batch.update(senderDoc, {
        'friendIds': FieldValue.arrayUnion([request.toUserId]),
      });

      await batch.commit();

      // Notify the requester that their friend request was accepted
      await NotificationService().sendNotification(
        userId: request.fromUserId,
        title: '🎉 Friend Request Accepted!',
        body:
            'You and your new adventure buddy are now connected! Start a chat or challenge them to a duel.',
        type: NotificationType.friendRequest,
        data: {'friendId': request.toUserId},
      );
    } catch (e) {
      debugPrint('Accept friend request error: $e');
    }
  }

  /// Decline an incoming friend request
  Future<void> declineFriendRequest(String requestId) async {
    try {
      await _firestore.collection('friend_requests').doc(requestId).update({
        'status': 'declined',
      });
    } catch (e) {
      debugPrint('Decline friend request error: $e');
    }
  }

  /// Remove an existing friend
  Future<void> removeFriend(String currentUserId, String friendId) async {
    try {
      final batch = _firestore.batch();
      batch.update(_firestore.collection('users').doc(currentUserId), {
        'friendIds': FieldValue.arrayRemove([friendId]),
      });
      batch.update(_firestore.collection('users').doc(friendId), {
        'friendIds': FieldValue.arrayRemove([currentUserId]),
      });
      await batch.commit();
    } catch (e) {
      debugPrint('Remove friend error: $e');
    }
  }
}
