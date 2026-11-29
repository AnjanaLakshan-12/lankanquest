import 'dart:math';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:lankanquest/models/difficulty_model.dart';
import 'package:lankanquest/models/user_model.dart';
import 'package:lankanquest/models/match_model.dart';
import 'package:lankanquest/models/challenge_model.dart';
import 'package:lankanquest/models/kingdom_quiz_model.dart';
import 'package:lankanquest/data/kingdom_questions.dart';
import 'package:lankanquest/data/sri_lanka_locations.dart';
import 'package:lankanquest/data/timeline_dataset.dart';
import 'package:lankanquest/services/auth_service.dart';
import 'package:lankanquest/state/auth_provider.dart';
import 'package:lankanquest/pages/auth/starter_challenge_screen.dart';
import 'package:lankanquest/pages/auth/register_screen.dart';
import 'package:lankanquest/pages/auth/auth_gateway.dart';
import 'package:lankanquest/components/common/difficulty_picker.dart';

class LearningAuth extends ChangeNotifier implements AuthProvider {
  LearningAuth(LearningProfile learning)
    : user = UserModel(
        id: 'learner',
        name: 'Learner',
        email: 'learner@example.com',
        createdAt: DateTime(2026),
        learning: learning,
      );
  UserModel user;
  bool fail = false;
  Difficulty? registeredDifficulty;
  @override
  bool get isLoading => false;
  @override
  bool get isAuthenticated => true;
  @override
  String? get errorMessage => null;
  @override
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    Difficulty? startingDifficulty,
  }) async {
    registeredDifficulty = startingDifficulty;
    return true;
  }

  @override
  UserModel get currentUser => user;
  @override
  Future<bool> saveLearning(LearningProfile learning) async {
    if (fail) return false;
    user = user.copyWith(learning: learning);
    notifyListeners();
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('signup passes the selected difficulty to registration', (
    tester,
  ) async {
    final auth = LearningAuth(const LearningProfile.newPlayer());
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: auth,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const RegisterScreen(),
                  ),
                ),
                child: const Text('Register'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    final inputs = find.byType(TextFormField);
    await tester.enterText(inputs.at(0), 'Learner');
    await tester.enterText(inputs.at(1), 'learner@example.com');
    await tester.enterText(inputs.at(2), 'password123');
    await tester.ensureVisible(find.text('Help me choose'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Help me choose'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Advanced').last);
    await tester.pumpAndSettle();
    final submit = find.widgetWithText(ElevatedButton, 'Create account');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(auth.registeredDifficulty, Difficulty.advanced);
    expect(find.text('Register'), findsOneWidget);
  });
  test(
    'legacy and new profiles require onboarding until explicitly completed',
    () {
      final old = UserModel.fromMap({'name': 'Old'}, 'old');
      expect(old.learning.needsStarterChallenge, isTrue);
      for (final game in GameMode.values) {
        expect(old.learning.forGame(game), Difficulty.intermediate);
      }
      final fresh = const LearningProfile.newPlayer(
        startingLevel: Difficulty.advanced,
        choiceMade: true,
      );
      final restored = LearningProfile.fromMap(fresh.toMap());
      expect(restored.onboardingComplete, isFalse);
      expect(restored.startingLevel, Difficulty.advanced);
      expect(old.copyWith(xp: 100).learning, old.learning);
    },
  );

  test('implicit completion cannot bypass starter; explicit finish survives reload', () {
    final implicit = LearningProfile.fromMap({
      'onboardingComplete': true,
      'choiceMade': true,
    });
    expect(implicit.needsStarterChallenge, isTrue);
    final finished = implicit.copyWith(
      onboardingComplete: true,
      onboardingVersion: 1,
    );
    expect(
      LearningProfile.fromMap(finished.toMap()).needsStarterChallenge,
      isFalse,
    );
    final earlierAssessment = LearningProfile.fromMap({
      'onboardingComplete': true,
      'assessment': [2, 2, 1, 0, 2, 2],
    });
    expect(earlierAssessment.needsStarterChallenge, isFalse);
  });

  testWidgets(
    'first sign-in gates Home, persists skipping, and does not repeat on login',
    (tester) async {
      final auth = LearningAuth(
        UserModel.fromMap({'name': 'Existing player'}, 'learner').learning,
      );
      Future<void> mount(LearningAuth provider) => tester.pumpWidget(
        ChangeNotifierProvider<AuthProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: AuthGateway(home: Scaffold(body: Text('Home destination'))),
          ),
        ),
      );
      await mount(auth);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'How familiar are you with Sri Lankan history and landmarks?',
        ),
        findsOneWidget,
      );
      expect(find.text('Home destination'), findsNothing);
      await tester.ensureVisible(find.text('Beginner'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beginner'));
      await tester.pump();
      await tester.ensureVisible(find.text('Skip and use Beginner'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip and use Beginner'));
      await tester.pumpAndSettle();
      expect(find.text('Home destination'), findsOneWidget);
      expect(auth.user.learning.onboardingVersion, 1);
      final restored = UserModel.fromMap(auth.user.toMap(), 'learner');
      await tester.pumpWidget(const SizedBox());
      await mount(LearningAuth(restored.learning));
      await tester.pumpAndSettle();
      expect(find.text('Home destination'), findsOneWidget);
      expect(find.byType(StarterChallengeScreen), findsNothing);
    },
  );

  testWidgets(
    'gateway resumes an assessment and saves the confirmed suggested level',
    (tester) async {
      final auth = LearningAuth(
        const LearningProfile(assessment: [2, 2, 2, 2, 2, 2]),
      );
      await tester.pumpWidget(
        ChangeNotifierProvider<AuthProvider>.value(
          value: auth,
          child: const MaterialApp(
            home: AuthGateway(home: Scaffold(body: Text('Home destination'))),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Suggested: Advanced'), findsOneWidget);
      expect(find.text('Home destination'), findsNothing);
      await tester.ensureVisible(find.text('Continue to Home'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue to Home'));
      await tester.pumpAndSettle();
      expect(find.text('Home destination'), findsOneWidget);
      expect(auth.user.learning.startingLevel, Difficulty.advanced);
      expect(
        LearningProfile.fromMap(auth.user.learning.toMap())
            .needsStarterChallenge,
        isFalse,
      );
    },
  );

  test('every kingdom and difficulty produces five unique, correctly tagged questions', () {
    for (final difficulty in Difficulty.values) {
      for (final kingdom in <Kingdom?>[...Kingdom.values, null]) {
        final questions = createKingdomQuiz(
          kingdom,
          difficulty: difficulty,
          random: Random(5),
        );
        expect(questions.length, 5);
        expect(questions.map((q) => q.id).toSet().length, 5);
        expect(
          questions.every(
            (q) => q.difficulty == difficulty && q.answers.toSet().length == 4,
          ),
          isTrue,
        );
        expect(
          questions.map((q) => q.kingdom).toSet(),
          kingdom == null ? Kingdom.values.toSet() : {kingdom},
        );
      }
    }
  });

  test(
    'map rules and timeline content vary; legacy rooms use intermediate',
    () {
      for (final difficulty in Difficulty.values) {
        final challenge = ChallengeModel.fromLocation(
          defaultStarterLocations.first,
          difficulty: difficulty,
        );
        expect(challenge.timeLimitSeconds, difficulty.mapSeconds);
        expect(challenge.toleranceKm, difficulty.mapToleranceKm);
        expect(
          timelineForDifficulty(difficulty).length,
          difficulty.timelineCount,
        );
        final match = MatchModel.fromMap({
          'difficulty': difficulty.name,
        }, 'room');
        expect(match.copyWith(currentRound: 2).difficulty, difficulty);
        expect(
          MatchModel.fromMap(match.toMap(), 'room').difficulty,
          difficulty,
        );
      }
      expect(
        MatchModel.fromMap({}, 'legacy').difficulty,
        Difficulty.intermediate,
      );
    },
  );

  test('assessment suggestions account for help and never force a level', () {
    expect(
      const LearningProfile(assessment: [2, 2, 2, 2, 2, 2]).suggestedLevel,
      Difficulty.advanced,
    );
    expect(
      const LearningProfile(assessment: [1, 1, 1, 1, 1, 1]).suggestedLevel,
      Difficulty.intermediate,
    );
    expect(
      const LearningProfile(assessment: [0, 0, 1, 0, 2, 0]).suggestedLevel,
      Difficulty.beginner,
    );
    final saved = const LearningProfile(
      startingLevel: Difficulty.beginner,
      recentResults: {
        GameMode.photo: [true, true, true, true, false],
      },
    );
    expect(saved.suggestion(GameMode.photo), Difficulty.intermediate);
    expect(saved.forGame(GameMode.photo), Difficulty.beginner);
    final selected = saved.choosing(GameMode.photo, Difficulty.advanced);
    expect(selected.forGame(GameMode.map), Difficulty.beginner);
    expect(selected.recentResults[GameMode.photo], isEmpty);
  });

  test('learning state persists and results retain only five attempts at the chosen level', () async {
    final db = FakeFirebaseFirestore();
    final service = AuthService(firestore: db);
    final ref = db.collection('users').doc('learner');
    await ref.set({'xp': 500});
    final initial = const LearningProfile.newPlayer().copyWith(
      assessment: [2, 1],
      games: {GameMode.photo: Difficulty.advanced},
    );
    await service.saveLearning('learner', initial);
    for (var i = 0; i < 7; i++) {
      await service.recordGameResult(
        'learner',
        GameMode.photo,
        Difficulty.advanced,
        true,
      );
    }
    await service.recordGameResult(
      'learner',
      GameMode.photo,
      Difficulty.beginner,
      false,
    );
    final restored = (await service.getUserProfile('learner'))!;
    expect(restored.learning.assessment, [2, 1]);
    expect(restored.learning.onboardingComplete, isFalse);
    expect(restored.learning.recentResults[GameMode.photo], [
      true,
      true,
      true,
      true,
      true,
    ]);
    expect(restored.xp, 500);
  });

  Future<void> render(WidgetTester tester, LearningAuth auth, Widget child) =>
      tester.pumpWidget(
        ChangeNotifierProvider<AuthProvider>.value(
          value: auth,
          child: MaterialApp(home: child),
        ),
      );

  testWidgets(
    'starter can be skipped and failed saves keep onboarding pending',
    (tester) async {
      final auth = LearningAuth(const LearningProfile.newPlayer());
      auth.fail = true;
      await render(tester, auth, const StarterChallengeScreen());
      await tester.ensureVisible(find.text('Skip and use Beginner'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip and use Beginner'));
      await tester.pumpAndSettle();
      expect(auth.user.learning.onboardingComplete, isFalse);
      expect(
        find.textContaining('Could not save your progress'),
        findsOneWidget,
      );
      auth.fail = false;
      await tester.tap(find.text('Skip and use Beginner'));
      await tester.pumpAndSettle();
      expect(auth.user.learning.onboardingComplete, isTrue);
      expect(auth.user.learning.forGame(GameMode.photo), Difficulty.beginner);
    },
  );

  testWidgets('starter resumes saved activity and records hint use', (
    tester,
  ) async {
    final auth = LearningAuth(
      const LearningProfile(onboardingComplete: false, assessment: [2]),
    );
    await render(tester, auth, const StarterChallengeScreen());
    expect(find.text('Activity 2 of 6'), findsOneWidget);
    await tester.ensureVisible(find.text('Show hint'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show hint'));
    await tester.pump();
    final answer = find.text('Parakrama Samudra');
    await tester.ensureVisible(answer);
    await tester.pumpAndSettle();
    await tester.tap(answer);
    await tester.pump();
    await tester.ensureVisible(find.text('Next activity'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next activity'));
    await tester.pumpAndSettle();
    expect(auth.user.learning.assessment, [2, 1]);
    expect(find.text('Activity 3 of 6'), findsOneWidget);
  });

  testWidgets('completed starter lets the player override the suggestion', (
    tester,
  ) async {
    final auth = LearningAuth(
      const LearningProfile(
        onboardingComplete: false,
        assessment: [2, 2, 2, 2, 2, 2],
      ),
    );
    await render(tester, auth, const StarterChallengeScreen());
    expect(find.text('Suggested: Advanced'), findsOneWidget);
    await tester.tap(find.text('Beginner'));
    await tester.tap(find.text('Continue to Home'));
    await tester.pumpAndSettle();
    expect(auth.user.learning.onboardingComplete, isTrue);
    expect(auth.user.learning.startingLevel, Difficulty.beginner);
  });

  testWidgets(
    'game picker saves a per-game choice without changing other games',
    (tester) async {
      final auth = LearningAuth(
        const LearningProfile(startingLevel: Difficulty.beginner),
      );
      await render(
        tester,
        auth,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => chooseDifficulty(context, GameMode.photo),
              child: const Text('Choose'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Choose'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Advanced'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(auth.user.learning.forGame(GameMode.photo), Difficulty.advanced);
      expect(
        auth.user.learning.forGame(GameMode.timeline),
        Difficulty.beginner,
      );
    },
  );
}
