import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../services/feedback_service.dart';
import '../../utils/geo_distance.dart';
import '../../components/common/heritage_photo.dart';
import '../../components/common/sri_lanka_map.dart';
import '../../data/kingdom_difficulty_questions.dart';
import '../../data/kingdom_questions.dart';
import '../../data/sri_lanka_locations.dart';
import '../../models/difficulty_model.dart';
import '../../models/kingdom_quiz_model.dart';
import '../../models/location_model.dart';
import '../../models/match_model.dart';
import '../../services/multiplayer_service.dart';
import '../../state/auth_provider.dart';
import 'multiplayer_results_screen.dart';

class MultiplayerBattleScreen extends StatefulWidget {
  final String matchId;
  final MultiplayerService service;

  const MultiplayerBattleScreen({
    super.key,
    required this.matchId,
    required this.service,
  });

  @override
  State<MultiplayerBattleScreen> createState() =>
      _MultiplayerBattleScreenState();
}

class _MultiplayerBattleScreenState extends State<MultiplayerBattleScreen> {
  static const _scoreSyncGraceSeconds = 5;
  final MapController _mapController = MapController();
  MultiplayerService get _multiplayerService => widget.service;
  late final _matchStream = _multiplayerService.streamMatch(widget.matchId);
  late final _playersStream = _multiplayerService.streamMatchPlayers(
    widget.matchId,
  );

  LatLng? _guessedPoint;
  bool _hasSubmitted = false;
  bool _isSavingScore = false;
  bool _scoreSaveFailed = false;
  bool _isAdvancing = false;
  bool _isLeaving = false;
  bool _isConfirmingLeave = false;
  bool _isNavigating = false;
  int _earnedRoundScore = 0;
  double _distanceKm = 0.0;
  int _remainingSeconds = 30;
  Timer? _timer;
  int _lastSyncedRound = 0;
  int _lastMapRound = 0;
  Difficulty _difficulty = Difficulty.intermediate;
  bool get _canCloseUnanswered => _remainingSeconds <= -_scoreSyncGraceSeconds;

  String? _selectedAnswer;
  String? _feedbackSubtitle;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startRoundTimer(MatchModel match) {
    _timer?.cancel();
    _remainingSeconds = match.gameMode == 'map'
        ? _difficulty.mapSeconds
        : _difficulty.photoSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _remainingSeconds--);
      if (_remainingSeconds == 0 && !_hasSubmitted) {
        _submitTimeout(match);
      }
      if (_canCloseUnanswered) timer.cancel();
    });
  }

  Future<void> _submitTimeout(MatchModel match) async {
    if (_hasSubmitted) return;
    _earnedRoundScore = 0;
    _feedbackSubtitle = 'Time ran out!';
    setState(() => _hasSubmitted = true);
    await _saveRoundScore(match.currentRound);
  }

  void _onMapTapped(TapPosition tapPosition, LatLng point) {
    if (_hasSubmitted) return;
    setState(() => _guessedPoint = point);
  }

  void _submitGuess() async {
    if (_hasSubmitted) return;

    setState(() {
      _hasSubmitted = true;
    });

    await _saveRoundScore(_lastSyncedRound);
  }

  Future<void> _submitChoice({
    required bool isCorrect,
    required String selectedValue,
    required String feedbackSubtitle,
  }) async {
    if (_hasSubmitted) return;
    if (isCorrect) {
      FeedbackService.victoryPulse();
    } else {
      FeedbackService.errorAlert();
    }

    final speedBonus = _remainingSeconds >= _difficulty.photoSeconds / 2
        ? 20
        : 0;
    final roundScore = isCorrect ? (100 + speedBonus) : 0;

    setState(() {
      _hasSubmitted = true;
      _selectedAnswer = selectedValue;
      _earnedRoundScore = roundScore;
      _feedbackSubtitle = feedbackSubtitle;
    });

    await _saveRoundScore(_lastSyncedRound);
  }

  Future<void> _saveRoundScore(int round) async {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId == null || _isSavingScore || _isLeaving) return;
    setState(() {
      _isSavingScore = true;
      _scoreSaveFailed = false;
    });
    try {
      await _multiplayerService.submitRoundScore(
        matchId: widget.matchId,
        userId: userId,
        round: round,
        roundScore: _earnedRoundScore,
      );
    } catch (_) {
      if (mounted && _lastSyncedRound == round) {
        setState(() => _scoreSaveFailed = true);
      }
    } finally {
      if (mounted && _lastSyncedRound == round) {
        setState(() => _isSavingScore = false);
      }
    }
  }

  Future<void> _onNextRound(MatchModel match) async {
    if (_isAdvancing || _isLeaving) return;
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId == null) return;
    setState(() => _isAdvancing = true);
    try {
      final advanced = await _multiplayerService.advanceToNextRound(
        matchId: widget.matchId,
        userId: userId,
        currentRound: match.currentRound,
        allowUnanswered: _canCloseUnanswered,
      );
      if (mounted && !advanced) _showMessage('Waiting for the round to sync.');
    } catch (_) {
      if (mounted) _showMessage('Could not advance the match. Try again.');
    } finally {
      if (mounted) setState(() => _isAdvancing = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmLeave() async {
    if (_isLeaving || _isConfirmingLeave || _isNavigating) return;
    _isConfirmingLeave = true;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave match?'),
        content: const Text('You’ll forfeit your place in this match.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep playing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave match'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    _isConfirmingLeave = false;
    if (leave != true) {
      setState(() {});
      return;
    }

    final userId = context.read<AuthProvider>().currentUser?.id;
    setState(() => _isLeaving = true);
    try {
      if (userId != null) {
        await _multiplayerService.leaveMatch(
          matchId: widget.matchId,
          userId: userId,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLeaving = false);
      if (_hasSubmitted && !_isSavingScore) _saveRoundScore(_lastSyncedRound);
      _showMessage('Could not leave the match. Try again.');
    }
  }

  LocationModel _getLocationForRound(MatchModel match) {
    if (match.locationIds.isEmpty) return sriLankaLocations.first;
    final roundIdx = (match.currentRound - 1).clamp(
      0,
      match.locationIds.length - 1,
    );
    final targetId = match.locationIds[roundIdx];
    return sriLankaLocations.firstWhere(
      (loc) => loc.id == targetId,
      orElse: () => sriLankaLocations.first,
    );
  }

  KingdomQuestion _getQuestionForRound(MatchModel match) {
    final all = [...kingdomQuestions, ...kingdomDifficultyQuestions];
    if (match.locationIds.isEmpty) return all.first;
    final roundIdx = (match.currentRound - 1).clamp(
      0,
      match.locationIds.length - 1,
    );
    final qId = match.locationIds[roundIdx];
    return all.firstWhere((q) => q.id == qId, orElse: () => all.first);
  }

  List<LocationModel> _photoOptionsForRound(
    MatchModel match,
    LocationModel target,
  ) {
    final rng = Random(
      target.id.hashCode ^ match.id.hashCode ^ match.currentRound,
    );
    final distractors =
        sriLankaLocations.where((l) => l.id != target.id).toList()
          ..shuffle(rng);
    return [target, ...distractors.take(3)]..shuffle(rng);
  }

  List<String> _quizAnswersForRound(MatchModel match, KingdomQuestion q) {
    final rng = Random(q.id.hashCode ^ match.id.hashCode ^ match.currentRound);
    return List.of(q.answers)..shuffle(rng);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final currentUserId = authProvider.currentUser?.id ?? '';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: _buildBattle(currentUserId),
    );
  }

  Widget _buildBattle(String currentUserId) {
    return StreamBuilder<MatchModel?>(
      stream: _matchStream,
      builder: (context, matchSnapshot) {
        final match = matchSnapshot.data;

        if (match == null || match.status != MatchStatus.playing) {
          if (match != null &&
              !_isNavigating &&
              !_isLeaving &&
              !_isConfirmingLeave &&
              match.status != MatchStatus.waiting) {
            _isNavigating = true;
            _timer?.cancel();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              if (match.status == MatchStatus.cancelled) {
                Navigator.pop(context);
                return;
              }
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => MultiplayerResultsScreen(
                    matchId: widget.matchId,
                    service: _multiplayerService,
                  ),
                ),
              );
            });
          }
          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              title: const Text('Multiplayer match'),
              actions: [_buildLeaveButton()],
            ),
            body: Center(
              child: matchSnapshot.hasError
                  ? const Text('Could not connect to the match.')
                  : match == null &&
                        matchSnapshot.connectionState == ConnectionState.active
                  ? const Text('This match is no longer available.')
                  : const CircularProgressIndicator(color: AppColors.onMint),
            ),
          );
        }

        _difficulty = match.difficulty;
        if (match.currentRound != _lastSyncedRound) {
          _lastSyncedRound = match.currentRound;
          _hasSubmitted = false;
          _isSavingScore = false;
          _scoreSaveFailed = false;
          _guessedPoint = null;
          _selectedAnswer = null;
          _feedbackSubtitle = null;
          _earnedRoundScore = 0;
          _distanceKm = 0.0;
          _startRoundTimer(match);
        }

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text(
              '${match.gameModeLabel} · Round ${match.currentRound}/${match.totalRounds}',
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _remainingSeconds <= 10
                      ? AppColors.error.withValues(alpha: 0.2)
                      : AppColors.accentGold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _remainingSeconds <= 10
                        ? AppColors.error
                        : AppColors.onMint,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.timer_rounded,
                      size: 16,
                      color: _remainingSeconds <= 10
                          ? AppColors.error
                          : AppColors.onMint,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${max(0, _remainingSeconds)}s',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _remainingSeconds <= 10
                            ? AppColors.error
                            : AppColors.onMint,
                      ),
                    ),
                  ],
                ),
              ),
              _buildLeaveButton(),
            ],
          ),
          body: StreamBuilder<List<MatchPlayerModel>>(
            stream: _playersStream,
            builder: (context, snapshot) {
              final players = snapshot.data
                  ?.where((player) => !player.hasLeft)
                  .toList();
              if (players == null) {
                return Center(
                  child: snapshot.hasError
                      ? const Text('Could not load the player list.')
                      : const CircularProgressIndicator(),
                );
              }
              final scoreboard = _buildLiveScoreboard(players, currentUserId);
              final canAdvance =
                  players.isNotEmpty &&
                  players.every((player) => player.hasAnswered);
              return switch (match.gameMode) {
                'photo' => _buildPhotoBattle(match, scoreboard, canAdvance),
                'kingdomQuiz' => _buildKingdomQuizBattle(
                  match,
                  scoreboard,
                  canAdvance,
                ),
                _ => _buildMapBattle(match, scoreboard, canAdvance),
              };
            },
          ),
        );
      },
    );
  }

  Widget _buildLeaveButton() => IconButton(
    tooltip: 'Leave match',
    icon: const Icon(Icons.logout_rounded),
    onPressed: _isLeaving || _isNavigating ? null : _confirmLeave,
  );

  Widget _buildLiveScoreboard(
    List<MatchPlayerModel> players,
    String currentUserId,
  ) {
    if (players.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 38,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: players.length,
        itemBuilder: (context, idx) {
          final p = players[idx];
          final isMe = p.id == currentUserId;

          return Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isMe
                  ? AppColors.primaryLight.withValues(alpha: 0.25)
                  : AppColors.surface.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isMe
                    ? AppColors.primaryLight
                    : AppColors.surfaceElevated,
              ),
            ),
            child: Row(
              children: [
                Text(
                  p.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isMe ? FontWeight.bold : FontWeight.w500,
                    color: isMe
                        ? AppColors.primaryLight
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.onMint.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${p.score} pts',
                    style: const TextStyle(
                      color: AppColors.goldInk,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (p.hasAnswered) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.check_circle,
                    size: 14,
                    color: AppColors.success,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPhotoBattle(
    MatchModel match,
    Widget scoreboard,
    bool canAdvance,
  ) {
    final target = _getLocationForRound(match);
    final options = _photoOptionsForRound(match, target);

    return Column(
      children: [
        const SizedBox(height: 8),
        scoreboard,
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Which heritage landmark is shown?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: HeritagePhoto(
                    url: target.imageUrl,
                    label: target.name,
                    height: 210,
                  ),
                ),
                const SizedBox(height: 16),
                ...options.map((opt) {
                  final isCorrectOption = opt.id == target.id;
                  final isSelected = _selectedAnswer == opt.id;
                  Color border = AppColors.border;
                  Color bg = AppColors.surface;
                  if (_hasSubmitted) {
                    if (isCorrectOption) {
                      border = AppColors.success;
                      bg = AppColors.mintSurface;
                    } else if (isSelected) {
                      border = AppColors.error;
                      bg = AppColors.error.withValues(alpha: 0.12);
                    }
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: _hasSubmitted
                          ? null
                          : () => _submitChoice(
                              isCorrect: isCorrectOption,
                              selectedValue: opt.id,
                              feedbackSubtitle:
                                  'Answer: ${target.name} (${target.district})',
                            ),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: border,
                            width:
                                _hasSubmitted && (isCorrectOption || isSelected)
                                ? 2
                                : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                opt.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            if (_hasSubmitted && isCorrectOption)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.success,
                              )
                            else if (_hasSubmitted && isSelected)
                              const Icon(
                                Icons.cancel_rounded,
                                color: AppColors.error,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        if (_hasSubmitted)
          SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: _buildRoundSubmittedView(
                match,
                _feedbackSubtitle ?? target.name,
                canAdvance,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildKingdomQuizBattle(
    MatchModel match,
    Widget scoreboard,
    bool canAdvance,
  ) {
    final question = _getQuestionForRound(match);
    final answers = _quizAnswersForRound(match, question);
    final correctAnswer = question.answers[question.correctIndex];

    return Column(
      children: [
        const SizedBox(height: 8),
        scoreboard,
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.lavenderSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question.kingdom.label.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        question.prompt,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ...answers.map((ans) {
                  final isCorrectOption = ans == correctAnswer;
                  final isSelected = _selectedAnswer == ans;
                  Color border = AppColors.border;
                  Color bg = AppColors.surface;
                  if (_hasSubmitted) {
                    if (isCorrectOption) {
                      border = AppColors.success;
                      bg = AppColors.mintSurface;
                    } else if (isSelected) {
                      border = AppColors.error;
                      bg = AppColors.error.withValues(alpha: 0.12);
                    }
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: _hasSubmitted
                          ? null
                          : () => _submitChoice(
                              isCorrect: isCorrectOption,
                              selectedValue: ans,
                              feedbackSubtitle: question.explanation,
                            ),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: border,
                            width:
                                _hasSubmitted && (isCorrectOption || isSelected)
                                ? 2
                                : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                ans,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            if (_hasSubmitted && isCorrectOption)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.success,
                              )
                            else if (_hasSubmitted && isSelected)
                              const Icon(
                                Icons.cancel_rounded,
                                color: AppColors.error,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        if (_hasSubmitted)
          SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: _buildRoundSubmittedView(
                match,
                _feedbackSubtitle ?? question.explanation,
                canAdvance,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMapBattle(MatchModel match, Widget scoreboard, bool canAdvance) {
    if (_lastMapRound != match.currentRound) {
      if (_lastMapRound != 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted &&
              !_isNavigating &&
              _lastSyncedRound == match.currentRound) {
            _mapController.move(const LatLng(7.8731, 80.7718), 7.6);
          }
        });
      }
      _lastMapRound = match.currentRound;
    }
    final targetLocation = _getLocationForRound(match);
    final targetPoint = LatLng(
      targetLocation.latitude,
      targetLocation.longitude,
    );

    if (_guessedPoint != null && !_hasSubmitted) {
      _distanceKm = GeoDistance.calculateDistanceKm(
        _guessedPoint!,
        targetPoint,
      );
      final isCorrect = _distanceKm <= _difficulty.mapToleranceKm;
      final speedBonus = _remainingSeconds >= _difficulty.mapSeconds / 2
          ? 20
          : 0;
      _earnedRoundScore = isCorrect ? (100 + speedBonus) : 0;
    }

    return Stack(
      children: [
        SriLankaMap(
          mapController: _mapController,
          onTap: _onMapTapped,
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.lankaquest.lankanquest',
            ),
            if (_hasSubmitted)
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: targetPoint,
                    radius: 45000,
                    useRadiusInMeter: true,
                    color: AppColors.success.withValues(alpha: 0.2),
                    borderColor: AppColors.success,
                    borderStrokeWidth: 2,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                if (_guessedPoint != null)
                  Marker(
                    point: _guessedPoint!,
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.pin_drop_rounded,
                      color: AppColors.goldInk,
                      size: 40,
                    ),
                  ),
                if (_hasSubmitted)
                  Marker(
                    point: targetPoint,
                    width: 50,
                    height: 50,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.flag_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        SafeArea(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.surfaceElevated),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textPrimary.withValues(alpha: 0.08),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      targetLocation.categoryIcon,
                      color: targetLocation.categoryColor,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Find: ${targetLocation.name}${_difficulty == Difficulty.beginner ? ' · ${targetLocation.district}' : ''}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'District: ${targetLocation.district} • ${targetLocation.historicalPeriod}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              scoreboard,
            ],
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: _hasSubmitted
                  ? _buildRoundSubmittedView(
                      match,
                      'Distance: ${_distanceKm.toStringAsFixed(1)} km from ${targetLocation.name}',
                      canAdvance,
                    )
                  : _buildGuessControls(targetLocation),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGuessControls(LocationModel targetLocation) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _guessedPoint == null
              ? 'Tap the map to locate ${targetLocation.name}'
              : 'Pin placed! Tap Lock In to submit',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: _guessedPoint != null ? () => _submitGuess() : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: const Text(
            'Lock In Guess',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildRoundSubmittedView(
    MatchModel match,
    String subtitle,
    bool canAdvance,
  ) {
    final isSuccess = _earnedRoundScore > 0;
    final isHost = context.read<AuthProvider>().currentUser?.id == match.hostId;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle_rounded : Icons.cancel_rounded,
              color: isSuccess ? AppColors.success : AppColors.error,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isSuccess
                        ? 'Great! +$_earnedRoundScore pts'
                        : 'Missed! 0 pts',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: isSuccess ? AppColors.success : AppColors.error,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_isSavingScore)
          const Text('Saving score…')
        else if (_scoreSaveFailed)
          TextButton(
            onPressed: _isLeaving
                ? null
                : () => _saveRoundScore(match.currentRound),
            child: const Text('Score could not be saved. Retry'),
          )
        else if (isHost && (canAdvance || _canCloseUnanswered)) ...[
          if (!canAdvance) const Text('Unanswered turns score 0 points.'),
          ElevatedButton(
            onPressed: _isAdvancing || _isLeaving
                ? null
                : () => _onNextRound(match),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 44),
            ),
            child: Text(
              match.currentRound >= match.totalRounds
                  ? 'Finish Match & View Podium'
                  : 'Next Round ➔',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ] else ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.goldInk,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  canAdvance
                      ? 'Waiting for the host…'
                      : 'Waiting for players to finish the round…',
                  style: const TextStyle(
                    color: AppColors.goldInk,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
