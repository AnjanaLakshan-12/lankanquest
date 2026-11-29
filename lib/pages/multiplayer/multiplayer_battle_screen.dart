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
  final bool isHost;

  const MultiplayerBattleScreen({
    super.key,
    required this.matchId,
    required this.isHost,
  });

  @override
  State<MultiplayerBattleScreen> createState() =>
      _MultiplayerBattleScreenState();
}

class _MultiplayerBattleScreenState extends State<MultiplayerBattleScreen> {
  final MapController _mapController = MapController();
  final MultiplayerService _multiplayerService = MultiplayerService();

  LatLng? _guessedPoint;
  bool _hasSubmitted = false;
  int _earnedRoundScore = 0;
  double _distanceKm = 0.0;
  int _remainingSeconds = 30;
  Timer? _timer;
  int _lastSyncedRound = 0;
  Difficulty _difficulty = Difficulty.intermediate;

  String? _selectedAnswer;
  String? _feedbackSubtitle;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startRoundTimer(MatchModel match) {
    _timer?.cancel();
    _remainingSeconds =
        match.gameMode == 'map' ? _difficulty.mapSeconds : _difficulty.photoSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _timer?.cancel();
        if (!_hasSubmitted) {
          _submitTimeout(match);
        }
      }
    });
  }

  Future<void> _submitTimeout(MatchModel match) async {
    if (_hasSubmitted) return;
    _earnedRoundScore = 0;
    _feedbackSubtitle = 'Time ran out!';
    setState(() => _hasSubmitted = true);
    final userId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    await _multiplayerService.submitRoundScore(
      matchId: widget.matchId,
      userId: userId,
      roundScore: 0,
    );
  }

  void _onMapTapped(TapPosition tapPosition, LatLng point) {
    if (_hasSubmitted) return;
    setState(() => _guessedPoint = point);
  }

  void _submitGuess({bool timeExpired = false}) async {
    if (_hasSubmitted) return;
    if (timeExpired) _earnedRoundScore = 0;
    _timer?.cancel();

    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.currentUser?.id ?? 'guest';

    setState(() {
      _hasSubmitted = true;
    });

    await _multiplayerService.submitRoundScore(
      matchId: widget.matchId,
      userId: userId,
      roundScore: _earnedRoundScore,
    );
  }

  Future<void> _submitChoice({
    required bool isCorrect,
    required String selectedValue,
    required String feedbackSubtitle,
  }) async {
    if (_hasSubmitted) return;
    _timer?.cancel();
    if (isCorrect) {
      FeedbackService.victoryPulse();
    } else {
      FeedbackService.errorAlert();
    }

    final speedBonus =
        _remainingSeconds >= _difficulty.photoSeconds / 2 ? 20 : 0;
    final roundScore = isCorrect ? (100 + speedBonus) : 0;

    setState(() {
      _hasSubmitted = true;
      _selectedAnswer = selectedValue;
      _earnedRoundScore = roundScore;
      _feedbackSubtitle = feedbackSubtitle;
    });

    final userId = context.read<AuthProvider>().currentUser?.id ?? 'guest';
    await _multiplayerService.submitRoundScore(
      matchId: widget.matchId,
      userId: userId,
      roundScore: roundScore,
    );
  }

  void _onNextRound(MatchModel match) async {
    await _multiplayerService.advanceToNextRound(
      matchId: widget.matchId,
      currentRound: match.currentRound,
      totalRounds: match.totalRounds,
    );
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
    final rng = Random(target.id.hashCode ^ match.id.hashCode ^ match.currentRound);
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

    return StreamBuilder<MatchModel?>(
      stream: _multiplayerService.streamMatch(widget.matchId),
      builder: (context, matchSnapshot) {
        final match = matchSnapshot.data;

        if (match != null && match.status == MatchStatus.completed) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    MultiplayerResultsScreen(matchId: widget.matchId),
              ),
            );
          });
        }

        if (match == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.onMint),
            ),
          );
        }

        _difficulty = match.difficulty;
        if (match.currentRound != _lastSyncedRound) {
          _lastSyncedRound = match.currentRound;
          _hasSubmitted = false;
          _guessedPoint = null;
          _selectedAnswer = null;
          _feedbackSubtitle = null;
          _earnedRoundScore = 0;
          _distanceKm = 0.0;
          _startRoundTimer(match);
          if (match.gameMode == 'map' && match.currentRound > 1) {
            _mapController.move(const LatLng(7.8731, 80.7718), 7.6);
          }
        }

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text(
              '${match.gameModeLabel} · Round ${match.currentRound}/${match.totalRounds}',
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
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
                      '${_remainingSeconds}s',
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
            ],
          ),
          body: switch (match.gameMode) {
            'photo' => _buildPhotoBattle(match, currentUserId),
            'kingdomQuiz' => _buildKingdomQuizBattle(match, currentUserId),
            _ => _buildMapBattle(match, currentUserId),
          },
        );
      },
    );
  }

  Widget _buildLiveScoreboard(String currentUserId) {
    return StreamBuilder<List<MatchPlayerModel>>(
      stream: _multiplayerService.streamMatchPlayers(widget.matchId),
      builder: (context, playersSnapshot) {
        final players = playersSnapshot.data ?? [];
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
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
      },
    );
  }

  Widget _buildPhotoBattle(MatchModel match, String currentUserId) {
    final target = _getLocationForRound(match);
    final options = _photoOptionsForRound(match, target);

    return Column(
      children: [
        const SizedBox(height: 8),
        _buildLiveScoreboard(currentUserId),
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
                            width: _hasSubmitted && (isCorrectOption || isSelected)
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
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildKingdomQuizBattle(MatchModel match, String currentUserId) {
    final question = _getQuestionForRound(match);
    final answers = _quizAnswersForRound(match, question);
    final correctAnswer = question.answers[question.correctIndex];

    return Column(
      children: [
        const SizedBox(height: 8),
        _buildLiveScoreboard(currentUserId),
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
                            width: _hasSubmitted && (isCorrectOption || isSelected)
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
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMapBattle(MatchModel match, String currentUserId) {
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
      final speedBonus =
          _remainingSeconds >= _difficulty.mapSeconds / 2 ? 20 : 0;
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
              _buildLiveScoreboard(currentUserId),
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

  Widget _buildRoundSubmittedView(MatchModel match, String subtitle) {
    final isSuccess = _earnedRoundScore > 0;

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
        if (widget.isHost) ...[
          ElevatedButton(
            onPressed: () => _onNextRound(match),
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
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.goldInk,
                ),
              ),
              SizedBox(width: 10),
              Text(
                'Waiting for other players & host...',
                style: TextStyle(color: AppColors.goldInk, fontSize: 14),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
