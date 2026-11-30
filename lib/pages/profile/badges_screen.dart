import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../services/feedback_service.dart';
import '../../components/common/celebration_overlay.dart';
import '../../models/badge_model.dart';
import '../../services/badge_service.dart';
import '../../state/auth_provider.dart';

class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key, this.badgeService});

  final BadgeService? badgeService;

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  late final BadgeService _badgeService = widget.badgeService ?? BadgeService();
  String _selectedCategory = 'All';
  String _statusFilter = 'All'; // 'All', 'Unlocked', 'Locked'

  final List<String> _categories = [
    'All',
    'Exploration',
    'History',
    'Skill',
    'Social',
  ];

  String _calculateExplorerRank(int unlockedCount, int totalCount) {
    final ratio = unlockedCount / (totalCount > 0 ? totalCount : 1);
    if (ratio >= 0.9) return 'Lanka Grandmaster 👑';
    if (ratio >= 0.6) return 'Crown Scholar 🥇';
    if (ratio >= 0.3) return 'Royal Adventurer 🥈';
    return 'Novice Explorer 🥉';
  }

  void _showBadgeModal(BuildContext context, BadgeModel badge, bool isUnlocked) {
    if (isUnlocked) {
      FeedbackService.victoryPulse();
    } else {
      FeedbackService.buttonClick();
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _BadgeDetailSheet(
        badge: badge,
        isUnlocked: isUnlocked,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final userId = user?.id ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Royal Honors & Badges',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Honors Information',
            icon: const Icon(Icons.info_outline_rounded, color: AppColors.textPrimary),
            onPressed: () {
              FeedbackService.buttonClick();
              _showInfoDialog(context);
            },
          ),
        ],
      ),
      body: StreamBuilder<Set<String>>(
        stream: userId.isNotEmpty
            ? _badgeService.streamUnlockedBadgeIds(userId)
            : Stream.value(BadgeService.unlockedBadgeIds),
        builder: (context, snapshot) {
          final unlockedIds = snapshot.data ?? BadgeService.unlockedBadgeIds;
          final totalCount = lankaQuestBadgeCatalog.length;
          final unlockedCount = lankaQuestBadgeCatalog
              .where((b) => unlockedIds.contains(b.id))
              .length;

          final totalXpEarned = lankaQuestBadgeCatalog
              .where((b) => unlockedIds.contains(b.id))
              .fold(0, (sum, b) => sum + b.xpReward);

          final progressFraction =
              totalCount > 0 ? (unlockedCount / totalCount).clamp(0.0, 1.0) : 0.0;

          // Filter by category and status
          final filteredBadges = lankaQuestBadgeCatalog.where((badge) {
            final matchesCat =
                _selectedCategory == 'All' || badge.category == _selectedCategory;
            final isUnlocked = unlockedIds.contains(badge.id);
            final matchesStatus = _statusFilter == 'All' ||
                (_statusFilter == 'Unlocked' && isUnlocked) ||
                (_statusFilter == 'Locked' && !isUnlocked);

            return matchesCat && matchesStatus;
          }).toList();

          return CustomScrollView(
            slivers: [
              // 1. Hero Trophy Vault Showcase Banner
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: _HeroVaultBanner(
                    unlockedCount: unlockedCount,
                    totalCount: totalCount,
                    totalXpEarned: totalXpEarned,
                    progressFraction: progressFraction,
                    explorerRank: _calculateExplorerRank(unlockedCount, totalCount),
                  ),
                ),
              ),

              // 2. Category & Status Filter Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Chips
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final cat = _categories[index];
                            final isSelected = _selectedCategory == cat;

                            return FilterChip(
                              label: Text(
                                cat,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: AppColors.primary,
                              backgroundColor: AppColors.surface,
                              side: BorderSide(
                                color: isSelected ? AppColors.primary : AppColors.border,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              onSelected: (_) {
                                FeedbackService.selectionPulse();
                                setState(() => _selectedCategory = cat);
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Status Quick Tabs (All, Unlocked, Locked)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildStatusTab('All', totalCount),
                          _buildStatusTab('Unlocked', unlockedCount),
                          _buildStatusTab('Locked', totalCount - unlockedCount),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // 3. Responsive 2-Column Achievement Grid
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                sliver: filteredBadges.isEmpty
                    ? SliverToBoxAdapter(
                        child: Container(
                          padding: const EdgeInsets.all(40),
                          child: Center(
                            child: Column(
                              children: const [
                                Icon(
                                  Icons.military_tech_outlined,
                                  size: 48,
                                  color: AppColors.textMuted,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'No badges in this filter',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio:
                              0.72 * 160 /
                              (100 + MediaQuery.textScalerOf(context).scale(60)),
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final badge = filteredBadges[index];
                            final isUnlocked = unlockedIds.contains(badge.id);

                            return _BadgeCard(
                              badge: badge,
                              isUnlocked: isUnlocked,
                              onTap: () => _showBadgeModal(context, badge, isUnlocked),
                            );
                          },
                          childCount: filteredBadges.length,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusTab(String label, int count) {
    final isSelected = _statusFilter == label;
    return GestureDetector(
      onTap: () {
        FeedbackService.selectionPulse();
        setState(() => _statusFilter = label);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.15)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          '$label ($count)',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: const [
            Icon(Icons.workspace_premium_rounded, color: AppColors.accentGold),
            SizedBox(width: 10),
            Text('Royal Honors System'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Honors recognize milestones in your Sri Lankan heritage journey.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            SizedBox(height: 14),
            Text('🥉 Bronze: Entry milestones (+50-75 XP)'),
            SizedBox(height: 6),
            Text('🥈 Silver: Multi-district & skill achievements (+100 XP)'),
            SizedBox(height: 6),
            Text('🥇 Gold: Mastery of chronology & 3D AR ruins (+120-200 XP)'),
            SizedBox(height: 6),
            Text('👑 Legendary: Ceylon Grandmaster supreme status (+500 XP)'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Understood'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Hero Trophy Vault Showcase Banner
// ---------------------------------------------------------------------------
class _HeroVaultBanner extends StatelessWidget {
  const _HeroVaultBanner({
    required this.unlockedCount,
    required this.totalCount,
    required this.totalXpEarned,
    required this.progressFraction,
    required this.explorerRank,
  });

  final int unlockedCount;
  final int totalCount;
  final int totalXpEarned;
  final double progressFraction;
  final String explorerRank;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primaryDark,
            AppColors.primary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Rank Tag & XP Badge
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.accentGold.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(
                    explorerRank,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentGold,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.flash_on_rounded,
                        size: 14,
                        color: AppColors.goldInk,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '+$totalXpEarned XP',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.goldInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Main Header Title with Medallion Icon
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.15),
                  border: Border.all(color: AppColors.accentGold, width: 2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.accentGold,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Royal Trophy Hall',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$unlockedCount of $totalCount Royal Honors Unlocked',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progressFraction,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentGold),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${(progressFraction * 100).toInt()}% Completed',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.accentGold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Achievement Card Widget (for 2-Column Grid)
// ---------------------------------------------------------------------------
class _BadgeCard extends StatelessWidget {
  const _BadgeCard({
    required this.badge,
    required this.isUnlocked,
    required this.onTap,
  });

  final BadgeModel badge;
  final bool isUnlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tier = badge.tier;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUnlocked
              ? AppColors.surface
              : AppColors.surfaceElevated.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isUnlocked
                ? tier.color.withValues(alpha: 0.6)
                : AppColors.border,
            width: isUnlocked ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isUnlocked
                  ? tier.color.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Medallion with Tier Rim
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: isUnlocked
                          ? tier.gradientColors
                          : [Colors.grey.shade400, Colors.grey.shade600],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      if (isUnlocked)
                        BoxShadow(
                          color: tier.color.withValues(alpha: 0.35),
                          blurRadius: 12,
                        ),
                    ],
                  ),
                  padding: const EdgeInsets.all(3),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isUnlocked ? AppColors.surface : Colors.grey.shade200,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        isUnlocked ? badge.icon : Icons.lock_rounded,
                        color: isUnlocked ? tier.color : Colors.grey.shade500,
                        size: 26,
                      ),
                    ),
                  ),
                ),
                if (isUnlocked)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 11,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Tier & XP Tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: isUnlocked
                    ? tier.color.withValues(alpha: 0.12)
                    : Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${tier.label.toUpperCase()} · +${badge.xpReward} XP',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: isUnlocked ? tier.color : AppColors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 6),

            // Badge Title
            Text(
              badge.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isUnlocked ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),

            // Short Description
            Expanded(
              child: Text(
                badge.description,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                  height: 1.25,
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
// 3. Interactive Modal Inspection Sheet (Full Lore & Details)
// ---------------------------------------------------------------------------
class _BadgeDetailSheet extends StatelessWidget {
  const _BadgeDetailSheet({
    required this.badge,
    required this.isUnlocked,
  });

  final BadgeModel badge;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    final tier = badge.tier;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 25,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // Large Glowing Medallion Emblem
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: isUnlocked
                        ? tier.gradientColors
                        : [Colors.grey.shade400, Colors.grey.shade600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    if (isUnlocked)
                      BoxShadow(
                        color: tier.color.withValues(alpha: 0.4),
                        blurRadius: 22,
                        offset: const Offset(0, 6),
                      ),
                  ],
                ),
                padding: const EdgeInsets.all(4),
                child: Container(
                  decoration: BoxDecoration(
                    color: isUnlocked ? AppColors.surface : Colors.grey.shade200,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      isUnlocked ? badge.icon : Icons.lock_rounded,
                      color: isUnlocked ? tier.color : Colors.grey.shade600,
                      size: 46,
                    ),
                  ),
                ),
              ),
              if (isUnlocked)
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),

          // Tier Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: tier.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: tier.color.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.workspace_premium_rounded, size: 16, color: tier.color),
                const SizedBox(width: 6),
                Text(
                  '${tier.label.toUpperCase()} HONOR · +${badge.xpReward} XP',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: tier.color,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Title
          Text(
            badge.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),

          // Description
          Text(
            badge.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),

          // Historical Lore Box
          if (badge.lore.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Text('📜', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      badge.lore,
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textPrimary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Status & Action
          SizedBox(
            width: double.infinity,
            child: isUnlocked
                ? ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      CelebrationOverlay.show(
                        context,
                        title: '${badge.title} Unlocked!',
                        subtitle: 'Honor verified in your permanent record.',
                        xpAwarded: badge.xpReward,
                      );
                    },
                    icon: const Icon(Icons.celebration_rounded, size: 18),
                    label: const Text('Celebrate Honor'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.lock_outline_rounded, size: 16, color: AppColors.textMuted),
                        SizedBox(width: 8),
                        Text(
                          'Complete expedition challenges to unlock',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
