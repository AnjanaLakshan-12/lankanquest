import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../services/feedback_service.dart';
import '../../models/notification_model.dart';
import '../../models/user_model.dart';
import '../../services/multiplayer_service.dart';
import '../../services/notification_service.dart';
import '../../state/auth_provider.dart';
import '../multiplayer/match_lobby_screen.dart';
import '../profile/badges_screen.dart';
import '../profile/friends_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _notificationService = NotificationService();
  final MultiplayerService _multiplayerService = MultiplayerService();

  String _selectedFilter = 'All';
  String? _joiningCode;

  final List<String> _filters = [
    'All',
    '⚔️ Duels',
    '👥 Social',
    '🔥 Quests & Honors',
  ];

  String _formatRelativeTime(DateTime dt) {
    final now = DateTime.now();
    final difference = now.difference(dt);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dt.day}/${dt.month}';
    }
  }

  String _getDateGroup(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final itemDate = DateTime(dt.year, dt.month, dt.day);
    final diffDays = today.difference(itemDate).inDays;

    if (diffDays == 0) {
      return 'TODAY';
    } else if (diffDays == 1) {
      return 'YESTERDAY';
    } else if (diffDays < 7) {
      return 'THIS WEEK';
    } else {
      return 'EARLIER';
    }
  }

  bool _matchesFilter(NotificationModel notification) {
    if (_selectedFilter == 'All') return true;
    if (_selectedFilter == '⚔️ Duels') {
      return notification.type == NotificationType.duelInvite;
    }
    if (_selectedFilter == '👥 Social') {
      return notification.type == NotificationType.friendRequest ||
          notification.type == NotificationType.chatMessage;
    }
    if (_selectedFilter == '🔥 Quests & Honors') {
      return notification.type == NotificationType.streakReminder ||
          notification.type == NotificationType.questCompleted ||
          notification.type == NotificationType.honorUnlocked;
    }
    return true;
  }

  void _handleAction(
    BuildContext context,
    UserModel currentUser,
    NotificationModel notification,
  ) async {
    FeedbackService.buttonClick();

    if (!notification.isRead) {
      _notificationService.markAsRead(currentUser.id, notification.id);
    }

    switch (notification.type) {
      case NotificationType.duelInvite:
        final roomCode = notification.data['roomCode'] as String?;
        if (roomCode != null && roomCode.isNotEmpty) {
          setState(() => _joiningCode = roomCode);
          try {
            final match = await _multiplayerService.joinMatchWithCode(
              roomCode: roomCode,
              userId: currentUser.id,
              userName: currentUser.name,
            );
            if (!mounted || !context.mounted) return;

            if (match == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Duel room is no longer available.'),
                  backgroundColor: AppColors.error,
                ),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => MatchLobbyScreen(
                    matchId: match.id,
                    isHost: match.hostId == currentUser.id,
                  ),
                ),
              );
            }
          } catch (e) {
            if (mounted && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Could not join duel: $e'),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          } finally {
            if (mounted) setState(() => _joiningCode = null);
          }
        }
        break;

      case NotificationType.friendRequest:
      case NotificationType.chatMessage:
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const FriendsScreen()),
        );
        break;

      case NotificationType.honorUnlocked:
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const BadgesScreen()),
        );
        break;

      case NotificationType.streakReminder:
      case NotificationType.questCompleted:
      case NotificationType.system:
        Navigator.pop(context);
        break;
    }
  }

  void _showClearConfirmDialog(String userId) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Clear All Notifications?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'This will remove all activity records from your notification feed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              FeedbackService.confirmImpact();
              await _notificationService.clearAll(userId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Notifications')),
        body: const Center(child: Text('Sign in to view notifications.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Mark all as read',
            icon: const Icon(Icons.done_all_rounded, color: AppColors.primary),
            onPressed: () {
              FeedbackService.selectionPulse();
              _notificationService.markAllAsRead(user.id);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<List<NotificationModel>>(
          stream: _notificationService.streamNotifications(user.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final allNotifications = snapshot.data ?? [];
            final unreadCount = allNotifications.where((n) => !n.isRead).length;
            final filtered = allNotifications.where(_matchesFilter).toList();

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // 1. Clean Header (Title + Unread Badge + Clear All)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'Notifications',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        if (unreadCount > 0) ...[
                          const SizedBox(width: 10),
                          Container(
                            constraints: const BoxConstraints(minWidth: 22),
                            height: 22,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '$unreadCount',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (allNotifications.isNotEmpty)
                          TextButton(
                            onPressed: () => _showClearConfirmDialog(user.id),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Clear All',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // 2. Filter Chips
                SliverToBoxAdapter(
                  child: Container(
                    height: 38,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _filters.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final filter = _filters[index];
                        final isSelected = _selectedFilter == filter;

                        return ChoiceChip(
                          label: Text(
                            filter,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.cardBorder,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          showCheckmark: false,
                          onSelected: (_) {
                            FeedbackService.selectionPulse();
                            setState(() => _selectedFilter = filter);
                          },
                        );
                      },
                    ),
                  ),
                ),

                // 3. Empty State
                if (filtered.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: const BoxDecoration(
                                color: AppColors.lavenderSurface,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.notifications_none_rounded,
                                  color: AppColors.primary,
                                  size: 32,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'All Caught Up!',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'When friends challenge you to duels or quest alerts trigger, they will appear here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  // 4. Date-Grouped Notification Cards
                  ..._buildGroupedNotificationSlivers(filtered, user),

                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildGroupedNotificationSlivers(
    List<NotificationModel> notifications,
    UserModel user,
  ) {
    // Group notifications by date bucket
    final Map<String, List<NotificationModel>> groups = {
      'TODAY': [],
      'YESTERDAY': [],
      'THIS WEEK': [],
      'EARLIER': [],
    };

    for (final notif in notifications) {
      final bucket = _getDateGroup(notif.timestamp);
      groups[bucket]?.add(notif);
    }

    final List<Widget> slivers = [];

    for (final entry in groups.entries) {
      if (entry.value.isEmpty) continue;

      // Section Header (TODAY, YESTERDAY, etc.)
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              entry.key,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      );

      // Cards inside this bucket
      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = entry.value[index];
                return _buildCleanNotificationCard(item, user);
              },
              childCount: entry.value.length,
            ),
          ),
        ),
      );
    }

    return slivers;
  }

  Widget _buildCleanNotificationCard(NotificationModel item, UserModel user) {
    final isUnread = !item.isRead;
    final roomCode = item.data['roomCode'] as String?;
    final isJoiningThis =
        item.type == NotificationType.duelInvite &&
        _joiningCode != null &&
        roomCode != null &&
        _joiningCode == roomCode;
    final timeLabel = _formatRelativeTime(item.timestamp);

    final isReward = item.type == NotificationType.questCompleted ||
        item.type == NotificationType.honorUnlocked ||
        item.type == NotificationType.streakReminder;

    final iconBgColor =
        isReward ? AppColors.mintSurface : const Color(0xFFE8EFFF);
    final iconColor = isReward ? AppColors.onMint : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: Key(item.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: AppColors.error,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
        ),
        onDismissed: (_) {
          FeedbackService.buttonClick();
          _notificationService.deleteNotification(user.id, item.id);
        },
        child: Container(
          decoration: BoxDecoration(
            color: isUnread ? const Color(0xFFF3F6FF) : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isUnread
                  ? AppColors.primary.withValues(alpha: 0.18)
                  : AppColors.cardBorder,
              width: 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x06303653),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Blue vertical accent stripe on left edge for unread (matching reference)
              if (isUnread)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 3.5,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(16),
                      ),
                    ),
                  ),
                ),

              // Main Card Tap & Body
              InkWell(
                onTap: () {
                  if (!item.isRead) {
                    _notificationService.markAsRead(user.id, item.id);
                  }
                  _handleAction(context, user, item);
                },
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Circular Icon Pod
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: iconBgColor,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(item.icon, size: 21, color: iconColor),
                        ),
                      ),
                      const SizedBox(width: 13),

                      // Content Area
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header: Title & Time
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  timeLabel,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isUnread
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    color: isUnread
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),

                            // Description Body
                            Text(
                              item.body,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                                height: 1.35,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),

                            // Contextual Action Pill (for Duels & Social invites)
                            if (item.type == NotificationType.duelInvite ||
                                item.type == NotificationType.friendRequest) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isJoiningThis) ...[
                                      const SizedBox(
                                        width: 12,
                                        height: 12,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Text(
                                      isJoiningThis ? 'Joining...' : item.actionLabel,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 13,
                                      color: AppColors.primary,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
