import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/feedback_service.dart';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../components/common/sri_lanka_map.dart';
import '../../utils/geo_distance.dart';
import '../../data/sri_lanka_locations.dart';
import '../../models/challenge_model.dart';
import '../../models/location_model.dart';
import '../../models/difficulty_model.dart';
import '../../components/common/difficulty_picker.dart';

import '../../services/adaptive_ai_service.dart';
import '../../services/game_service.dart';
import '../../state/auth_provider.dart';

class FindItGameScreen extends StatefulWidget {
  final LocationModel targetLocation;

  const FindItGameScreen({
    super.key,
    required this.targetLocation,
    this.difficulty,
  });
  final Difficulty? difficulty;

  @override
  State<FindItGameScreen> createState() => _FindItGameScreenState();
}

class _FindItGameScreenState extends State<FindItGameScreen> {
  final MapController _mapController = MapController();
  final GameService _gameService = GameService();

  late Difficulty _difficulty;
  late LocationModel _currentLocation;
  late ChallengeModel _challenge;
  LatLng? _guessedPoint;
  bool _hasSubmitted = false;
  bool _isSuccess = false;
  double _distanceKm = 0.0;
  String _hintDirection = '';
  bool _showHint = false;

  int _remainingSeconds = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _difficulty = widget.difficulty ?? gameDifficulty(context, GameMode.map);
    _currentLocation = widget.targetLocation;
    _setupChallenge();
  }

  void _setupChallenge() {
    _timer?.cancel();
    _challenge = ChallengeModel.fromLocation(
      _currentLocation,
      difficulty: _difficulty,
    );
    _guessedPoint = null;
    _hasSubmitted = false;
    _isSuccess = false;
    _distanceKm = 0.0;
    _hintDirection = '';
    _showHint = _difficulty == Difficulty.beginner;
    _remainingSeconds = _challenge.timeLimitSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      }
      if (_remainingSeconds == 0) {
        _timer?.cancel();
        if (!_hasSubmitted) {
          _showTimeOutDialog();
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _onMapTapped(TapPosition tapPosition, LatLng point) {
    FeedbackService.selectionPulse();
    if (_hasSubmitted) return;
    setState(() {
      _guessedPoint = point;
    });
  }

  void _submitGuess() async {
    if (_guessedPoint == null || _hasSubmitted || _remainingSeconds == 0) {
      return;
    }
    _timer?.cancel();

    final targetPoint = LatLng(
      _currentLocation.latitude,
      _currentLocation.longitude,
    );

    final distance = GeoDistance.calculateDistanceKm(
      _guessedPoint!,
      targetPoint,
    );

    final isCorrect = distance <= _challenge.toleranceKm;
    final hint = GeoDistance.getCompassBearingHint(_guessedPoint!, targetPoint);

    setState(() {
      _hasSubmitted = true;
      _isSuccess = isCorrect;
      _distanceKm = distance;
      _hintDirection = hint;
    });

    // Move map to reveal both points
    _mapController.move(targetPoint, 8.5);

    context.read<AuthProvider>().recordGameResult(
      GameMode.map,
      _difficulty,
      isCorrect,
    );

    // Record answer in Adaptive AI engine
    AdaptiveAiService.recordAnswer(
      category: _currentLocation.category,
      isCorrect: isCorrect,
    );

    if (isCorrect) {
      FeedbackService.victoryPulse();
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.currentUser?.id ?? 'guest';
      final speedBonus = _remainingSeconds >= _challenge.timeLimitSeconds / 2
          ? 20
          : 0;

      try {
        await _gameService.awardVictoryXp(
          userId: userId,
          locationId: _currentLocation.id,
          basePoints: 100,
          speedBonus: speedBonus,
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Your answer was correct, but progress was not saved. Check your connection before playing again.',
            ),
          ),
        );
      }
    } else {
      FeedbackService.errorAlert();
    }
  }

  void _advanceToNextMission(LocationModel nextLocation) {
    setState(() {
      _currentLocation = nextLocation;
      _setupChallenge();
    });
    _mapController.move(const LatLng(7.8731, 80.7718), 7.6);
  }

  void _showTimeOutDialog() {
    context.read<AuthProvider>().recordGameResult(
      GameMode.map,
      _difficulty,
      false,
    );
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Time Expired!'),
        content: Text(
          'Time ran out while finding ${_currentLocation.name}. Would you like to try again?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text(
              'Exit to Menu',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _setupChallenge();
              });
            },
            child: const Text('Retry Mission'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final targetPoint = LatLng(
      _currentLocation.latitude,
      _currentLocation.longitude,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('${_difficulty.label} · Find: ${_currentLocation.name}'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
      body: Stack(
        children: [
          // 1. Interactive Guessing Map
          SriLankaMap(
            mapController: _mapController,
            onTap: _onMapTapped,
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.lankaquest.lankanquest',
              ),

              // Circle tolerance around target (revealed after submission)
              if (_hasSubmitted)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: targetPoint,
                      radius: _challenge.toleranceKm * 1000,
                      useRadiusInMeter: true,
                      color: AppColors.success.withValues(alpha: 0.2),
                      borderColor: AppColors.success,
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),

              // Markers
              MarkerLayer(
                markers: [
                  // Player's Guess Marker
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

                  // Actual Target Marker (revealed after submission)
                  if (_hasSubmitted)
                    Marker(
                      point: targetPoint,
                      width: 50,
                      height: 50,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.textPrimary.withValues(
                                alpha: 0.08,
                              ),
                              blurRadius: 8,
                            ),
                          ],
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

          // 2. Mission Header Banner
          SafeArea(
            child: Container(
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              _currentLocation.categoryIcon,
                              color: _currentLocation.categoryColor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _currentLocation.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          _showHint
                              ? Icons.lightbulb_rounded
                              : Icons.lightbulb_outline_rounded,
                          color: AppColors.goldInk,
                        ),
                        tooltip: _showHint ? 'Hide hint' : 'Show hint',
                        onPressed: () {
                          setState(() {
                            _showHint = !_showHint;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _challenge.prompt,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (_showHint) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.royalYellow.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Hint: ${_challenge.historicalHint}',
                        style: const TextStyle(
                          color: AppColors.goldInk,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // 3. Bottom Action / Results Panel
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
                    ? _buildResultPanel()
                    : _buildGuessPrompt(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuessPrompt() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _guessedPoint == null
              ? 'Tap the map where you think ${_currentLocation.name} is located'
              : 'Pin placed! Tap Confirm Guess to verify',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: _guessedPoint != null ? _submitGuess : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: const Text(
            'Confirm Guess',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildResultPanel() {
    final speedBonus = _remainingSeconds >= _challenge.timeLimitSeconds / 2
        ? 20
        : 0;
    final totalXp = 100 + speedBonus;

    // Find the next location in sequence
    final currentIndex = sriLankaLocations.indexWhere(
      (l) => l.id == _currentLocation.id,
    );
    final LocationModel? nextLocation =
        (currentIndex >= 0 && currentIndex + 1 < sriLankaLocations.length)
        ? sriLankaLocations[currentIndex + 1]
        : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _isSuccess
                    ? AppColors.success.withValues(alpha: 0.2)
                    : AppColors.error.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isSuccess ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: _isSuccess ? AppColors.success : AppColors.error,
                size: 32,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isSuccess
                        ? 'Discovered ${_currentLocation.name}!'
                        : 'Not quite! Distance: ${_distanceKm.toStringAsFixed(1)} km',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _isSuccess ? AppColors.success : AppColors.error,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isSuccess
                        ? 'Distance: ${_distanceKm.toStringAsFixed(1)} km (Within ${_challenge.toleranceKm.toInt()} km radius)'
                        : 'Look further $_hintDirection towards ${_currentLocation.district} District!',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        if (_isSuccess) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.mintSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.accentGold),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                const Text(
                  'Reward Unlocked:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '+$totalXp XP ${speedBonus > 0 ? "Speed Bonus Included!" : ""}',
                  style: const TextStyle(
                    color: AppColors.onMint,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Action Buttons Row
        Row(
          children: [
            if (!_isSuccess) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _setupChallenge();
                    });
                  },
                  child: const Text('Try Again'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surfaceElevated,
                    foregroundColor: AppColors.textPrimary,
                  ),
                  child: const Text('Exit to Map'),
                ),
              ),
            ] else ...[
              // If success and there is a next location
              if (nextLocation != null) ...[
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => _advanceToNextMission(nextLocation),
                    icon: const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.onPrimary,
                    ),
                    label: Text(
                      'Next: ${nextLocation.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Return'),
                  ),
                ),
              ] else ...[
                // All 4 locations completed!
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.emoji_events_rounded,
                      color: AppColors.onPrimary,
                    ),
                    label: const Text('All Missions Complete! Return'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ],
    );
  }
}
