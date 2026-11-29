import 'dart:math';

import 'difficulty_model.dart';

/// Represents a standalone Grade 11 Sri Lankan History multiple-choice question.
///
/// Intentionally isolated from map coordinates, location IDs, and 3D/AR models.
class Grade11HistoryQuestion {
  const Grade11HistoryQuestion({
    required this.id,
    required this.level,
    required this.question,
    required this.correctAnswer,
    required this.distractors,
    required this.explanation,
  });

  factory Grade11HistoryQuestion.fromJson(Map<String, dynamic> json) {
    return Grade11HistoryQuestion(
      id: json['id'] as String,
      level: Difficulty.parse(json['level']),
      question: json['question'] as String,
      correctAnswer: json['correctAnswer'] as String,
      distractors: List<String>.unmodifiable(
        (json['distractors'] as List<dynamic>).cast<String>(),
      ),
      explanation: json['explanation'] as String,
    );
  }

  final String id;
  final Difficulty level;
  final String question;
  final String correctAnswer;
  final List<String> distractors;
  final String explanation;

  /// Returns a newly shuffled list containing the correct answer and 3 distractors.
  List<String> shuffledOptions([Random? random]) {
    final options = <String>[correctAnswer, ...distractors];
    options.shuffle(random);
    return options;
  }
}

/// Records an incorrectly answered question for the final results breakdown.
class MissedHistoryQuestion {
  const MissedHistoryQuestion({
    required this.questionNumber,
    required this.question,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.explanation,
  });

  final int questionNumber;
  final String question;
  final String selectedAnswer;
  final String correctAnswer;
  final String explanation;
}
