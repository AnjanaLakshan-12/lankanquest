import 'dart:math';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lankanquest/data/kingdom_questions.dart';
import 'package:lankanquest/pages/game/kingdom_selection_screen.dart';
import 'package:lankanquest/pages/game/kingdom_quiz_results_screen.dart';
import 'package:lankanquest/models/kingdom_quiz_model.dart';
import 'package:lankanquest/services/kingdom_quiz_service.dart';

void main() {
  test(
    'question banks support unique five-question sessions and mixed coverage',
    () {
      expect(
        kingdomQuestions.map((q) => q.id).toSet().length,
        kingdomQuestions.length,
      );
      for (final q in kingdomQuestions) {
        expect(q.answers.toSet().length, 4);
        expect(q.correctIndex, inInclusiveRange(0, 3));
        expect(q.explanation, isNotEmpty);
      }
      for (final kingdom in <Kingdom?>[...Kingdom.values, null]) {
        for (var seed = 0; seed < 20; seed++) {
          final questions = createKingdomQuiz(kingdom, random: Random(seed));
          expect(questions.length, 5);
          expect(questions.map((q) => q.id).toSet().length, 5);
          expect(
            questions.map((q) => q.kingdom).toSet(),
            kingdom == null ? Kingdom.values.toSet() : {kingdom},
          );
        }
      }
    },
  );

  test(
    'completion saves XP and mastery atomically; retry cannot double award',
    () async {
      final db = FakeFirebaseFirestore();
      final player = db.collection('users').doc('player');
      await player.set({'xp': 490});
      final service = KingdomQuizService(firestore: db);
      for (var attempt = 0; attempt < 2; attempt++) {
        expect(
          await service.complete(
            userId: 'player',
            sessionId: 'one',
            kingdom: Kingdom.kandy,
            correctAnswers: 5,
          ),
          100,
        );
      }
      final profile = (await player.get()).data()!;
      expect(profile['xp'], 590);
      expect(profile['level'], 2);
      expect(
        (await player.collection('badges').doc(Kingdom.kandy.badgeId).get())
            .exists,
        isTrue,
      );
      expect((await player.collection('discoveries').get()).docs, isEmpty);
      await service.complete(
        userId: 'player',
        sessionId: 'two',
        kingdom: Kingdom.kandy,
        correctAnswers: 5,
      );
      expect((await player.get()).data()!['xp'], 690);
    },
  );

  test('zero and mixed scores save without mastery; invalid scores and missing users fail', () async {
    final db = FakeFirebaseFirestore();
    final service = KingdomQuizService(firestore: db);
    final player = db.collection('users').doc('player');
    await player.set({'xp': 0});
    await service.complete(
      userId: 'player',
      sessionId: 'zero',
      kingdom: Kingdom.kandy,
      correctAnswers: 0,
    );
    await service.complete(
      userId: 'player',
      sessionId: 'mixed',
      kingdom: null,
      correctAnswers: 5,
    );
    expect((await player.get()).data()!['xp'], 100);
    expect((await player.collection('badges').get()).docs, isEmpty);
    await expectLater(
      service.complete(
        userId: 'player',
        sessionId: 'invalid',
        kingdom: null,
        correctAnswers: 6,
      ),
      throwsArgumentError,
    );
    await expectLater(
      service.complete(
        userId: 'missing',
        sessionId: 'missing',
        kingdom: null,
        correctAnswers: 2,
      ),
      throwsStateError,
    );
  });

  testWidgets('selection, answer lock, explanations, results and replay work', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: KingdomSelectionScreen()));
    await tester.tap(find.text('Anuradhapura'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      final q = kingdomQuestions.firstWhere(
        (q) => find.text(q.prompt).evaluate().isNotEmpty,
      );
      final answer = find.text(q.answers[q.correctIndex]);
      await tester.scrollUntilVisible(answer, 100);
      await Scrollable.ensureVisible(tester.element(answer), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(answer);
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<OutlinedButton>(find.byType(OutlinedButton))
            .every((button) => button.onPressed == null),
        isTrue,
      );
      await tester.scrollUntilVisible(find.text(q.explanation), 100);
      await tester.pumpAndSettle();
      expect(find.text(q.explanation), findsOneWidget);
      await tester.tap(find.text(i == 4 ? 'View results' : 'Next question'));
      await tester.pumpAndSettle();
    }
    expect(find.text('5 / 5 correct'), findsOneWidget);
    expect(find.textContaining('Practice complete'), findsOneWidget);
    await tester.tap(find.text('Play again'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 5 • 0 correct'), findsOneWidget);
  });

  testWidgets('small screen supports large text and incorrect feedback', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.6)),
          child: child!,
        ),
        home: const KingdomSelectionScreen(),
      ),
    );
    await tester.tap(find.text('Anuradhapura'));
    await tester.pumpAndSettle();
    final q = kingdomQuestions.firstWhere(
      (q) => find.text(q.prompt).evaluate().isNotEmpty,
    );
    final wrong = find.text(q.answers[(q.correctIndex + 1) % 4]);
    await tester.scrollUntilVisible(wrong, 100);
    await Scrollable.ensureVisible(tester.element(wrong), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(wrong);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Keep exploring!'), 150);
    await tester.pumpAndSettle();
    expect(
      find.text('Correct answer: ${q.answers[q.correctIndex]}'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed saving can be retried after profile recovery', (
    tester,
  ) async {
    final db = FakeFirebaseFirestore();
    await tester.pumpWidget(
      MaterialApp(
        home: KingdomQuizResultsScreen(
          kingdom: Kingdom.kandy,
          correctAnswers: 3,
          userId: 'player',
          service: KingdomQuizService(firestore: db),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Retry saving'), findsOneWidget);
    expect(find.text('60 XP saved'), findsNothing);
    await db.collection('users').doc('player').set({'xp': 0});
    await tester.tap(find.text('Retry saving'));
    await tester.pumpAndSettle();
    expect(find.text('60 XP saved'), findsOneWidget);
    expect(
      (await db
              .collection('users')
              .doc('player')
              .collection('quizSessions')
              .get())
          .docs
          .length,
      1,
    );
  });

  testWidgets('results display saved XP only after persistence succeeds', (
    tester,
  ) async {
    final db = FakeFirebaseFirestore();
    await db.collection('users').doc('player').set({'xp': 0});
    await tester.pumpWidget(
      MaterialApp(
        home: KingdomQuizResultsScreen(
          kingdom: Kingdom.kandy,
          correctAnswers: 3,
          userId: 'player',
          service: KingdomQuizService(firestore: db),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('60 XP saved'), findsOneWidget);
    expect(
      (await db.collection('users').doc('player').get()).data()!['xp'],
      60,
    );
  });
}
