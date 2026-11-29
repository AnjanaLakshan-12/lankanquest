import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lankanquest/components/common/app_startup.dart';

void main() {
  testWidgets('waits for initialization before building the app', (
    tester,
  ) async {
    final initialization = Completer<void>();
    await tester.pumpWidget(
      AppStartup(
        initialize: () => initialization.future,
        child: const MaterialApp(home: Text('Ready')),
      ),
    );
    expect(find.text('Ready'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    initialization.complete();
    await tester.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);
  });

  testWidgets('failed initialization can be retried', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      AppStartup(
        initialize: () async {
          if (++attempts == 1) throw StateError('Initialization unavailable');
        },
        child: const MaterialApp(home: Text('Ready')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('LankaQuest could not start'), findsOneWidget);
    expect(find.text('Ready'), findsNothing);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);
    expect(attempts, 2);
  });

  testWidgets('timeout offers retry without duplicate initialization', (
    tester,
  ) async {
    final initialization = Completer<void>();
    var attempts = 0;
    await tester.pumpWidget(
      AppStartup(
        initialize: () {
          attempts++;
          return initialization.future;
        },
        child: const MaterialApp(home: Text('Ready')),
      ),
    );
    await tester.pump(const Duration(seconds: 21));
    await tester.pump();
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    initialization.complete();
    await tester.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);
    expect(attempts, 1);
  });
}
