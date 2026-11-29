import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../models/match_model.dart';

import '../../services/multiplayer_service.dart';
import '../../state/auth_provider.dart';

class MultiplayerResultsScreen extends StatelessWidget {
  final String matchId;

  const MultiplayerResultsScreen({super.key, required this.matchId});

  @override
  Widget build(BuildContext context) {
    final multiplayerService = MultiplayerService();

    final authProvider = context.read<AuthProvider>();
    final currentUserId = authProvider.currentUser?.id ?? '';

    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<MatchPlayerModel>>(
          stream: multiplayerService.streamMatchPlayers(matchId),
          builder: (context, snapshot) {
            final players = snapshot.data ?? [];

            if (players.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.onMint),
              );
            }

            final winner = players.first;
            final isWinner = winner.id == currentUserId;

            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    isWinner ? 'You won' : 'Match results',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.goldInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Champion: ${winner.name} (${winner.score} pts)',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Rankings Leaderboard Header
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Final Standings',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Players Standing List
                  Expanded(
                    child: ListView.builder(
                      itemCount: players.length,
                      itemBuilder: (context, index) {
                        final player = players[index];
                        final isMe = player.id == currentUserId;
                        final rank = index + 1;

                        Color rankColor;
                        if (rank == 1) {
                          rankColor = AppColors.onMint;
                        } else if (rank == 2) {
                          rankColor = AppColors.textSecondary; // Silver
                        } else if (rank == 3) {
                          rankColor = const Color(0xFF88501F); // Bronze
                        } else {
                          rankColor = AppColors.textMuted;
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: isMe
                                ? AppColors.primaryLight.withValues(alpha: 0.15)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isMe
                                  ? AppColors.primaryLight
                                  : AppColors.surfaceElevated,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                '#$rank',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: rankColor,
                                ),
                              ),
                              const SizedBox(width: 14),
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: rankColor.withValues(
                                  alpha: 0.2,
                                ),
                                child: Text(
                                  player.name.isNotEmpty ? player.name[0] : '?',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: rankColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  '${player.name} ${isMe ? "(You)" : ""}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: isMe
                                        ? AppColors.primaryLight
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                '${player.score} pts',
                                style: TextStyle(
                                  color: rankColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // Return Home Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Return to Home',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
