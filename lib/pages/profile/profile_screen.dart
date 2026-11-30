import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../components/common/difficulty_picker.dart';
import '../../components/common/quest_ui.dart';
import '../../models/difficulty_model.dart';
import '../../services/feedback_service.dart';
import '../../models/avatar_model.dart';
import '../../models/badge_model.dart';
import '../../models/user_model.dart';
import '../../services/badge_service.dart';
import '../../services/discovery_content_service.dart';
import '../../services/game_service.dart';
import '../../state/auth_provider.dart';
import '../conservation/conservation_fund_screen.dart';
import '../discoveries/discovery_collection_screen.dart';
import '../discoveries/podcasts_screen.dart';
import '../social/notifications_screen.dart';
import 'badges_screen.dart';
import 'friends_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _soundEnabled = true;
  bool _hapticsEnabled = true;
  bool _highContrastPins = true;

  void _showAvatarPicker(UserModel user) {
    FeedbackService.buttonClick();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => _AvatarPickerSheet(
        currentUser: user,
        onAvatarSelected: (selectedAvatarId) async {
          Navigator.pop(ctx);
          final auth = context.read<AuthProvider>();
          final success = await auth.updateProfile(
            name: user.name,
            levelTitle: user.levelTitle,
            avatarId: selectedAvatarId,
          );
          if (!mounted) return;
          if (success) {
            FeedbackService.victoryPulse();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: AppColors.primary,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                content: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: AppColors.onMint),
                    SizedBox(width: 10),
                    Text(
                      'Explorer avatar equipped!',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }

  void _showEditProfileDialog(UserModel user) {
    FeedbackService.buttonClick();
    final nameController = TextEditingController(text: user.name);
    String selectedTitle = user.levelTitle;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: const Row(
              children: [
                Icon(Icons.edit_note_rounded, color: AppColors.onMint),
                SizedBox(width: 10),
                Text(
                  'Edit profile',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Display Name',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.primaryLight,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Equipped Explorer Title',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: availablePlayerTitles.contains(selectedTitle)
                            ? selectedTitle
                            : availablePlayerTitles.first,
                        isExpanded: true,
                        dropdownColor: AppColors.surface,
                        items: availablePlayerTitles.map((title) {
                          return DropdownMenuItem<String>(
                            value: title,
                            child: Text(
                              title,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (newTitle) {
                          if (newTitle != null) {
                            setDialogState(() {
                              selectedTitle = newTitle;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final newName = nameController.text.trim();
                  if (newName.isEmpty) return;

                  Navigator.pop(ctx);
                  final auth = this.context.read<AuthProvider>();
                  final success = await auth.updateProfile(
                    name: newName,
                    levelTitle: selectedTitle,
                    avatarId: user.avatarId,
                  );

                  if (!mounted) return;
                  if (success) {
                    FeedbackService.confirmImpact();
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.primary,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        content: const Text(
                          'Profile updated successfully!',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Save Changes'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final content = context.watch<DiscoveryContentService>();
    final locations = content.locations;
    final discovered = locations
        .where((p) => GameService.isDiscovered(p.id))
        .length;
    final badgeCount = lankaQuestBadgeCatalog
        .where((b) => BadgeService.isBadgeUnlocked(b.id))
        .length;

    final currentAvatar = lankaQuestAvatars.firstWhere(
      (a) => a.id == user?.avatarId,
      orElse: () => lankaQuestAvatars.first,
    );

    final nextLevelThreshold = (user?.level ?? 1) * 500;
    final currentLevelBase = ((user?.level ?? 1) - 1) * 500;
    final progressInLevel = ((user?.xp ?? 0) - currentLevelBase).clamp(0, 500);
    final progressFraction = (progressInLevel / 500).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explorer Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit Profile',
            icon: const Icon(Icons.edit_outlined, color: AppColors.onMint),
            onPressed: user == null ? null : () => _showEditProfileDialog(user),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
              children: [
                // 1. Interactive Explorer Hero Dossier Card
                _InteractiveProfileHeader(
                  user: user,
                  avatar: currentAvatar,
                  onAvatarTap: user == null
                      ? null
                      : () => _showAvatarPicker(user),
                  onEditTap: user == null
                      ? null
                      : () => _showEditProfileDialog(user),
                ),
                const SizedBox(height: 22),

                // 2. Level Progress & Career Metrics
                _CareerStatsGrid(
                  user: user,
                  progressFraction: progressFraction,
                  nextLevelThreshold: nextLevelThreshold,
                  discoveredCount: discovered,
                  totalLocations: locations.length,
                  badgeCount: badgeCount,
                  totalBadges: lankaQuestBadgeCatalog.length,
                ),
                const SizedBox(height: 24),

                // 3. Showcase Shortcuts (Museum, Badges, Friends, Conservation)
                const Text(
                  'Your discoveries & friends',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                QuestCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      QuestNavRow(
                        icon: Icons.museum_rounded,
                        title: 'Discovery Museum',
                        subtitle:
                            '$discovered of ${locations.length} ancient sites unlocked',
                        onTap: () {
                          FeedbackService.buttonClick();
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const DiscoveryCollectionScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 74),
                      QuestNavRow(
                        icon: Icons.headphones_rounded,
                        title: 'Heritage Podcasts',
                        subtitle:
                            '${content.podcasts.length} audio chronicles across Sri Lanka',
                        mint: true,
                        onTap: () {
                          FeedbackService.buttonClick();
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const PodcastsScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 74),
                      QuestNavRow(
                        icon: Icons.military_tech_rounded,
                        title: 'Your achievements',
                        subtitle:
                            '$badgeCount of ${lankaQuestBadgeCatalog.length} honors earned',
                        mint: true,
                        onTap: () {
                          FeedbackService.buttonClick();
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const BadgesScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 74),
                      QuestNavRow(
                        icon: Icons.people_alt_rounded,
                        title: 'Adventure Buddies & Chat',
                        subtitle:
                            '${user?.friendIds.length ?? 0} friends · Chat & 1v1 Duels',
                        onTap: () {
                          FeedbackService.buttonClick();
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const FriendsScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 74),
                      QuestNavRow(
                        icon: Icons.notifications_active_rounded,
                        title: 'Activity & Alerts Feed',
                        subtitle:
                            'Duel challenges, friend requests & streak reminders',
                        onTap: () {
                          FeedbackService.buttonClick();
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const NotificationsScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 74),
                      QuestNavRow(
                        icon: Icons.volunteer_activism_rounded,
                        title: 'Heritage Conservation Fund',
                        subtitle:
                            'Adopt ancient monuments & view student patrons wall',
                        mint: true,
                        onTap: () {
                          FeedbackService.buttonClick();
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const ConservationFundScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // 4. Interactive App Preferences & Controls
                const Text(
                  'App Preferences',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                QuestCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      QuestNavRow(
                        icon: Icons.tune_rounded,
                        title: 'Learning & Difficulty Levels',
                        subtitle:
                            'Current level: ${user?.learning.startingLevel.label ?? 'Intermediate'} · Tap to change',
                        onTap: () {
                          FeedbackService.buttonClick();
                          _showLevelSelectorSheet(context);
                        },
                      ),
                      Divider(color: AppColors.surfaceElevated, height: 1, indent: 74),
                      SwitchListTile(
                        value: _soundEnabled,
                        activeThumbColor: AppColors.primary,
                        title: const Text(
                          'Sound Effects',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text(
                          'Device clicks & audio cues on challenges',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        secondary: const Icon(
                          Icons.volume_up_rounded,
                          color: AppColors.primary,
                        ),
                        onChanged: (val) {
                          FeedbackService.buttonClick();
                          setState(() => _soundEnabled = val);
                        },
                      ),
                      Divider(color: AppColors.surfaceElevated, height: 1),
                      SwitchListTile(
                        value: _hapticsEnabled,
                        activeThumbColor: AppColors.primary,
                        title: const Text(
                          'Haptic Feedback',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text(
                          'Tactile vibration on answer and pin drops',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        secondary: const Icon(
                          Icons.vibration_rounded,
                          color: AppColors.primary,
                        ),
                        onChanged: (val) {
                          FeedbackService.confirmImpact();
                          setState(() => _hapticsEnabled = val);
                        },
                      ),
                      Divider(color: AppColors.surfaceElevated, height: 1),
                      SwitchListTile(
                        value: _highContrastPins,
                        activeThumbColor: AppColors.primary,
                        title: const Text(
                          'High-Contrast Map Pins',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text(
                          'Enhanced visibility on OpenStreetMap satellite view',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        secondary: const Icon(
                          Icons.location_on_rounded,
                          color: AppColors.primary,
                        ),
                        onChanged: (val) {
                          FeedbackService.buttonClick();
                          setState(() => _highContrastPins = val);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // 5. Account & Sign Out Actions
                const Text(
                  'Account Security',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.surfaceElevated.withValues(alpha: 0.8),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            user?.email.contains('@') == true
                                ? Icons.verified_user_rounded
                                : Icons.account_circle_rounded,
                            color: AppColors.onMint,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.email.isNotEmpty == true
                                      ? user!.email
                                      : 'Guest Explorer (Tester Account)',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user?.email.isNotEmpty == true
                                      ? 'Authenticated Student Account'
                                      : 'Data saved locally on this device',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.logout_rounded, size: 18),
                        label: const Text('Sign Out of LankaQuest'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: BorderSide(
                            color: AppColors.error.withValues(alpha: 0.5),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: auth.isLoading
                            ? null
                            : () async {
                                FeedbackService.buttonClick();
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    backgroundColor: AppColors.surface,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    title: const Text('Sign out?'),
                                    content: const Text(
                                      'Your exploration progress is saved in the cloud. You can log back in anytime.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Cancel'),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.error,
                                          foregroundColor: AppColors.onPrimary,
                                        ),
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Sign Out'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirmed == true) await auth.logout();
                              },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // 6. Project Version Stamp
                Center(
                  child: Column(
                    children: const [
                      Text(
                        'LankaQuest · v1.0.0 (Production Build)',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Mobile Application Development · Heritage Exploration Game',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLevelSelectorSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _DifficultySettingsSheet(),
    );
  }
}

// ---------------------------------------------------------------------------
// Sub-Widgets: Interactive Dossier Header
// ---------------------------------------------------------------------------
class _InteractiveProfileHeader extends StatelessWidget {
  const _InteractiveProfileHeader({
    required this.user,
    required this.avatar,
    required this.onAvatarTap,
    required this.onEditTap,
  });

  final UserModel? user;
  final AvatarOption avatar;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onEditTap;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Semantics(
        button: true,
        label: 'Choose explorer avatar',
        child: InkWell(
          borderRadius: BorderRadius.circular(44),
          onTap: onAvatarTap,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.lavenderSurface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surfaceElevated, width: 3),
            ),
            child: Center(
              child: Text(avatar.emoji, style: const TextStyle(fontSize: 36)),
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        user?.name ?? 'Explorer',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 8),
      QuestPill(
        '${user?.levelTitle ?? 'Explorer'} · Level ${user?.level ?? 1}',
        mint: true,
      ),
      TextButton.icon(
        onPressed: onEditTap,
        icon: const Icon(Icons.edit_outlined, size: 16),
        label: const Text('Edit profile'),
      ),
    ],
  );
}

class _CareerStatsGrid extends StatelessWidget {
  const _CareerStatsGrid({
    required this.user,
    required this.progressFraction,
    required this.nextLevelThreshold,
    required this.discoveredCount,
    required this.totalLocations,
    required this.badgeCount,
    required this.totalBadges,
  });

  final UserModel? user;
  final double progressFraction;
  final int nextLevelThreshold;
  final int discoveredCount;
  final int totalLocations;
  final int badgeCount;
  final int totalBadges;

  @override
  Widget build(BuildContext context) => QuestCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 6,
          children: [
            Text(
              'Level ${user?.level ?? 1} progress',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            Text(
              '${user?.xp ?? 0} / $nextLevelThreshold XP',
              style: const TextStyle(color: AppColors.primary, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progressFraction,
            minHeight: 6,
            backgroundColor: AppColors.surfaceElevated,
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.spaceAround,
          spacing: 20,
          runSpacing: 14,
          children: [
            _metric('${user?.xp ?? 0}', 'Total XP'),
            _metric('$discoveredCount / $totalLocations', 'Discoveries'),
            _metric('${user?.streak ?? 0}', 'Day streak'),
            _metric('$badgeCount / $totalBadges', 'Badges'),
          ],
        ),
      ],
    ),
  );
  Widget _metric(String value, String label) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        value,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 3),
      Text(
        label,
        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Sub-Widgets: Avatar Picker Modal Bottom Sheet
// ---------------------------------------------------------------------------
class _AvatarPickerSheet extends StatefulWidget {
  const _AvatarPickerSheet({
    required this.currentUser,
    required this.onAvatarSelected,
  });

  final UserModel currentUser;
  final ValueChanged<String> onAvatarSelected;

  @override
  State<_AvatarPickerSheet> createState() => _AvatarPickerSheetState();
}

class _AvatarPickerSheetState extends State<_AvatarPickerSheet> {
  late String _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.currentUser.avatarId;
  }

  @override
  Widget build(BuildContext context) {
    final playerLevel = widget.currentUser.level;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Choose Explorer Avatar',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Unlock legendary historical personas as you level up!',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 20),

          // Avatars Grid
          Flexible(
            child: GridView.builder(
              shrinkWrap: true,
              physics: const ClampingScrollPhysics(),
              itemCount: lankaQuestAvatars.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 14,
                mainAxisExtent: 170,
              ),
              itemBuilder: (context, index) {
                final avatar = lankaQuestAvatars[index];
                final isLocked = playerLevel < avatar.requiredLevel;
                final isSelected = _selectedId == avatar.id;

                return GestureDetector(
                  onTap: () {
                    if (isLocked) {
                      FeedbackService.errorAlert();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.surfaceElevated,
                          content: Text(
                            '🔒 Unlocks at Explorer Level ${avatar.requiredLevel}!',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                      return;
                    }
                    FeedbackService.selectionPulse();
                    setState(() => _selectedId = avatar.id);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? avatar.primaryColor.withValues(alpha: 0.2)
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected
                            ? avatar.primaryColor
                            : isLocked
                            ? AppColors.surfaceElevated.withValues(alpha: 0.3)
                            : AppColors.surfaceElevated,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(
                              avatar.emoji,
                              style: TextStyle(
                                fontSize: 32,
                                color: isLocked ? Colors.grey : null,
                              ),
                            ),
                            if (isLocked)
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.black87,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.lock_rounded,
                                  size: 14,
                                  color: Colors.white70,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          avatar.name,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isLocked
                                ? Colors.grey
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isLocked
                              ? 'LVL ${avatar.requiredLevel}'
                              : avatar.role,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: isLocked
                                ? AppColors.onMint
                                : AppColors.textSecondary,
                            fontWeight: isLocked
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 22),

          ElevatedButton(
            onPressed: () => widget.onAvatarSelected(_selectedId),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Equip This Avatar',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _DifficultySettingsSheet extends StatefulWidget {
  const _DifficultySettingsSheet();

  @override
  State<_DifficultySettingsSheet> createState() =>
      _DifficultySettingsSheetState();
}

class _DifficultySettingsSheetState extends State<_DifficultySettingsSheet> {
  bool _saving = false;
  String? _error;

  Future<void> _setOverallLevel(Difficulty level) async {
    final auth = context.read<AuthProvider?>();
    final learning = auth?.currentUser?.learning;
    if (auth == null || learning == null) return;

    FeedbackService.selectionPulse();
    setState(() {
      _saving = true;
      _error = null;
    });

    final ok = await auth.saveLearning(
      learning.copyWith(
        startingLevel: level,
        choiceMade: true,
        games: const {},
        recentResults: const {},
      ),
    );

    if (!mounted) return;
    setState(() {
      _saving = false;
      if (!ok) {
        _error = 'Could not save level. Check your connection and retry.';
      }
    });
    if (ok) {
      FeedbackService.confirmImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final learning =
        context.watch<AuthProvider?>()?.currentUser?.learning ??
        const LearningProfile();
    final currentOverall = learning.startingLevel;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Learning & Difficulty Levels',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            const Text(
              'Choose your overall challenge level or customize each game mode.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 18),
            const Text(
              'Overall Level',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Row(
              children: Difficulty.values.map((level) {
                final selected = currentOverall == level && learning.games.isEmpty;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: level == Difficulty.advanced ? 0 : 8,
                    ),
                    child: InkWell(
                      onTap: _saving ? null : () => _setOverallLevel(level),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.lavenderSurface
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              selected
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 20,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              level.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (_saving) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ],
            const SizedBox(height: 20),
            const Text(
              'Customize by Game Mode',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            QuestCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final game in const [
                    GameMode.map,
                    GameMode.photo,
                    GameMode.timeline,
                    GameMode.kingdomQuiz,
                  ]) ...[
                    if (game != GameMode.map)
                      Divider(
                        color: AppColors.surfaceElevated,
                        height: 1,
                        indent: 16,
                      ),
                    ListTile(
                      title: Text(
                        game.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        difficultyRules(game, learning.forGame(game)),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      trailing: QuestPill(
                        learning.forGame(game).label,
                        mint: learning.forGame(game) == Difficulty.beginner,
                      ),
                      onTap: _saving
                          ? null
                          : () async {
                              FeedbackService.buttonClick();
                              await chooseDifficulty(context, game);
                            },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
