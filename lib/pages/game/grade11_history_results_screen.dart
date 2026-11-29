import 'dart:math';

import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../components/common/quest_ui.dart';
import '../../models/difficulty_model.dart';
import '../../models/grade11_history_question_model.dart';
import 'grade11_history_quiz_screen.dart';

/// Final score breakdown and missed-question review for Quizzes.
class Grade11HistoryResultsScreen extends StatelessWidget {
  const Grade11HistoryResultsScreen({
    super.key,
    required this.difficulty,
    required this.score,
    required this.totalQuestions,
    required this.missedQuestions,
    this.random,
  });

  final Difficulty difficulty;
  final int score;
  final int totalQuestions;
  final List<MissedHistoryQuestion> missedQuestions;
  final Random? random;

  @override
  Widget build(BuildContext context) {
    final percentage = totalQuestions == 0
        ? 0
        : ((score / totalQuestions) * 100).round();
    final isPerfect = score == totalQuestions;

    return Scaffold(
      appBar: AppBar(title: Text('Quizzes · ${difficulty.label} Results')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Icon(
                  isPerfect
                      ? Icons.emoji_events_rounded
                      : Icons.history_edu_rounded,
                  size: 72,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  isPerfect
                      ? 'Outstanding! Perfect Score!'
                      : percentage >= 75
                      ? 'Great Effort!'
                      : 'Keep Studying History!',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Quizzes · ${difficulty.label} Level',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                Card(
                  color: AppColors.mintSurface,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text(
                          '$score / $totalQuestions',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onMint,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$percentage% Accuracy',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onMint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => Grade11HistoryQuizScreen(
                        difficulty: difficulty,
                        random: random,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Restart Quiz'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to Play'),
                ),
                if (missedQuestions.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Text(
                    'Missed Questions (${missedQuestions.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  for (final item in missedQuestions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: QuestCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Question ${item.questionNumber}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.question,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Your answer: ${item.selectedAnswer}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.error,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Correct answer: ${item.correctAnswer}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.success,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.explanation,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
