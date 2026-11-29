class ChatMessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String senderAvatarId;
  final String text;
  final DateTime timestamp;
  final bool isDuelInvite;
  final String? duelCode;

  const ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderAvatarId,
    required this.text,
    required this.timestamp,
    this.isDuelInvite = false,
    this.duelCode,
  });

  factory ChatMessageModel.fromMap(Map<String, dynamic> map, String id) {
    return ChatMessageModel(
      id: id,
      senderId: map['senderId'] as String? ?? '',
      senderName: map['senderName'] as String? ?? 'Explorer',
      senderAvatarId: map['senderAvatarId'] as String? ?? 'avatar_scout',
      text: map['text'] as String? ?? '',
      timestamp: map['timestamp'] != null
          ? DateTime.tryParse(map['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
      isDuelInvite: map['isDuelInvite'] as bool? ?? false,
      duelCode: map['duelCode'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'senderAvatarId': senderAvatarId,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      'isDuelInvite': isDuelInvite,
      'duelCode': duelCode,
    };
  }
}
