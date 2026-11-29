import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/difficulty_model.dart';
import '../../components/common/difficulty_picker.dart';
import '../../state/auth_provider.dart';
import '../auth/starter_challenge_screen.dart';

import '../../config/app_colors.dart';
import '../../components/common/quest_ui.dart';
import '../../data/sri_lanka_locations.dart';
import '../../data/difficulty_locations.dart';
import '../../models/location_model.dart';
import '../../services/game_service.dart';
import '../multiplayer/create_match_screen.dart';
import '../multiplayer/join_match_screen.dart';
import '../profile/friends_screen.dart';
import 'find_it_game_screen.dart';
import 'identify_it_game_screen.dart';
import 'timeline_game_screen.dart';
import 'kingdom_selection_screen.dart';
import 'grade11_history_quiz_screen.dart';

class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key});
  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  Future<void> _open(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openGame(
    GameMode game,
    Widget Function(Difficulty) screen,
  ) async {
    final difficulty = gameDifficulty(context, game);
    if (mounted) await _open(screen(difficulty));
  }

  Future<void> _openMissionSelector() async {
    final difficulty = gameDifficulty(context, GameMode.map);
    if (!mounted) return;
    final location = await showModalBottomSheet<LocationModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .65,
        minChildSize: .35,
        maxChildSize: .95,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: [
            Text(
              'Choose a place',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Read the clue, then place your pin on the map. ${difficultyRules(GameMode.map, difficulty)}',
            ),
            const SizedBox(height: 20),
            ...locationsForDifficulty(sriLankaLocations, difficulty).map(
              (location) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Icon(
                      location.categoryIcon,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      location.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${location.district}\n${GameService.isDiscovered(location.id) ? 'Discovered • Practice again' : 'Ready to discover'}',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(
                      Icons.play_circle_outline,
                      color: AppColors.primary,
                    ),
                    onTap: () => Navigator.pop(context, location),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (location != null && mounted) {
      await _open(
        FindItGameScreen(targetLocation: location, difficulty: difficulty),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Play')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Choose your adventure.',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Select a mode to practise your knowledge of Sri Lanka.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.6),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () =>
                  _open(const StarterChallengeScreen(optional: true)),
              icon: const Icon(Icons.tune),
              label: const Text('Find my level · starter challenge'),
            ),
            for (final game in GameMode.values)
              if (context
                      .watch<AuthProvider?>()
                      ?.currentUser
                      ?.learning
                      .suggestion(game)
                  case final Difficulty next)
                Card(
                  child: ListTile(
                    title: Text('Ready for ${next.label} in ${game.label}?'),
                    subtitle: const Text(
                      'You succeeded in at least 4 of your last 5 attempts. Tap to choose your level.',
                    ),
                    onTap: () async {
                      await chooseDifficulty(context, game);
                      if (mounted) setState(() {});
                    },
                  ),
                ),
            const SizedBox(height: 24),
            _mode(
              Icons.explore_outlined,
              'Map expedition',
              'Follow a clue. Drop your pin.',
              'Choose difficulty • Map challenge',
              _openMissionSelector,
            ),
            _mode(
              Icons.photo_camera_outlined,
              'Photo detective',
              'Recognise a place from its photograph.',
              'Choose difficulty • Four choices',
              () => _openGame(
                GameMode.photo,
                (level) => IdentifyItGameScreen(difficulty: level),
              ),
            ),
            _mode(
              Icons.timeline_rounded,
              'Historical timeline',
              'Put the stories of the island in order.',
              '3–6 events • No timer',
              () => _openGame(
                GameMode.timeline,
                (level) => TimelineGameScreen(difficulty: level),
              ),
            ),
            _mode(
              Icons.castle_outlined,
              'Kingdom Quiz',
              'Explore the rulers, places and stories of a kingdom.',
              '5 questions • No timer',
              () => _open(const KingdomSelectionScreen()),
            ),
            _mode(
              Icons.menu_book_rounded,
              'Quizzes',
              'Practise 60 Sri Lankan & world history MCQs across 3 levels.',
              'Choose difficulty • 20 questions • Saved progress',
              () => _openGame(
                GameMode.quizzes,
                (level) => Grade11HistoryQuizScreen(difficulty: level),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Multiplayer',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create a room and share the code, or join a friend’s match.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _open(const CreateMatchScreen()),
              icon: const Icon(Icons.group_add_outlined),
              label: const Text('Host a match'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _open(const JoinMatchScreen()),
              icon: const Icon(Icons.login_rounded),
              label: const Text('Join with a code'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _open(const FriendsScreen()),
              icon: const Icon(Icons.people_alt_rounded),
              label: const Text('Adventure Buddies (Duel a Friend)'),
            ),
          ],
        ),
      ),
    ),
  );
  Widget _mode(
    IconData icon,
    String title,
    String description,
    String detail,
    VoidCallback onTap,
  ) {
    final featured = title == 'Map expedition';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: QuestCard(
        color: featured ? AppColors.lavenderSurface : AppColors.surface,
        onTap: featured ? null : onTap,
        child: featured
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Icon(
                      Icons.map_outlined,
                      color: AppColors.primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      QuestPill(detail),
                      const QuestPill('100 XP + speed bonus', mint: true),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Start exploring'),
                  ),
                ],
              )
            : Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.mintSurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: AppColors.onMint),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          detail,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.primary),
                ],
              ),
      ),
    );
  }
}
