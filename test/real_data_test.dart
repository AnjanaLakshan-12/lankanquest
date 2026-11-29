import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:lankanquest/state/auth_provider.dart';
import 'package:lankanquest/pages/social/leaderboard_screen.dart';
import 'package:lankanquest/pages/conservation/conservation_fund_screen.dart';
import 'package:lankanquest/models/location_model.dart';
import 'package:lankanquest/models/user_model.dart';
import 'package:lankanquest/services/adaptive_ai_service.dart';
import 'package:lankanquest/services/conservation_service.dart';
import 'package:lankanquest/data/heritage_podcasts.dart';
import 'package:lankanquest/models/podcast_model.dart';
import 'package:lankanquest/components/discoveries/podcast_player_sheet.dart';

class _SignedOutAuth extends ChangeNotifier implements AuthProvider {
  @override
  UserModel? get currentUser => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('episodes without audioUrl show unavailable notice', (
    tester,
  ) async {
    expect(defaultStarterPodcasts, isNotEmpty);
    final episode = PodcastEpisodeModel.fromMap({
      'title': 'Episode',
    }, 'episode');
    expect(episode.narrator, isEmpty);
    expect(episode.durationSeconds, 0);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PodcastPlayerSheet(
            episode: episode,
            locationName: 'Sigiriya',
            locationImageUrl: 'assets/images/sigiriya.jpg',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(minutes: 5));
    expect(find.text('Audio playback is not available yet.'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
    expect(find.textContaining('XP'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty leaderboard stays empty; only database users appear', (
    tester,
  ) async {
    final database = FakeFirebaseFirestore();
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => _SignedOutAuth(),
        child: MaterialApp(home: LeaderboardScreen(firestore: database)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No explorer records yet.'), findsOneWidget);
    expect(find.textContaining('Weekly'), findsNothing);
    expect(find.text('Kavindu Perera'), findsNothing);

    await database.collection('users').doc('actual-player').set({
      'name': 'Actual Player',
      'xp': 75,
      'level': 1,
    });
    await tester.pumpAndSettle();
    expect(find.text('Actual Player'), findsOneWidget);
    expect(find.text('75 XP'), findsOneWidget);
    expect(find.text('No explorer records yet.'), findsNothing);
    expect(find.text('Kavindu Perera'), findsNothing);
  });

  testWidgets('conservation has no simulated checkout or totals', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ConservationFundScreen()));
    expect(
      find.text('Proposed programs · No real money collected'),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsNothing);
    expect(find.textContaining('141,200'), findsNothing);
  });

  test('contribution processing cannot create a fake receipt', () async {
    expect(ConservationService.activeCauses, isEmpty);
    await expectLater(
      ConservationService().processContribution(
        causeId: 'test',
        causeTitle: 'Test',
        locationName: 'Test',
        userId: 'user',
        donorName: 'User',
        schoolOrNote: '',
        amountLkr: 300,
        paymentMethod: 'Card',
      ),
      throwsUnsupportedError,
    );
  });

  test('accuracy starts empty, uses actual answers, and resets', () {
    AdaptiveAiService.resetSession();
    expect(AdaptiveAiService.categoryMastery, isEmpty);
    AdaptiveAiService.recordAnswer(
      category: LocationCategory.history,
      isCorrect: true,
    );
    AdaptiveAiService.recordAnswer(
      category: LocationCategory.history,
      isCorrect: false,
    );
    expect(AdaptiveAiService.categoryMastery[LocationCategory.history], 0.5);
    expect(
      AdaptiveAiService.categoryMastery.containsKey(
        LocationCategory.archaeology,
      ),
      isFalse,
    );
    AdaptiveAiService.resetSession();
    expect(AdaptiveAiService.categoryMastery, isEmpty);
  });
}
