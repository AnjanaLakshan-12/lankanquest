import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/common/difficulty_picker.dart';
import '../../config/app_colors.dart';
import '../../data/grade11_history_questions.dart';
import '../../models/difficulty_model.dart';
import '../../models/grade11_history_question_model.dart';
import '../../services/feedback_service.dart';
import '../../services/game_session_store.dart';
import '../../state/auth_provider.dart';
import 'grade11_history_results_screen.dart';

/// Standalone Quizzes screen for Beginner, Intermediate, and Advanced levels.
///
/// Persists mid-quiz progress per user and level via [GameSessionStore].
/// Completely isolated from map data, coordinates, and 3D scenes.
class Grade11HistoryQuizScreen extends StatefulWidget {
  const Grade11HistoryQuizScreen({super.key, this.difficulty, this.random});

  final Difficulty? difficulty;
  final Random? random;

  @override
  State<Grade11HistoryQuizScreen> createState() =>
      _Grade11HistoryQuizScreenState();
}

class _Grade11HistoryQuizScreenState extends State<Grade11HistoryQuizScreen> {
  late final Difficulty _difficulty =
      widget.difficulty ?? gameDifficulty(context, GameMode.quizzes);
  late List<Grade11HistoryQuestion> _questions = questionsForLevel(_difficulty);
  final List<MissedHistoryQuestion> _missed = [];
  final ScrollController _scrollController = ScrollController();

  late List<String> _options;
  int _index = 0;
  int _score = 0;
  String? _selected;

  String get _userId =>
      context.read<AuthProvider?>()?.currentUser?.id ?? 'guest';
  String get _modeKey => 'quizzes_${_difficulty.name}';

  @override
  void initState() {
    super.initState();
    _options = _questions.first.shuffledOptions(widget.random);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreSession());
  }

  Future<void> _restoreSession() async {
    if (!mounted) return;
    final saved = await GameSessionStore.instance.load(
      userId: _userId,
      modeKey: _modeKey,
    );
    if (!mounted || saved == null) return;
    if (saved.difficultyName != _difficulty.name) return;

    final byId = {for (final q in _questions) q.id: q};
    final restored = saved.itemIds
        .map((id) => byId[id])
        .whereType<Grade11HistoryQuestion>()
        .toList();
    if (restored.length != saved.itemIds.length ||
        saved.currentIndex <= 0 ||
        saved.currentIndex >= restored.length) {
      return;
    }

    setState(() {
      _questions = restored;
      _index = saved.currentIndex;
      _score = saved.score;
      _selected = null;
      _options = _questions[_index].shuffledOptions(widget.random);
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

  Future<void> _persistProgress(int nextScore) async {
    final nextIndex = _index + 1;
    if (nextIndex >= _questions.length) {
      await GameSessionStore.instance.clear(userId: _userId, modeKey: _modeKey);
      return;
    }
    await GameSessionStore.instance.save(
      userId: _userId,
      modeKey: _modeKey,
      session: SavedGameSession(
        itemIds: _questions.map((q) => q.id).toList(),
        currentIndex: nextIndex,
        score: nextScore,
        difficultyName: _difficulty.name,
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _selectOption(String option) {
    if (_selected != null) return;
    final question = _questions[_index];
    final isCorrect = option == question.correctAnswer;

    if (isCorrect) {
      FeedbackService.victoryPulse();
    } else {
      FeedbackService.errorAlert();
      _missed.add(
        MissedHistoryQuestion(
          questionNumber: _index + 1,
          question: question.question,
          selectedAnswer: option,
          correctAnswer: question.correctAnswer,
          explanation: question.explanation,
        ),
      );
    }

    final nextScore = isCorrect ? _score + 1 : _score;
    setState(() {
      _selected = option;
      _score = nextScore;
    });
    _persistProgress(nextScore);
  }

  void _nextQuestion() {
    if (_selected == null) return;
    if (_index == _questions.length - 1) {
      GameSessionStore.instance.clear(userId: _userId, modeKey: _modeKey);
      context.read<AuthProvider?>()?.recordGameResult(
        GameMode.quizzes,
        _difficulty,
        _score >= (_questions.length * 0.6).round(),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => Grade11HistoryResultsScreen(
            difficulty: _difficulty,
            score: _score,
            totalQuestions: _questions.length,
            missedQuestions: List.unmodifiable(_missed),
            random: widget.random,
          ),
        ),
      );
      return;
    }

    setState(() {
      _index++;
      _selected = null;
      _options = _questions[_index].shuffledOptions(widget.random);
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _restartQuiz() {
    GameSessionStore.instance.clear(userId: _userId, modeKey: _modeKey);
    setState(() {
      _questions = questionsForLevel(_difficulty);
      _index = 0;
      _score = 0;
      _selected = null;
      _missed.clear();
      _options = _questions.first.shuffledOptions(widget.random);
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_index];
    final hasAnswered = _selected != null;
    final isLast = _index == _questions.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text('Quizzes · ${_difficulty.label}'),
        actions: [
          if (_index > 0 || hasAnswered)
            IconButton(
              tooltip: 'Restart Quiz',
              icon: const Icon(Icons.restart_alt_rounded),
              onPressed: _restartQuiz,
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: FilledButton(
            onPressed: hasAnswered ? _nextQuestion : null,
            child: Text(isLast ? 'View Results' : 'Next Question'),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Question ${_index + 1} of ${_questions.length}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lavenderSurface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Score: $_score',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: (_index + 1) / _questions.length,
                          minHeight: 8,
                          backgroundColor: AppColors.surfaceElevated,
                          semanticsLabel: 'Quiz progress',
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    children: [
                      Text(
                        'Sri Lankan & World History · ${_difficulty.label}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        question.question,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 24),
                      for (final option in _options)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _OptionButton(
                            text: option,
                            isSelected: _selected == option,
                            isCorrectOption: option == question.correctAnswer,
                            hasAnswered: hasAnswered,
                            onTap: hasAnswered
                                ? null
                                : () => _selectOption(option),
                          ),
                        ),
                      if (hasAnswered) ...[
                        const SizedBox(height: 8),
                        Semantics(
                          liveRegion: true,
                          child: Card(
                            color: _selected == question.correctAnswer
                                ? AppColors.mintSurface
                                : AppColors.surface,
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        _selected == question.correctAnswer
                                            ? Icons.check_circle_rounded
                                            : Icons.info_outline_rounded,
                                        color:
                                            _selected == question.correctAnswer
                                            ? AppColors.success
                                            : AppColors.error,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _selected == question.correctAnswer
                                            ? 'Correct!'
                                            : 'Incorrect',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color:
                                              _selected ==
                                                  question.correctAnswer
                                              ? AppColors.onMint
                                              : AppColors.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (_selected != question.correctAnswer) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      'Correct answer: ${question.correctAnswer}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Text(
                                    question.explanation,
                                    style: const TextStyle(
                                      height: 1.5,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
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
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.text,
    required this.isSelected,
    required this.isCorrectOption,
    required this.hasAnswered,
    required this.onTap,
  });

  final String text;
  final bool isSelected;
  final bool isCorrectOption;
  final bool hasAnswered;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Color background = AppColors.surface;
    Color borderColor = AppColors.cardBorder;
    Widget? trailing;

    if (hasAnswered) {
      if (isCorrectOption) {
        background = AppColors.mintSurface;
        borderColor = AppColors.success;
        trailing = const Icon(
          Icons.check_circle,
          semanticLabel: 'Correct answer',
          color: AppColors.success,
        );
      } else if (isSelected) {
        background = AppColors.error.withValues(alpha: 0.10);
        borderColor = AppColors.error;
        trailing = const Icon(
          Icons.cancel_outlined,
          semanticLabel: 'Incorrect answer',
          color: AppColors.error,
        );
      }
    }

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.all(18),
        backgroundColor: background,
        disabledForegroundColor: AppColors.textPrimary,
        side: BorderSide(
          color: borderColor,
          width: hasAnswered && (isCorrectOption || isSelected) ? 1.8 : 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(child: Text(text)),
          if (trailing != null) ...[const SizedBox(width: 12), trailing],
        ],
      ),
    );
  }
}
