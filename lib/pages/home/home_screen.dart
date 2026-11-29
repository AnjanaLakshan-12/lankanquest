import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../services/feedback_service.dart';
import '../../components/common/heritage_photo.dart';
import '../../components/common/lankaquest_logo.dart';
import '../../components/common/quest_ui.dart';
import '../../data/heritage_podcasts.dart';
import '../../data/sri_lanka_locations.dart';
import '../../models/badge_model.dart';
import '../../models/location_model.dart';
import '../../services/adaptive_ai_service.dart';
import '../../services/badge_service.dart';
import '../../services/discovery_content_service.dart';
import '../../services/game_service.dart';
import '../../services/notification_service.dart';
import '../../services/quest_service.dart';
import '../ar/ar_discovery_screen.dart';
import '../../state/auth_provider.dart';
import '../discoveries/discovery_collection_screen.dart';
import '../discoveries/podcasts_screen.dart';
import '../game/find_it_game_screen.dart';
import '../game/identify_it_game_screen.dart';
import '../game/timeline_game_screen.dart';
import '../multiplayer/create_match_screen.dart';
import '../multiplayer/join_match_screen.dart';
import '../social/notifications_screen.dart';
import '../profile/badges_screen.dart';
import '../profile/friends_screen.dart';
import '../../components/home/daily_quests_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onNavigateToExplore,
    required this.onNavigateToPlay,
  });
  final VoidCallback onNavigateToExplore;
  final VoidCallback onNavigateToPlay;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AdaptiveAiService _aiService = AdaptiveAiService();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = context.read<AuthProvider>().currentUser;
      if (user != null && Firebase.apps.isNotEmpty) {
        QuestService().checkAndUpdateStreak(user.id, user.streak);
        NotificationService().checkStreakAndQuestAlerts(user);
      }
    });
  }

  Future<void> _open(Widget screen) async {
    FeedbackService.buttonClick();
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    if (mounted) setState(() {});
  }

  void _multiplayer() => showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (ctx) => SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Better with a rival.',
              style: Theme.of(ctx).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text('Create a match or join a friend with their room code.'),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _open(const CreateMatchScreen());
              },
              icon: const Icon(Icons.add),
              label: const Text('Create match'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _open(const JoinMatchScreen());
              },
              icon: const Icon(Icons.login),
              label: const Text('Join match'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _open(const FriendsScreen());
              },
              icon: const Icon(Icons.people_alt_rounded),
              label: const Text('Adventure Buddies (Duel a Friend)'),
            ),
          ],
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    context.watch<DiscoveryContentService>();
    final user = context.watch<AuthProvider>().currentUser;
    final count = sriLankaLocations
        .where((l) => GameService.isDiscovered(l.id))
        .length;
    final next = sriLankaLocations.firstWhere(
      (l) => !GameService.isDiscovered(l.id),
      orElse: () => sriLankaLocations.first,
    );
    final badges = lankaQuestBadgeCatalog
        .where((b) => BadgeService.isBadgeUnlocked(b.id))
        .length;
    final rec = _aiService.generatePersonalizedRecommendation();
    final level = user?.level ?? 1;
    final xp = user?.xp ?? 0;
    final progress = (xp - (level - 1) * 500).clamp(0, 500);
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            LankaQuestLogo(size: 38),
            SizedBox(width: 9),
            Flexible(
              child: Text(
                'LankaQuest',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          if (user != null && Firebase.apps.isNotEmpty)
            StreamBuilder<int>(
              stream: NotificationService().streamUnreadCount(user.id),
              builder: (context, snapshot) => IconButton(
                tooltip: 'Activity & alerts',
                onPressed: () => _open(const NotificationsScreen()),
                icon: Badge(
                  isLabelVisible: (snapshot.data ?? 0) > 0,
                  label: Text('${(snapshot.data ?? 0).clamp(0, 99)}'),
                  child: const Icon(Icons.notifications_outlined),
                ),
              ),
            ),
          if (user == null || Firebase.apps.isEmpty)
            IconButton(
              tooltip: 'Activity & alerts',
              onPressed: () => _open(const NotificationsScreen()),
              icon: const Icon(Icons.notifications_outlined),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                const Text(
                  'Ready for a new discovery?',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Text(
                      'Ayubowan, ${user?.name ?? 'Explorer'}!',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    QuestPill(
                      '${user?.streak ?? 0} day streak',
                      mint: true,
                      icon: Icons.local_fire_department_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: AspectRatio(
                    aspectRatio: 1.85,
                    child: Image.asset(
                      'assets/images/hero_quest_banner.jpg',
                      fit: BoxFit.cover,
                      semanticLabel:
                          'LankaQuest explorer and Sri Lankan landmarks',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                QuestCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 16,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Level $level · ${user?.levelTitle ?? 'Explorer'}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '$progress / 500 XP',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress / 500,
                          minHeight: 6,
                          backgroundColor: AppColors.surfaceElevated,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 18,
                        runSpacing: 6,
                        children: [
                          _stat('$xp', 'total XP'),
                          _stat(
                            '$count / ${sriLankaLocations.length}',
                            'discoveries',
                          ),
                          _stat('$badges', 'badges'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const DailyQuestsCard(),
                QuestSection(
                  'Expedition arena',
                  action: 'View all',
                  onAction: widget.onNavigateToPlay,
                ),
                SizedBox(
                  height: 184,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    clipBehavior: Clip.none,
                    children: [
                      _arenaCarouselCard(
                        tag: 'SOLO QUEST',
                        title: 'Map expedition',
                        subtitle:
                            'Follow clues. Find ancient places on the map.',
                        icon: Icons.explore_rounded,
                        accentColor: AppColors.primary,
                        surfaceColor: AppColors.lavenderSurface,
                        onTap: () =>
                            _open(FindItGameScreen(targetLocation: next)),
                      ),
                      const SizedBox(width: 12),
                      _arenaCarouselCard(
                        tag: 'PHOTO QUIZ',
                        title: 'Photo detective',
                        subtitle:
                            'See Sri Lanka differently through close-ups.',
                        icon: Icons.photo_camera_rounded,
                        accentColor: AppColors.onMint,
                        surfaceColor: AppColors.mintSurface,
                        onTap: () => _open(const IdentifyItGameScreen()),
                      ),
                      const SizedBox(width: 12),
                      _arenaCarouselCard(
                        tag: 'CHRONOLOGY',
                        title: 'Historical timeline',
                        subtitle:
                            'Put royal eras and kingdom events in order.',
                        icon: Icons.history_edu_rounded,
                        accentColor: AppColors.primary,
                        surfaceColor: AppColors.lavenderSurface,
                        onTap: () => _open(const TimelineGameScreen()),
                      ),
                      const SizedBox(width: 12),
                      _arenaCarouselCard(
                        tag: '1v1 BATTLE',
                        title: 'Multiplayer arena',
                        subtitle: 'Challenge an explorer buddy to a duel.',
                        icon: Icons.sports_esports_rounded,
                        accentColor: AppColors.onMint,
                        surfaceColor: AppColors.mintSurface,
                        onTap: _multiplayer,
                      ),
                    ],
                  ),
                ),
                QuestSection(
                  'Featured expedition',
                  action: 'Explore map',
                  onAction: widget.onNavigateToExplore,
                ),
                QuestCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HeritagePhoto(
                        url: next.imageUrl,
                        label: next.name,
                        height: 170,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              next.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${next.district} · ${next.difficulty}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              next.description,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, height: 1.5),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  _open(FindItGameScreen(targetLocation: next)),
                              icon: const Icon(Icons.explore_outlined),
                              label: Text(
                                count == sriLankaLocations.length
                                    ? 'Practise this expedition'
                                    : 'Launch expedition',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const QuestSection('Your learning mentor'),
                QuestCard(
                  color: AppColors.lavenderSurface,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      QuestPill(
                        rec.suggestedDifficulty,
                        icon: Icons.auto_awesome_outlined,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        rec.coachingAdvice,
                        style: const TextStyle(fontSize: 13, height: 1.5),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () => _open(
                          FindItGameScreen(targetLocation: rec.targetLocation),
                        ),
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: Text('Practise ${rec.targetLocation.name}'),
                      ),
                    ],
                  ),
                ),
                const QuestSection('Your discoveries'),
                QuestCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      QuestNavRow(
                        icon: Icons.museum_rounded,
                        title: 'Discovery Museum',
                        subtitle:
                            '$count of ${sriLankaLocations.length} sites discovered',
                        onTap: () => _open(const DiscoveryCollectionScreen()),
                      ),
                      const Divider(height: 1, indent: 74),
                      QuestNavRow(
                        icon: Icons.military_tech_rounded,
                        title: 'Your badges',
                        subtitle:
                            '$badges of ${lankaQuestBadgeCatalog.length} earned',
                        mint: true,
                        onTap: () => _open(const BadgesScreen()),
                      ),
                      const Divider(height: 1, indent: 74),
                      QuestNavRow(
                        icon: Icons.view_in_ar_rounded,
                        title: 'AR discovery',
                        subtitle: 'Inspect a landmark up close',
                        onTap: () {
                          bool isTemple(LocationModel location) =>
                              location.arModel ==
                              LocationModel.daladaMaligawaArModel;
                          final location = sriLankaLocations.firstWhere(
                            isTemple,
                            orElse: () =>
                                defaultStarterLocations.firstWhere(isTemple),
                          );
                          _open(ArDiscoveryScreen(location: location));
                        },
                      ),
                      const Divider(height: 1, indent: 74),
                      QuestNavRow(
                        icon: Icons.headphones_rounded,
                        title: 'Heritage Podcasts',
                        subtitle:
                            '${heritagePodcastCatalog.length} audio chronicles · Listen & learn',
                        mint: true,
                        onTap: () => _open(const PodcastsScreen()),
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

  Widget _stat(String value, String label) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$value ',
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        TextSpan(text: label),
      ],
    ),
    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
  );
  Widget _arenaCarouselCard({
    required String tag,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required Color surfaceColor,
    required VoidCallback onTap,
  }) => SizedBox(
    width: 216,
    child: Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A303653),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: accentColor,
                        ),
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withValues(alpha: 0.18),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(icon, size: 20, color: accentColor),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Play mode',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: accentColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
