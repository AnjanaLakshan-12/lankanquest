import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../services/multiplayer_service.dart';
import '../../state/auth_provider.dart';
import 'match_lobby_screen.dart';
import '../../models/difficulty_model.dart';
import '../../components/common/difficulty_picker.dart';

class CreateMatchScreen extends StatefulWidget {
  const CreateMatchScreen({super.key});

  @override
  State<CreateMatchScreen> createState() => _CreateMatchScreenState();
}

class _CreateMatchScreenState extends State<CreateMatchScreen> {
  final MultiplayerService _multiplayerService = MultiplayerService();
  int _selectedRounds = 3;
  String _selectedCategory = 'All Categories';
  String _selectedGameMode = 'map';
  Difficulty _difficulty = Difficulty.intermediate;
  bool _isCreating = false;

  final List<String> _categories = [
    'All Categories',
    'History & Ancient Kingdoms',
    'Archaeological Marvels',
    'Rivers & Lakes',
    'Landmarks & Nature',
  ];

  void _createRoom() async {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;
    final userId = user?.id ?? 'guest_${DateTime.now().millisecondsSinceEpoch}';
    final userName = user?.name ?? 'Host Explorer';

    setState(() => _isCreating = true);

    try {
      final match = await _multiplayerService.createMatch(
        hostId: userId,
        hostName: userName,
        totalRounds: _selectedRounds,
        category: _selectedCategory,
        gameMode: _selectedGameMode,
        difficulty: _difficulty,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MatchLobbyScreen(matchId: match.id, isHost: true),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isCreating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create match: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Host a match')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose the game mode, rounds, and difficulty. Share the room code after creating the match.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),

            // Game Mode Selector
            const Text(
              'Battle Game Mode',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _modeChip(
                  id: 'map',
                  label: 'Map Pin',
                  icon: Icons.explore_rounded,
                ),
                const SizedBox(width: 8),
                _modeChip(
                  id: 'photo',
                  label: 'Photo Quiz',
                  icon: Icons.photo_camera_rounded,
                ),
                const SizedBox(width: 8),
                _modeChip(
                  id: 'kingdomQuiz',
                  label: 'Kingdom Quiz',
                  icon: Icons.castle_rounded,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Number of Rounds Selector
            const Text(
              'Number of Rounds',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              children: [3, 4, 5].map((rounds) {
                final isSelected = _selectedRounds == rounds;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 10.0),
                    child: ChoiceChip(
                      label: Center(
                        child: Text(
                          '$rounds Rounds',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.onMint,
                      backgroundColor: AppColors.surface,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.surfaceElevated,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedRounds = rounds);
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Category Selector
            const Text(
              'Challenge Category',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.surfaceElevated),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  dropdownColor: AppColors.surface,
                  items: _categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat,
                      child: Text(cat, style: const TextStyle(fontSize: 14)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedCategory = val);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),

            DropdownButtonFormField<Difficulty>(
              initialValue: _difficulty,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Room difficulty · same for everyone',
              ),
              items: [
                for (final d in Difficulty.values)
                  DropdownMenuItem(value: d, child: Text(d.label)),
              ],
              onChanged: _isCreating
                  ? null
                  : (d) => setState(() => _difficulty = d!),
            ),
            const SizedBox(height: 8),
            Text(
              difficultyRules(
                switch (_selectedGameMode) {
                  'photo' => GameMode.photo,
                  'kingdomQuiz' => GameMode.kingdomQuiz,
                  _ => GameMode.map,
                },
                _difficulty,
              ),
            ),
            const SizedBox(height: 20),
            // Create Room Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isCreating ? null : _createRoom,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isCreating
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onPrimary,
                        ),
                      )
                    : const Text(
                        'Generate Room Code & Open Lobby',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeChip({
    required String id,
    required String label,
    required IconData icon,
  }) {
    final selected = _selectedGameMode == id;
    return Expanded(
      child: InkWell(
        onTap: _isCreating ? null : () => setState(() => _selectedGameMode = id),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.lavenderSurface : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? AppColors.primary : AppColors.textSecondary,
                size: 22,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
