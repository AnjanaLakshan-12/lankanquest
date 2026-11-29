import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lankanquest/pages/conservation/conservation_fund_screen.dart';

void main() {
  testWidgets(
    'program selection, pledge adjustment and review work on mobile',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(home: ConservationFundScreen()),
      );
      expect(find.byType(Slider), findsOneWidget);
      tester.widget<Slider>(find.byType(Slider)).onChanged!(3000);
      await tester.pump();
      expect(find.text('LKR 3,000'), findsNWidgets(2));
      await tester.scrollUntilVisible(find.text('Help a Student Explore'), 200);
      await tester.tap(find.text('Help a Student Explore'));
      await tester.pumpAndSettle();
      expect(find.byType(Slider), findsOneWidget);
      expect(find.text('LKR 1,500'), findsNWidgets(2));
      await tester.tap(find.text('Review pledge'));
      await tester.pumpAndSettle();
      expect(find.text('Review your pledge'), findsOneWidget);
      expect(
        find.text('Sandbox · No real money will be charged'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('narrow screen and large text remain usable', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
          child: child!,
        ),
        home: const ConservationFundScreen(initialCauseId: 'youth_access'),
      ),
    );
    expect(find.text('Review pledge'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
