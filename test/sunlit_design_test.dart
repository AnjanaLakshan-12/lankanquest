import 'package:flutter/material.dart';
import 'package:lankanquest/pages/discoveries/discovery_detail_screen.dart';
import 'package:lankanquest/components/common/celebration_overlay.dart';
import 'package:flutter/services.dart';
import 'package:lankanquest/data/sri_lanka_locations.dart';
import 'package:lankanquest/components/explore/location_detail_bottom_sheet.dart';
import 'package:lankanquest/pages/game/play_screen.dart';
import 'package:lankanquest/pages/profile/profile_screen.dart';
import 'package:lankanquest/pages/profile/badges_screen.dart';
import 'package:lankanquest/pages/discoveries/discovery_collection_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:lankanquest/config/app_theme.dart';
import 'package:lankanquest/state/auth_provider.dart';
import 'package:lankanquest/pages/auth/login_screen.dart';
import 'package:lankanquest/pages/auth/register_screen.dart';
import 'package:lankanquest/pages/home/home_screen.dart';
import 'package:lankanquest/pages/game/timeline_game_screen.dart';
import 'package:lankanquest/models/user_model.dart';

class PreviewAuth extends ChangeNotifier implements AuthProvider {
  @override
  UserModel? get currentUser => UserModel(
    id: 'preview',
    name: 'Anjana',
    email: 'explorer@example.com',
    createdAt: DateTime(2026),
  );
  @override
  bool get isLoading => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final loader = FontLoader('Poppins');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(rootBundle.load('assets/fonts/Poppins-$weight.ttf'));
    }
    await loader.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  Future<void> render(
    WidgetTester tester,
    Widget screen, {
    double scale = 1,
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => PreviewAuth(),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Auth forms fit small phones with enlarged text and validate locally',
    (tester) async {
      for (final screen in [const LoginScreen(), const RegisterScreen()]) {
        await render(tester, screen, scale: 1.6, size: const Size(320, 640));
        expect(tester.takeException(), isNull);
        final submit = find.byType(ElevatedButton).first;
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pumpAndSettle();
        expect(find.textContaining('Please enter'), findsWidgets);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('Timeline can be reordered with accessible arrow controls', (
    tester,
  ) async {
    await render(
      tester,
      const TimelineGameScreen(),
      scale: 1.3,
      size: const Size(320, 640),
    );
    final arrows = find.byWidgetPredicate(
      (w) =>
          w is IconButton &&
          (w.tooltip?.startsWith('Move ') ?? false) &&
          (w.tooltip?.endsWith('later') ?? false),
    );
    final title = tester.widget<IconButton>(arrows.first).tooltip;
    await tester.tap(arrows.first);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(arrows.first).tooltip, isNot(title));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Content screens remain readable on small phones with larger text',
    (tester) async {
      for (final screen in [
        HomeScreen(onNavigateToExplore: () {}, onNavigateToPlay: () {}),
        const PlayScreen(),
        const ProfileScreen(),
        const BadgesScreen(),
        const DiscoveryCollectionScreen(),
        Scaffold(
          body: LocationDetailBottomSheet(
            location: sriLankaLocations[2],
            onStartChallenge: () {},
          ),
        ),
      ]) {
        await render(tester, screen, scale: 1.6, size: const Size(320, 640));
        expect(
          tester.takeException(),
          isNull,
          reason: screen.runtimeType.toString(),
        );
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: screen.runtimeType.toString(),
        );
      }
    },
  );

  testWidgets('Periwinkle and Mint home screen renders without overflow', (
    tester,
  ) async {
    await render(
      tester,
      HomeScreen(onNavigateToExplore: () {}, onNavigateToPlay: () {}),
    );
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/premium-home.png'),
    );
  });
  testWidgets('Periwinkle and Mint login preview', (tester) async {
    await render(tester, const LoginScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/premium-login.png'),
    );
  });
  testWidgets('Approved Play and Profile layouts render at mobile size', (
    tester,
  ) async {
    for (final entry in <String, Widget>{
      'play': const PlayScreen(),
      'profile': const ProfileScreen(),
      'badges': const BadgesScreen(),
      'discoveries': const DiscoveryCollectionScreen(),
    }.entries) {
      await render(tester, entry.value);
      expect(tester.takeException(), isNull, reason: entry.key);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/mint-${entry.key}.png'),
      );
    }
  });

  testWidgets('Home quest expansion and arena navigation remain functional', (
    tester,
  ) async {
    var opened = false;
    await render(
      tester,
      HomeScreen(
        onNavigateToExplore: () {},
        onNavigateToPlay: () => opened = true,
      ),
    );
    final expand = find.textContaining(' / 3 complete');
    await tester.ensureVisible(expand);
    await tester.tap(expand);
    await tester.pumpAndSettle();
    expect(find.text('Show less'), findsOneWidget);
    await tester.tap(find.text('Show less'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('View all'));
    await tester.tap(find.text('View all'));
    expect(opened, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Long discovery content and profile edit fit enlarged text', (
    tester,
  ) async {
    await render(
      tester,
      DiscoveryDetailScreen(location: sriLankaLocations[2]),
      scale: 1.6,
      size: const Size(320, 640),
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await render(
      tester,
      const ProfileScreen(),
      scale: 1.6,
      size: const Size(320, 640),
    );
    await tester.tap(find.byTooltip('Edit Profile').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Celebration reward stays readable on small screens', (
    tester,
  ) async {
    await render(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => CelebrationOverlay.show(
              context,
              title: 'You found Sigiriya!',
              subtitle: 'A new story discovered in the heart of Sri Lanka.',
              xpAwarded: 100,
            ),
            child: const Text('Celebrate'),
          ),
        ),
      ),
      scale: 1.6,
      size: const Size(320, 640),
    );
    await tester.tap(find.text('Celebrate'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Awesome!'), findsOneWidget);
  });
}
