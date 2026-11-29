import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../services/feedback_service.dart';
import '../../models/avatar_model.dart';
import '../../models/user_model.dart';
import '../../state/auth_provider.dart';
import '../profile/friends_screen.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key, this.firestore});

  final FirebaseFirestore? firestore;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late Stream<QuerySnapshot<Map<String, dynamic>>> _rankingsStream;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        FeedbackService.selectionPulse();
      }
    });
    _loadRankings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadRankings() {
    _rankingsStream = (widget.firestore ?? FirebaseFirestore.instance)
        .collection('users')
        .orderBy('xp', descending: true)
        .limit(50)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final currentUser = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.emoji_events_rounded, color: AppColors.onMint),
            SizedBox(width: 10),
            Text(
              'Hall of Explorers',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TabBar(
              controller: _tabController,
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              tabs: const [
                Tab(text: '🌐 All-Time'),
                Tab(text: '👥 Friends'),
              ],
            ),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _rankingsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load rankings. Please try again later.'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final allPlayers = snapshot.data!.docs
              .map((doc) => {...doc.data(), 'id': doc.id})
              .toList();

          return TabBarView(
            controller: _tabController,
            children: [
              // 1. All-Time Tab
              _LeaderboardTabView(
                players: allPlayers,
                currentUser: currentUser,
              ),

              // 3. Friends Tab
              _FriendsLeaderboardTabView(
                allPlayers: allPlayers,
                currentUser: currentUser,
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Standard Leaderboard Tab View (Podium + Rank List + Sticky Footer)
// ---------------------------------------------------------------------------
class _LeaderboardTabView extends StatelessWidget {
  const _LeaderboardTabView({required this.players, required this.currentUser});

  final List<Map<String, dynamic>> players;
  final UserModel? currentUser;

  @override
  Widget build(BuildContext context) {
    if (players.isEmpty) {
      return const Center(child: Text('No explorer records yet.'));
    }

    final top1 = players.isNotEmpty ? players[0] : null;
    final top2 = players.length > 1 ? players[1] : null;
    final top3 = players.length > 2 ? players[2] : null;
    final restPlayers = players.length > 3
        ? players.sublist(3)
        : <Map<String, dynamic>>[];

    // Calculate current user's standing
    final myIndex = players.indexWhere((p) => p['id'] == currentUser?.id);
    final myRank = myIndex != -1 ? myIndex + 1 : null;
    final myXp = myIndex != -1
        ? (players[myIndex]['xp'] as num?)?.toInt() ?? 0
        : 0;
    final xpToNext = (myIndex > 0)
        ? ((players[myIndex - 1]['xp'] as num?)?.toInt() ?? 0) - myXp
        : 0;

    return Stack(
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              children: [
                // Grand Royal Podium (Top 3)
                _GrandRoyalPodium(top1: top1, top2: top2, top3: top3),
                const SizedBox(height: 24),

                const Text(
                  'All Explorers',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),

                // Player List (#4 and below)
                ...restPlayers.asMap().entries.map((entry) {
                  final rank = entry.key + 4;
                  final player = entry.value;
                  final isMe = player['id'] == currentUser?.id;

                  return _PlayerRankCard(
                    rank: rank,
                    player: player,
                    isCurrentUser: isMe,
                  );
                }),
              ],
            ),
          ),
        ),

        // Sticky "Your Standing" Floating Bar at the bottom
        if (myRank != null && currentUser != null)
          Positioned(
            left: 20,
            right: 20,
            bottom: 16,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: _MyStandingStickyBar(
                  rank: myRank,
                  user: currentUser!,
                  xp: myXp,
                  xpToNextRank: xpToNext,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Friends Leaderboard Tab View
// ---------------------------------------------------------------------------
class _FriendsLeaderboardTabView extends StatelessWidget {
  const _FriendsLeaderboardTabView({
    required this.allPlayers,
    required this.currentUser,
  });

  final List<Map<String, dynamic>> allPlayers;
  final UserModel? currentUser;

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Center(child: Text('Sign in to view friends.'));
    }

    final friendIds = Set<String>.from(currentUser!.friendIds)
      ..add(currentUser!.id);
    final friendPlayers = allPlayers
        .where((p) => friendIds.contains(p['id']))
        .toList();

    if (friendPlayers.length <= 1) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.people_outline_rounded,
                size: 64,
                color: AppColors.onMint,
              ),
              const SizedBox(height: 16),
              const Text(
                'No Adventure Friends Yet',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add your friends using their Explorer Code to compare scores and challenge each other!',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  FeedbackService.buttonClick();
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const FriendsScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.person_add_rounded),
                label: const Text('Add Friends'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return _LeaderboardTabView(
      players: friendPlayers,
      currentUser: currentUser,
    );
  }
}

// ---------------------------------------------------------------------------
// 🏆 The Grand Royal Podium (Top 3)
// ---------------------------------------------------------------------------
class _GrandRoyalPodium extends StatelessWidget {
  const _GrandRoyalPodium({
    required this.top1,
    required this.top2,
    required this.top3,
  });

  final Map<String, dynamic>? top1;
  final Map<String, dynamic>? top2;
  final Map<String, dynamic>? top3;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: AppColors.surfaceElevated.withValues(alpha: 0.9),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // #2 Silver Runner-Up (Left)
          if (top2 != null)
            Expanded(
              child: _PodiumPillar(
                rank: 2,
                player: top2!,
                pillarHeight: 110,
                podiumColor: const Color(0xFF94A3B8), // Silver
                badgeColor: const Color(0xFFCBD5E1),
              ),
            ),
          const SizedBox(width: 8),

          // #1 Champion (Center - Tallest)
          if (top1 != null)
            Expanded(
              child: _PodiumPillar(
                rank: 1,
                player: top1!,
                pillarHeight: 148,
                podiumColor: AppColors.onMint, // Royal Gold
                badgeColor: const Color(0xFFFDE68A),
                isChampion: true,
              ),
            ),
          const SizedBox(width: 8),

          // #3 Bronze Challenger (Right)
          if (top3 != null)
            Expanded(
              child: _PodiumPillar(
                rank: 3,
                player: top3!,
                pillarHeight: 88,
                podiumColor: const Color(0xFFD97706), // Terracotta Bronze
                badgeColor: const Color(0xFFFCD34D),
              ),
            ),
        ],
      ),
    );
  }
}

class _PodiumPillar extends StatelessWidget {
  const _PodiumPillar({
    required this.rank,
    required this.player,
    required this.pillarHeight,
    required this.podiumColor,
    required this.badgeColor,
    this.isChampion = false,
  });

  final int rank;
  final Map<String, dynamic> player;
  final double pillarHeight;
  final Color podiumColor;
  final Color badgeColor;
  final bool isChampion;

  @override
  Widget build(BuildContext context) {
    final avatarId = player['avatarId'] as String? ?? 'avatar_scout';
    final avatar = lankaQuestAvatars.firstWhere(
      (a) => a.id == avatarId,
      orElse: () => lankaQuestAvatars.first,
    );
    final name = (player['name'] as String?)?.trim() ?? 'Explorer';
    final xp = (player['xp'] as num?)?.toInt() ?? 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Crown for #1 Champion
        if (isChampion) ...[
          const Text('👑', style: TextStyle(fontSize: 24)),
          const SizedBox(height: 2),
        ] else ...[
          const SizedBox(height: 28),
        ],

        // Avatar Circle with Ring
        Container(
          width: isChampion ? 56 : 48,
          height: isChampion ? 56 : 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: podiumColor, width: isChampion ? 3 : 2),
            boxShadow: [
              BoxShadow(
                color: podiumColor.withValues(alpha: 0.35),
                blurRadius: 10,
              ),
            ],
          ),
          child: Center(
            child: Text(
              avatar.emoji,
              style: TextStyle(fontSize: isChampion ? 28 : 22),
            ),
          ),
        ),
        const SizedBox(height: 6),

        // Name
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isChampion ? 13 : 11,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),

        // XP
        Text(
          '$xp XP',
          style: TextStyle(
            fontSize: isChampion ? 12 : 10,
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),

        // 3D-Style Podium Pillar
        Container(
          height: pillarHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                podiumColor.withValues(alpha: 0.35),
                podiumColor.withValues(alpha: 0.1),
              ],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            border: Border.all(
              color: podiumColor.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$rank',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Player Rank Card (#4 and below)
// ---------------------------------------------------------------------------
class _PlayerRankCard extends StatelessWidget {
  const _PlayerRankCard({
    required this.rank,
    required this.player,
    required this.isCurrentUser,
  });

  final int rank;
  final Map<String, dynamic> player;
  final bool isCurrentUser;

  @override
  Widget build(BuildContext context) {
    final avatarId = player['avatarId'] as String? ?? 'avatar_scout';
    final avatar = lankaQuestAvatars.firstWhere(
      (a) => a.id == avatarId,
      orElse: () => lankaQuestAvatars.first,
    );
    final name = (player['name'] as String?)?.trim() ?? 'Explorer';
    final level = (player['level'] as num?)?.toInt() ?? 1;
    final levelTitle = player['levelTitle'] as String? ?? 'Explorer';
    final xp = (player['xp'] as num?)?.toInt() ?? 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isCurrentUser
              ? AppColors.primary.withValues(alpha: 0.25)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isCurrentUser
                ? AppColors.onMint
                : AppColors.surfaceElevated.withValues(alpha: 0.8),
            width: isCurrentUser ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Rank Number
            SizedBox(
              width: 32,
              child: Text(
                '#$rank',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isCurrentUser
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Avatar Emoji Circle
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.background,
                border: Border.all(
                  color: avatar.primaryColor.withValues(alpha: 0.5),
                ),
              ),
              child: Center(
                child: Text(avatar.emoji, style: const TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(width: 12),

            // Name & Title
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isCurrentUser
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (isCurrentUser) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.onMint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'YOU',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'LVL $level · $levelTitle',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // XP Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$xp XP',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onMint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sticky "Your Standing" Floating Bar
// ---------------------------------------------------------------------------
class _MyStandingStickyBar extends StatelessWidget {
  const _MyStandingStickyBar({
    required this.rank,
    required this.user,
    required this.xp,
    required this.xpToNextRank,
  });

  final int rank;
  final UserModel user;
  final int xp;
  final int xpToNextRank;

  @override
  Widget build(BuildContext context) {
    final avatar = lankaQuestAvatars.firstWhere(
      (a) => a.id == user.avatarId,
      orElse: () => lankaQuestAvatars.first,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.onMint, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Rank Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.onMint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '#$rank',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.onPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Avatar
          Text(avatar.emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),

          // Name & Next Rank Tip
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Your Standing',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  xpToNextRank > 0
                      ? '🔥 $xpToNextRank XP behind #${rank - 1}'
                      : '🏆 You hold the highest rank!',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.onMint,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Total XP
          Text(
            '$xp XP',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
