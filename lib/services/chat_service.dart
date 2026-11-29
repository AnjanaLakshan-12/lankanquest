import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_message_model.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';
import 'notification_service.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Returns a deterministic chat ID for two users so both always land in the same conversation.
  String getChatId(String userA, String userB) {
    return userA.compareTo(userB) < 0 ? '${userA}_$userB' : '${userB}_$userA';
  }

  /// Real-time stream of the last 100 messages ordered newest first (for reverse-scrolling list).
  Stream<List<ChatMessageModel>> getMessagesStream(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ChatMessageModel.fromMap(doc.data(), doc.id);
          }).toList();
        });
  }

  /// Sends a text message or duel invite and updates conversation metadata.
  Future<void> sendMessage({
    required String chatId,
    required UserModel sender,
    required String recipientId,
    required String text,
    bool isDuelInvite = false,
    String? duelCode,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty && !isDuelInvite) return;

    final messageData = {
      'senderId': sender.id,
      'senderName': sender.name,
      'senderAvatarId': sender.avatarId,
      'text': trimmed.isNotEmpty
          ? trimmed
          : (isDuelInvite ? '⚔️ 1v1 Duel Challenge!' : ''),
      'timestamp': DateTime.now().toIso8601String(),
      'isDuelInvite': isDuelInvite,
      'duelCode': duelCode,
    };

    // 1. Add message doc
    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add(messageData);

    // 2. Update chat metadata
    await _firestore.collection('chats').doc(chatId).set({
      'participants': [sender.id, recipientId],
      'lastMessage': isDuelInvite ? '⚔️ 1v1 Duel Challenge!' : trimmed,
      'lastSenderId': sender.id,
      'lastMessageTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // 3. Send notification to recipient for normal chat messages
    if (!isDuelInvite && trimmed.isNotEmpty) {
      await NotificationService().sendNotification(
        userId: recipientId,
        title: '💬 Message from ${sender.name}',
        body: trimmed.length > 60 ? '${trimmed.substring(0, 57)}...' : trimmed,
        type: NotificationType.chatMessage,
        data: {
          'chatId': chatId,
          'senderId': sender.id,
          'senderName': sender.name,
        },
      );
    }
  }

  /// Creates and sends an instant 1v1 duel invite with room code.
  Future<void> sendDuelInvite({
    required String chatId,
    required UserModel sender,
    required String recipientId,
    required String duelRoomCode,
  }) async {
    await sendMessage(
      chatId: chatId,
      sender: sender,
      recipientId: recipientId,
      text: '⚔️ Challenged you to a 1v1 History Duel! Room Code: $duelRoomCode',
      isDuelInvite: true,
      duelCode: duelRoomCode,
    );

    // Send high-priority duel challenge notification
    await NotificationService().sendNotification(
      userId: recipientId,
      title: '⚔️ 1v1 Duel Challenge!',
      body:
          '${sender.name} challenged you to a 1v1 history duel (Room: $duelRoomCode)!',
      type: NotificationType.duelInvite,
      data: {
        'roomCode': duelRoomCode,
        'senderId': sender.id,
        'senderName': sender.name,
      },
    );
  }
}
