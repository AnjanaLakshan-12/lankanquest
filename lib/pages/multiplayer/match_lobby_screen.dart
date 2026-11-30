import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../models/match_model.dart';
import '../../services/multiplayer_service.dart';
import '../../state/auth_provider.dart';
import 'multiplayer_battle_screen.dart';
import 'multiplayer_results_screen.dart';

class MatchLobbyScreen extends StatefulWidget {
  final String matchId;
  final MultiplayerService? service;

  const MatchLobbyScreen({super.key, required this.matchId, this.service});

  @override
  State<MatchLobbyScreen> createState() => _MatchLobbyScreenState();
}

class _MatchLobbyScreenState extends State<MatchLobbyScreen> {
  late final _multiplayerService = widget.service ?? MultiplayerService();
  late final _matchStream = _multiplayerService.streamMatch(widget.matchId);
  late final _playersStream = _multiplayerService.streamMatchPlayers(
    widget.matchId,
  );
  bool _isStarting = false;
  bool _isLeaving = false;
  bool _isNavigating = false;

  void _startMatch() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null || _isStarting || _isLeaving) return;
    setState(() => _isStarting = true);
    try {
      await _multiplayerService.startMatch(widget.matchId, user.id);
    } catch (_) {
      if (mounted) _showMessage('Could not start the match. Try again.');
    } finally {
      if (mounted) setState(() => _isStarting = false);
    }
  }

  void _leaveLobby() async {
    if (_isLeaving || _isNavigating) return;
    final user = context.read<AuthProvider>().currentUser;
    setState(() => _isLeaving = true);
    try {
      if (user != null) {
        await _multiplayerService.leaveMatch(
          matchId: widget.matchId,
          userId: user.id,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLeaving = false);
      _showMessage('Could not leave the lobby. Try again.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().currentUser?.id;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leaveLobby();
      },
      child: _buildLobby(userId),
    );
  }

  AppBar _buildAppBar() => AppBar(
    title: const Text('Match Lobby'),
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_rounded),
      tooltip: 'Leave lobby',
      onPressed: _isLeaving ? null : _leaveLobby,
    ),
  );

  Widget _buildLobby(String? userId) {
    return StreamBuilder<MatchModel?>(
      stream: _matchStream,
      builder: (context, matchSnapshot) {
        final match = matchSnapshot.data;
        final isHost = userId != null && match?.hostId == userId;

        if (!_isLeaving &&
            !_isNavigating &&
            match != null &&
            match.status != MatchStatus.waiting) {
          _isNavigating = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (match.status == MatchStatus.cancelled) {
              _showMessage('The lobby was closed.');
              Navigator.pop(context);
              return;
            }
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => match.status == MatchStatus.completed
                    ? MultiplayerResultsScreen(
                        matchId: widget.matchId,
                        service: _multiplayerService,
                      )
                    : MultiplayerBattleScreen(
                        matchId: widget.matchId,
                        service: _multiplayerService,
                      ),
              ),
            );
          });
        }

        if (matchSnapshot.hasError ||
            (match == null &&
                matchSnapshot.connectionState == ConnectionState.active)) {
          return Scaffold(
            appBar: _buildAppBar(),
            body: Center(
              child: Text(
                matchSnapshot.hasError
                    ? 'Could not connect to the match lobby.'
                    : 'This lobby is no longer available.',
              ),
            ),
          );
        }
        return Scaffold(
          appBar: _buildAppBar(),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Room Code Card
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.onMint.withValues(alpha: 0.4),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textPrimary.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'ROOM CODE',
                        style: TextStyle(
                          fontSize: 14,
                          letterSpacing: 2,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        match?.roomCode ?? '------',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 6,
                          color: AppColors.goldInk,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Share this code with your friends to join!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Match Settings summary
                Wrap(
                  alignment: WrapAlignment.spaceAround,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildMetaChip(
                      icon: Icons.sports_esports_rounded,
                      label: match?.gameModeLabel ?? 'Map Expedition',
                    ),
                    _buildMetaChip(
                      icon: Icons.repeat_rounded,
                      label:
                          '${match?.totalRounds ?? 3} Rounds · ${match?.difficulty.label ?? 'Intermediate'}',
                    ),
                    _buildMetaChip(
                      icon: Icons.category_rounded,
                      label: match?.category ?? 'All Categories',
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Players List Header
                const Text(
                  'Players in Lobby',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                // Real-time Players List
                Expanded(
                  child: StreamBuilder<List<MatchPlayerModel>>(
                    stream: _playersStream,
                    builder: (context, playersSnapshot) {
                      if (playersSnapshot.hasError) {
                        return const Center(
                          child: Text('Could not load the player list.'),
                        );
                      }
                      final players = playersSnapshot.data;

                      if (players == null) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.goldInk,
                          ),
                        );
                      }

                      if (players.isEmpty) {
                        return const Center(
                          child: Text('No players in this lobby.'),
                        );
                      }

                      return ListView.builder(
                        itemCount: players.length,
                        itemBuilder: (context, index) {
                          final player = players[index];
                          final isPlayerHost = player.id == match?.hostId;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isPlayerHost
                                    ? AppColors.accentGold.withValues(
                                        alpha: 0.4,
                                      )
                                    : AppColors.surfaceElevated,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: isPlayerHost
                                      ? AppColors.accentGold.withValues(
                                          alpha: 0.2,
                                        )
                                      : AppColors.primaryLight.withValues(
                                          alpha: 0.2,
                                        ),
                                  child: Text(
                                    player.name.isNotEmpty
                                        ? player.name[0]
                                        : '?',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isPlayerHost
                                          ? AppColors.primary
                                          : AppColors.primaryLight,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        player.id == userId
                                            ? '${player.name} (You)'
                                            : player.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        isPlayerHost
                                            ? '👑 Room Host'
                                            : 'Challenger',
                                        style: TextStyle(
                                          color: isPlayerHost
                                              ? AppColors.primary
                                              : AppColors.textSecondary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withValues(
                                      alpha: 0.15,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'Ready',
                                    style: TextStyle(
                                      color: AppColors.success,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                // Host Start Button / Guest Waiting Indicator
                if (isHost) ...[
                  ElevatedButton(
                    onPressed: _isStarting || _isLeaving ? null : _startMatch,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isStarting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.onPrimary,
                            ),
                          )
                        : const Text(
                            'Start Multiplayer Match',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.surfaceElevated),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.goldInk,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Waiting for host to start...',
                          style: TextStyle(
                            color: AppColors.goldInk,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetaChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.surfaceElevated),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.onMint),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
