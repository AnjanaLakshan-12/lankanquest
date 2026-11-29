import 'package:flutter/material.dart';

import '../config/app_colors.dart';

enum NotificationType {
  duelInvite,
  friendRequest,
  chatMessage,
  streakReminder,
  questCompleted,
  honorUnlocked,
  system,
}

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final bool isRead;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.data = const {},
    required this.timestamp,
    this.isRead = false,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map, String id) {
    NotificationType parsedType;
    try {
      parsedType = NotificationType.values.firstWhere(
        (t) => t.name == map['type'],
        orElse: () => NotificationType.system,
      );
    } catch (_) {
      parsedType = NotificationType.system;
    }

    return NotificationModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? 'Notification',
      body: map['body'] as String? ?? '',
      type: parsedType,
      data: map['data'] != null
          ? Map<String, dynamic>.from(map['data'] as Map)
          : {},
      timestamp: map['timestamp'] != null
          ? DateTime.tryParse(map['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
      isRead: map['isRead'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'body': body,
      'type': type.name,
      'data': data,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
    };
  }

  IconData get icon {
    switch (type) {
      case NotificationType.duelInvite:
        return Icons.flash_on_rounded;
      case NotificationType.friendRequest:
        return Icons.person_add_alt_1_rounded;
      case NotificationType.chatMessage:
        return Icons.chat_bubble_outline_rounded;
      case NotificationType.streakReminder:
        return Icons.local_fire_department_rounded;
      case NotificationType.questCompleted:
        return Icons.assignment_turned_in_rounded;
      case NotificationType.honorUnlocked:
        return Icons.military_tech_rounded;
      case NotificationType.system:
        return Icons.notifications_active_rounded;
    }
  }

  Color get accentColor {
    switch (type) {
      case NotificationType.duelInvite:
        return AppColors.primary;
      case NotificationType.friendRequest:
        return AppColors.primary;
      case NotificationType.chatMessage:
        return AppColors.primary;
      case NotificationType.streakReminder:
        return AppColors.onMint;
      case NotificationType.questCompleted:
        return AppColors.onMint;
      case NotificationType.honorUnlocked:
        return AppColors.onMint;
      case NotificationType.system:
        return AppColors.primary;
    }
  }

  String get actionLabel {
    switch (type) {
      case NotificationType.duelInvite:
        return 'Join Duel';
      case NotificationType.friendRequest:
        return 'View Requests';
      case NotificationType.chatMessage:
        return 'Reply';
      case NotificationType.streakReminder:
        return 'Play Now';
      case NotificationType.questCompleted:
        return 'View Quests';
      case NotificationType.honorUnlocked:
        return 'View Badges';
      case NotificationType.system:
        return 'View';
    }
  }
}
