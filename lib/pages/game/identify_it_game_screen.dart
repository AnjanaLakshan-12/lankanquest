import 'dart:async';

import 'package:flutter/material.dart';

import '../../config/landmark_images.dart';

import '../../services/feedback_service.dart';

import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../data/sri_lanka_locations.dart';
import '../../data/difficulty_locations.dart';
import '../../models/location_model.dart';
import '../../models/difficulty_model.dart';
import '../../components/common/difficulty_picker.dart';

import '../../services/game_service.dart';
import '../../services/game_session_store.dart';
import '../../state/auth_provider.dart';
import '../../models/quest_model.dart';

class IdentifyItGameScreen extends StatefulWidget {
  const IdentifyItGameScreen({super.key, this.difficulty});
  final Difficulty? difficulty;

  @override
  State<IdentifyItGameScreen> createState() => _IdentifyItGameScreenState();
}

class _IdentifyItGameScreenState extends State<IdentifyItGameScreen> {
  late Difficulty _difficulty;
  final GameService _gameService = GameService();
  int _currentQuestionIndex = 0;
  int _score = 0;
  int _remainingSeconds = 20;
  Timer? _timer;

  LocationModel? _selectedAnswer;
  bool _hasAnswered = false;
  bool _savingReward = false;
  late List<LocationModel> _questions;
  late List<LocationModel> _currentOptions;

  String get _userId =>
      context.read<AuthProvider?>()?.currentUser?.id ?? 'guest';

  @override
  void initState() {
    super.initState();
    _difficulty = widget.difficulty ?? gameDifficulty(context, GameMode.photo);
    _questions = locationsForDifficulty(sriLankaLocations, _difficulty);
    _setupQuestion();
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreSavedSession());
  }

  Future<void> _restoreSavedSession() async {
    if (!mounted) return;
    final saved = await GameSessionStore.instance.load(
      userId: _userId,
      modeKey: 'photo',
    );
    if (!mounted || saved == null) return;
    if (saved.difficultyName != _difficulty.name) return;

    final byId = {for (final loc in sriLankaLocations) loc.id: loc};
    final restored = saved.itemIds
        .map((id) => byId[id])
        .whereType<LocationModel>()
        .toList();
    if (restored.length != saved.itemIds.length ||
        saved.currentIndex <= 0 ||
        saved.currentIndex >= restored.length) {
      return;
    }

    setState(() {
      _questions = restored;
      _currentQuestionIndex = saved.currentIndex;
      _score = saved.score;
      _setupQuestion();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Resumed at Question ${saved.currentIndex + 1} of ${restored.length}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _persistProgress() async {
    final nextIndex = _currentQuestionIndex + 1;
    if (nextIndex >= _questions.length) {
      await GameSessionStore.instance.clear(
        userId: _userId,
        modeKey: 'photo',
      );
      return;
    }
    await GameSessionStore.instance.save(
      userId: _userId,
      modeKey: 'photo',
      session: SavedGameSession(
        itemIds: _questions.map((l) => l.id).toList(),
        currentIndex: nextIndex,
        score: _score,
        difficultyName: _difficulty.name,
      ),
    );
  }

  Future<void> _restartFromBeginning() async {
    await GameSessionStore.instance.clear(
      userId: _userId,
      modeKey: 'photo',
    );
    if (!mounted) return;
    setState(() {
      _questions = locationsForDifficulty(sriLankaLocations, _difficulty);
      _currentQuestionIndex = 0;
      _score = 0;
      _setupQuestion();
    });
  }

  void _setupQuestion() {
    _timer?.cancel();
    _selectedAnswer = null;
    _hasAnswered = false;
    _remainingSeconds = _difficulty.photoSeconds;

    final target = _questions[_currentQuestionIndex];
    // Create options list including correct target and other distractors
    final distractors =
        sriLankaLocations.where((l) => l.id != target.id).toList()..shuffle();
    _currentOptions = [target, ...distractors.take(3)]..shuffle();

    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      }
      if (_remainingSeconds == 0) {
        _timer?.cancel();
        if (!_hasAnswered) {
          _onOptionSelected(null); // Time expired
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onOptionSelected(LocationModel? option) async {
    if (_hasAnswered) return;
    _timer?.cancel();

    final target = _questions[_currentQuestionIndex];
    final isCorrect = option?.id == target.id;
    context.read<AuthProvider>().recordGameResult(
      GameMode.photo,
      _difficulty,
      isCorrect,
    );
    if (isCorrect) {
      FeedbackService.victoryPulse();
    } else {
      FeedbackService.errorAlert();
    }

    setState(() {
      _hasAnswered = true;
      _savingReward = isCorrect;
      _selectedAnswer = option;
    });

    if (isCorrect) {
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.currentUser?.id ?? 'guest';
      try {
        final earned = await _gameService.awardVictoryXp(
          userId: userId,
          locationId: target.id,
          basePoints: 80,
          speedBonus: _remainingSeconds >= _difficulty.photoSeconds / 2
              ? 20
              : 0,
          questType: QuestType.identify,
        );
        if (mounted) setState(() => _score += earned);
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Your answer was correct, but XP could not be saved. Check your connection.',
            ),
          ),
        );
      } finally {
        if (mounted) setState(() => _savingReward = false);
      }
    }
    await _persistProgress();
  }

  void _nextQuestion() {
    if (_currentQuestionIndex + 1 < _questions.length) {
      setState(() {
        _currentQuestionIndex++;
        _setupQuestion();
      });
    } else {
      GameSessionStore.instance.clear(userId: _userId, modeKey: 'photo');
      _showQuizCompletedDialog();
    }
  }

  void _showQuizCompletedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Detective Quiz Complete!'),
        content: Text(
          'You earned $_score XP by identifying Sri Lankan heritage landmarks!',
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Return to Game Menu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = _questions[_currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Photo Detective (${_currentQuestionIndex + 1}/${_questions.length})',
        ),
        actions: [
          if (_currentQuestionIndex > 0)
            IconButton(
              tooltip: 'Restart from Question 1',
              icon: const Icon(Icons.restart_alt_rounded),
              onPressed: _restartFromBeginning,
            ),
          // Timer badge
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _remainingSeconds <= 5
                  ? AppColors.error.withValues(alpha: 0.2)
                  : AppColors.accentGold.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _remainingSeconds <= 5
                    ? AppColors.error
                    : AppColors.onMint,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.timer_rounded,
                  size: 16,
                  color: _remainingSeconds <= 5
                      ? AppColors.error
                      : AppColors.onMint,
                ),
                const SizedBox(width: 4),
                Text(
                  '${_remainingSeconds}s',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _remainingSeconds <= 5
                        ? AppColors.error
                        : AppColors.onMint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Question Heading
            const Text(
              'Which Sri Lankan site is shown below?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Landmark Image Card
            Container(
              height: 220,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Transform.scale(
                  scale: _difficulty == Difficulty.advanced && !_hasAnswered
                      ? 1.8
                      : 1,
                  child: Image(
                    image: heritageImageProvider(target.imageUrl),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: AppColors.surfaceElevated,
                      child: Center(
                        child: Icon(
                          target.categoryIcon,
                          size: 60,
                          color: target.categoryColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Text('${_difficulty.label} · ${_difficulty.photoSeconds} seconds'),
            if (_difficulty == Difficulty.beginner)
              Text('District clue: ${target.district}'),
            const SizedBox(height: 20),

            // 4 Multiple Choice Options
            ..._currentOptions.map((option) {
              final isTarget = option.id == target.id;
              final isChosen = _selectedAnswer?.id == option.id;

              Color buttonColor = AppColors.surface;
              Color borderColor = AppColors.surfaceElevated;
              Color textColor = AppColors.textPrimary;

              if (_hasAnswered) {
                if (isTarget) {
                  buttonColor = AppColors.success.withValues(alpha: 0.25);
                  borderColor = AppColors.success;
                  textColor = AppColors.success;
                } else if (isChosen) {
                  buttonColor = AppColors.error.withValues(alpha: 0.25);
                  borderColor = AppColors.error;
                  textColor = AppColors.error;
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: InkWell(
                  onTap: _hasAnswered ? null : () => _onOptionSelected(option),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: buttonColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: option.categoryColor.withValues(
                            alpha: 0.2,
                          ),
                          child: Icon(
                            option.categoryIcon,
                            size: 16,
                            color: option.categoryColor,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                option.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: textColor,
                                ),
                              ),
                              Text(
                                '${option.district} District • ${option.sinhalaName}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_hasAnswered && isTarget)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.success,
                          ),
                        if (_hasAnswered && isChosen && !isTarget)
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
            const SizedBox(height: 12),

            // Feedback Banner & Next Button after answering
            if (_hasAnswered) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _selectedAnswer?.id == target.id
                        ? AppColors.success.withValues(alpha: 0.5)
                        : AppColors.error.withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedAnswer?.id == target.id
                          ? 'Correct! Discovered ${target.name}'
                          : 'Incorrect! This is ${target.name}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _selectedAnswer?.id == target.id
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      target.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _savingReward ? null : _nextQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  _savingReward
                      ? 'Saving progress…'
                      : _currentQuestionIndex + 1 < _questions.length
                      ? 'Next Photo ➔'
                      : 'View Results',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
