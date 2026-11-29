class FriendRequestModel {
  final String id;
  final String fromUserId;
  final String fromUserName;
  final String fromUserAvatarId;
  final int fromUserLevel;
  final String fromUserTitle;
  final String toUserId;
  final String status; // 'pending' | 'accepted' | 'declined'
  final DateTime createdAt;

  const FriendRequestModel({
    required this.id,
    required this.fromUserId,
    required this.fromUserName,
    required this.fromUserAvatarId,
    required this.fromUserLevel,
    required this.fromUserTitle,
    required this.toUserId,
    required this.status,
    required this.createdAt,
  });

  factory FriendRequestModel.fromMap(Map<String, dynamic> map, String id) {
    return FriendRequestModel(
      id: id,
      fromUserId: map['fromUserId'] as String? ?? '',
      fromUserName: map['fromUserName'] as String? ?? 'Explorer',
      fromUserAvatarId: map['fromUserAvatarId'] as String? ?? 'avatar_scout',
      fromUserLevel: (map['fromUserLevel'] as num?)?.toInt() ?? 1,
      fromUserTitle: map['fromUserTitle'] as String? ?? 'Explorer',
      toUserId: map['toUserId'] as String? ?? '',
      status: map['status'] as String? ?? 'pending',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fromUserId': fromUserId,
      'fromUserName': fromUserName,
      'fromUserAvatarId': fromUserAvatarId,
      'fromUserLevel': fromUserLevel,
      'fromUserTitle': fromUserTitle,
      'toUserId': toUserId,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
