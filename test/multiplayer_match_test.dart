import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lankanquest/data/kingdom_difficulty_questions.dart';
import 'package:lankanquest/data/kingdom_questions.dart';
import 'package:lankanquest/models/match_model.dart';
import 'package:lankanquest/models/user_model.dart';
import 'package:lankanquest/pages/multiplayer/match_lobby_screen.dart';
import 'package:lankanquest/services/multiplayer_service.dart';
import 'package:lankanquest/state/auth_provider.dart';
import 'package:provider/provider.dart';

class _MatchAuth extends ChangeNotifier implements AuthProvider {
  _MatchAuth(String id)
    : currentUser = UserModel(
        id: id,
        name: id,
        email: '$id@example.com',
        createdAt: DateTime(2026),
      );

  @override
  final UserModel currentUser;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeFirebaseFirestore firestore;
  late MultiplayerService host;
  late MultiplayerService guest;
  late MatchModel match;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    host = MultiplayerService(firestore: firestore);
    guest = MultiplayerService(firestore: firestore);
    match = await host.createMatch(
      hostId: 'host',
      hostName: 'Host Explorer',
      totalRounds: 2,
      category: 'All Categories',
      gameMode: 'kingdomQuiz',
    );
  });

  Future<void> joinGuest() async {
    final joined = await guest.joinMatchWithCode(
      roomCode: match.roomCode,
      userId: 'guest',
      userName: 'Guest Explorer',
    );
    expect(joined?.id, match.id);
  }

  Future<void> openLobby(WidgetTester tester, String userId) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => _MatchAuth(userId),
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        MatchLobbyScreen(matchId: match.id, service: host),
                  ),
                ),
                child: const Text('Open lobby'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open lobby'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
  }

  test(
    'the live lobby receives joins and includes players without a score field',
    () async {
      final roster = StreamIterator(host.streamMatchPlayers(match.id));
      addTearDown(roster.cancel);
      expect(await roster.moveNext(), isTrue);
      expect(roster.current.map((player) => player.id), ['host']);
      await joinGuest();
      expect(await roster.moveNext(), isTrue);
      expect(
        roster.current.map((player) => player.id),
        unorderedEquals(['host', 'guest']),
      );

      await firestore
          .collection('matches')
          .doc(match.id)
          .collection('players')
          .doc('legacy')
          .set({'name': 'Legacy Player'});
      expect(await roster.moveNext(), isTrue);
      final legacy = roster.current.singleWhere(
        (player) => player.id == 'legacy',
      );
      expect(legacy.score, 0);
      await joinGuest();
      expect(await host.loadFinalStandings(match.id), hasLength(3));
    },
  );

  test(
    'rounds wait for saved scores and final standings include every player',
    () async {
      await joinGuest();
      await host.startMatch(match.id, 'host');

      Future<void> score(String id, int round, int points) =>
          host.submitRoundScore(
            matchId: match.id,
            userId: id,
            round: round,
            roundScore: points,
          );
      Future<bool> advance(int round) => host.advanceToNextRound(
        matchId: match.id,
        userId: 'host',
        currentRound: round,
      );

      await score('host', 1, 100);
      await score('host', 1, 100);
      expect(await advance(1), isFalse);
      await score('guest', 1, 120);
      expect(await advance(1), isTrue);
      await score('guest', 1, 120);
      await score('host', 2, 100);
      expect(await advance(2), isFalse);
      await score('guest', 2, 100);
      expect(await advance(2), isTrue);
      expect(
        (await guest
                .streamMatch(match.id)
                .firstWhere((match) => match?.status == MatchStatus.completed))
            ?.status,
        MatchStatus.completed,
      );
      await score('host', 2, 120);

      final results = await guest.loadFinalStandings(match.id);
      expect(results.map((player) => player.name), [
        'Guest Explorer',
        'Host Explorer',
      ]);
      expect(results.map((player) => player.score), [220, 200]);
    },
  );

  test(
    'a departing host forfeits and the guest can finish the match',
    () async {
      await joinGuest();
      await host.startMatch(match.id, 'host');
      await host.submitRoundScore(
        matchId: match.id,
        userId: 'host',
        round: 1,
        roundScore: 120,
      );
      await host.leaveMatch(matchId: match.id, userId: 'host');
      expect(
        (await guest
                .streamMatch(match.id)
                .firstWhere((match) => match?.hostId == 'guest'))
            ?.hostId,
        'guest',
      );

      for (final round in [1, 2]) {
        await guest.submitRoundScore(
          matchId: match.id,
          userId: 'guest',
          round: round,
          roundScore: 0,
        );
        expect(
          await guest.advanceToNextRound(
            matchId: match.id,
            userId: 'guest',
            currentRound: round,
          ),
          isTrue,
        );
      }
      final results = await guest.loadFinalStandings(match.id);
      expect(results.map((player) => player.id), ['guest', 'host']);
      expect(results.last.hasLeft, isTrue);
      expect(results.last.score, 120);
    },
  );

  testWidgets('the lobby updates and the host sees the winner and each score', (
    tester,
  ) async {
    match = await host.createMatch(
      hostId: 'host',
      hostName: 'Host Explorer',
      totalRounds: 1,
      category: 'All Categories',
      gameMode: 'kingdomQuiz',
    );
    await openLobby(tester, 'host');
    expect(find.text('Host Explorer (You)'), findsOneWidget);
    expect(find.text('Guest Explorer'), findsNothing);
    await joinGuest();
    await tester.pumpAndSettle();
    expect(find.text('Guest Explorer'), findsOneWidget);

    await tester.tap(find.text('Start Multiplayer Match'));
    await tester.pumpAndSettle();
    await guest.submitRoundScore(
      matchId: match.id,
      userId: 'guest',
      round: 1,
      roundScore: 100,
    );
    await tester.pumpAndSettle();
    final question = [
      ...kingdomQuestions,
      ...kingdomDifficultyQuestions,
    ].firstWhere((question) => question.id == match.locationIds.single);
    final wrongAnswer =
        question.answers[(question.correctIndex + 1) % question.answers.length];
    final answer = find.text(wrongAnswer);
    await tester.ensureVisible(answer);
    await tester.tap(answer);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Finish Match & View Podium'));
    await tester.pumpAndSettle();
    expect(find.text('Winner: Guest Explorer (100 pts)'), findsOneWidget);
    expect(find.text('Host Explorer (You)'), findsOneWidget);
    expect(find.text('Guest Explorer'), findsOneWidget);
    expect(find.text('100 pts'), findsOneWidget);
    expect(find.text('0 pts'), findsOneWidget);
  });

  testWidgets('a guest can confirm leaving an active match', (tester) async {
    await joinGuest();
    await openLobby(tester, 'guest');
    await host.startMatch(match.id, 'host');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Leave match'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep playing'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Leave match'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave match'));
    await tester.pumpAndSettle();
    expect(find.text('Open lobby'), findsOneWidget);
    final roster = await host.loadFinalStandings(match.id);
    expect(
      roster.singleWhere((player) => player.id == 'guest').hasLeft,
      isTrue,
    );
  });

  test(
    'an unanswered round leaves the player’s earlier points intact',
    () async {
      await joinGuest();
      await host.startMatch(match.id, 'host');
      await guest.submitRoundScore(
        matchId: match.id,
        userId: 'guest',
        round: 1,
        roundScore: 100,
      );
      expect(
        await host.advanceToNextRound(
          matchId: match.id,
          userId: 'host',
          currentRound: 1,
          allowUnanswered: true,
        ),
        isTrue,
      );
      await host.submitRoundScore(
        matchId: match.id,
        userId: 'host',
        round: 2,
        roundScore: 120,
      );
      expect(
        await host.advanceToNextRound(
          matchId: match.id,
          userId: 'host',
          currentRound: 2,
          allowUnanswered: true,
        ),
        isTrue,
      );
      final results = await guest.loadFinalStandings(match.id);
      expect(results.map((player) => player.score), [120, 100]);
    },
  );
}
