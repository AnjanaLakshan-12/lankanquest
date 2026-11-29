import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lankanquest/data/grade11_history_questions.dart';
import 'package:lankanquest/pages/game/grade11_history_quiz_screen.dart';
import 'package:lankanquest/pages/game/grade11_history_results_screen.dart';
import 'package:lankanquest/models/difficulty_model.dart';
import 'package:lankanquest/services/game_session_store.dart';

void main() {
  group('Quizzes dataset', () {
    test(
      'contains 60 questions split evenly (20 per level) with 3 distractors',
      () {
        expect(grade11HistoryQuestions.length, 60);
        for (final level in Difficulty.values) {
          final levelQuestions = questionsForLevel(level);
          expect(levelQuestions.length, 20, reason: 'Expected 20 for $level');
          for (final q in levelQuestions) {
            expect(q.level, level);
            expect(q.question.trim(), isNotEmpty);
            expect(q.correctAnswer.trim(), isNotEmpty);
            expect(q.explanation.trim(), isNotEmpty);
            expect(q.distractors.length, 3);
            final all = q.shuffledOptions(Random(42));
            expect(all.length, 4);
            expect(all.toSet().length, 4);
            expect(all, contains(q.correctAnswer));
          }
        }
      },
    );
  });

  group('Quizzes widget flow & saved state', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      for (final level in Difficulty.values) {
        await GameSessionStore.instance.clear(
          userId: 'guest',
          modeKey: 'quizzes_${level.name}',
        );
      }
    });

    testWidgets('shows progress, instant feedback, and navigates to results', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(430, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: Grade11HistoryQuizScreen(
            difficulty: Difficulty.beginner,
            random: Random(7),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Quizzes · Beginner'), findsOneWidget);
      expect(find.text('Question 1 of 20'), findsOneWidget);
      expect(find.text('Score: 0'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      // Next Question is disabled before selecting an option.
      final nextBtnBefore = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Next Question'),
      );
      expect(nextBtnBefore.onPressed, isNull);

      final beginnerQuestions = questionsForLevel(Difficulty.beginner);

      // Answer Q1 correctly.
      final q1 = beginnerQuestions.first;
      await tester.scrollUntilVisible(find.text(q1.correctAnswer), 100);
      await tester.ensureVisible(find.text(q1.correctAnswer));
      await tester.pumpAndSettle();
      await tester.tap(find.text(q1.correctAnswer));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Correct!'), 100);
      expect(find.text('Correct!'), findsOneWidget);
      expect(find.text(q1.explanation), findsOneWidget);
      expect(find.text('Score: 1'), findsOneWidget);

      final nextBtnAfter = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Next Question'),
      );
      expect(nextBtnAfter.onPressed, isNotNull);

      // Answer remaining 19 questions (Q2 wrong, Q3..Q20 right).
      for (var i = 1; i < beginnerQuestions.length; i++) {
        await tester.tap(find.widgetWithText(FilledButton, 'Next Question'));
        await tester.pumpAndSettle();

        expect(find.text('Question ${i + 1} of 20'), findsOneWidget);
        final current = beginnerQuestions[i];
        final tapText = i == 1
            ? current.distractors.first
            : current.correctAnswer;
        await tester.scrollUntilVisible(find.text(tapText), 100);
        await tester.ensureVisible(find.text(tapText));
        await tester.pumpAndSettle();
        await tester.tap(find.text(tapText));
        await tester.pumpAndSettle();

        if (i == 1) {
          await tester.scrollUntilVisible(find.text('Incorrect'), 100);
          expect(find.text('Incorrect'), findsOneWidget);
          expect(
            find.text('Correct answer: ${current.correctAnswer}'),
            findsOneWidget,
          );
        }
      }

      // Final button says View Results.
      await tester.tap(find.widgetWithText(FilledButton, 'View Results'));
      await tester.pumpAndSettle();

      expect(find.byType(Grade11HistoryResultsScreen), findsOneWidget);
      expect(find.text('Quizzes · Beginner Results'), findsOneWidget);
      expect(find.text('19 / 20'), findsOneWidget);
      expect(find.text('95% Accuracy'), findsOneWidget);
      expect(find.text('Missed Questions (1)'), findsOneWidget);

      // Restart Quiz returns to Question 1 with Score: 0.
      await tester.tap(
        find.widgetWithIcon(FilledButton, Icons.refresh_rounded),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Grade11HistoryQuizScreen), findsOneWidget);
      expect(find.text('Question 1 of 20'), findsOneWidget);
      expect(find.text('Score: 0'), findsOneWidget);
    });

    testWidgets('saves user state and resumes at the next question', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(430, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final intermediateQuestions = questionsForLevel(Difficulty.intermediate);

      // Session 1: answer Q1 (correct), Q2 (wrong), Q3 (correct) -> stops after Q3.
      await tester.pumpWidget(
        MaterialApp(
          home: Grade11HistoryQuizScreen(
            difficulty: Difficulty.intermediate,
            random: Random(11),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (var i = 0; i < 3; i++) {
        final q = intermediateQuestions[i];
        final tapText = i == 1 ? q.distractors.first : q.correctAnswer;
        await tester.scrollUntilVisible(find.text(tapText), 100);
        await tester.ensureVisible(find.text(tapText));
        await tester.pumpAndSettle();
        await tester.tap(find.text(tapText));
        await tester.pumpAndSettle();
        if (i < 2) {
          await tester.tap(find.widgetWithText(FilledButton, 'Next Question'));
          await tester.pumpAndSettle();
        }
      }

      expect(find.text('Question 3 of 20'), findsOneWidget);
      expect(find.text('Score: 2'), findsOneWidget);

      // Unmount quiz screen (simulating leaving the quiz).
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      await tester.pumpAndSettle();

      // Session 2: reopen Intermediate quiz -> resumes directly at Question 4 with Score: 2.
      await tester.pumpWidget(
        MaterialApp(
          home: Grade11HistoryQuizScreen(
            difficulty: Difficulty.intermediate,
            random: Random(11),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Quizzes · Intermediate'), findsOneWidget);
      expect(find.text('Question 4 of 20'), findsOneWidget);
      expect(find.text('Score: 2'), findsOneWidget);
      expect(find.text('Resumed at Question 4 of 20'), findsOneWidget);
    });
  });
}
