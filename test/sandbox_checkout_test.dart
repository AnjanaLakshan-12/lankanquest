import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lankanquest/pages/conservation/sandbox_checkout_sheet.dart';
import 'package:lankanquest/services/payhere_service.dart';

void main() {
  const channel = MethodChannel('payhere_mobilesdk_flutter');
  final service = PayHereService(
    config: const PayHereConfig(
      merchantId: '1239581',
      merchantSecret: 'test-only-secret',
    ),
  );
  Future<void> enter(WidgetTester tester, String label, String text) async {
    final field = find.byKey(ValueKey(label));
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    await tester.enterText(field, text);
  }

  Future<void> review(WidgetTester tester) async {
    await enter(tester, 'First name', 'Test');
    await enter(tester, 'Last name', 'User');
    await enter(tester, 'Email', 'test@example.com');
    await enter(tester, 'Phone', '0770000000');
    await tester.tap(find.text('Continue to billing'));
    await tester.pumpAndSettle();
    await enter(tester, 'Address', 'Test address');
    await enter(tester, 'City', 'Colombo');
    await tester.tap(find.text('Review payment'));
    await tester.pumpAndSettle();
  }

  for (final outcome in [
    'success',
    'error',
    'dismiss',
    'empty',
    'platform-error',
  ]) {
    testWidgets('real SDK bridge receives sandbox request; handles $outcome', (
      tester,
    ) async {
      Map<dynamic, dynamic>? request;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        request = call.arguments as Map;
        if (outcome == 'platform-error') {
          throw PlatformException(
            code: 'network-error',
            message: 'Connection unavailable',
          );
        }
        return [
          {
            'success': outcome == 'success' || outcome == 'empty',
            'fldata': outcome == 'success'
                ? '320000000001'
                : outcome == 'empty'
                ? ''
                : 'Test decline',
            'flcallback': outcome,
          },
        ];
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SandboxCheckoutSheet(
              programTitle: 'Site care',
              amount: 3500,
              payHere: service,
            ),
          ),
        ),
      );
      await review(tester);
      expect(request, isNull); // Reviewing a pledge must not create a payment.
      await tester.tap(find.text('Pay LKR 3,500.00 · test'));
      await tester.pumpAndSettle();
      expect(request?['sandbox'], true);
      expect(request?['merchant_id'], '1239581');
      expect(request?['notify_url'], isA<String>());
      expect(request?['amount'], '3500.00');
      expect(request?['email'], 'test@example.com');
      expect(request?['order_id'], startsWith('LQ-SB-'));
      expect(request?.containsKey('card_number'), false);
      expect(request?.containsKey('cvv'), false);
      expect(request?.containsKey('hash'), false);
      final message = outcome == 'success'
          ? 'PayHere reported success'
          : outcome == 'dismiss'
          ? 'Checkout cancelled'
          : 'Payment not completed';
      await tester.ensureVisible(find.text(message));
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      if (outcome != 'success') {
        expect(find.text('PayHere reported success'), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('invalid contact details do not advance or open PayHere', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SandboxCheckoutSheet(
            programTitle: 'Site care',
            amount: 1500,
            payHere: service,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Continue to billing'));
    await tester.pumpAndSettle();
    expect(find.text('Enter first name'), findsOneWidget);
    expect(find.text('Review payment'), findsNothing);
  });
  testWidgets('unsupported desktop checkout is explained before payment', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SandboxCheckoutSheet(
            programTitle: 'Site care',
            amount: 1500,
            payHere: service,
          ),
        ),
      ),
    );
    expect(
      find.text('Continue in the Android or iOS app to use PayHere checkout.'),
      findsOneWidget,
    );
  }, variant: TargetPlatformVariant({TargetPlatform.windows}));
  testWidgets('checkout stages fit small screens and enlarged text', (
    tester,
  ) async {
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
        home: Scaffold(
          body: SandboxCheckoutSheet(
            programTitle: 'Keep Heritage Sites Clean',
            amount: 3500,
            payHere: service,
          ),
        ),
      ),
    );
    await review(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Pay LKR 3,500.00 · test'), findsOneWidget);
  });
  test('invalid configuration is rejected; local callbacks are optional for native sandbox', () {
    expect(const PayHereConfig().error, isNotNull);
    expect(
      const PayHereConfig(
        merchantId: '1239581',
        merchantSecret: 'test',
        notifyUrl: 'http://localhost/notify',
      ).error,
      isNotNull,
    );
    expect(service.config.error, isNull);
  });
  test('invalid amount cannot invoke native payment', () {
    String? error;
    service.launchPayment(
      orderId: 'test',
      itemsTitle: 'Site care',
      amount: double.nan,
      donorName: 'Test',
      lastName: 'User',
      email: 'test@example.com',
      phone: '0770000000',
      address: 'Address',
      city: 'Colombo',
      onCompleted: (_) => fail('Unexpected payment'),
      onError: (value) => error = value,
      onDismissed: () => fail('Unexpected dismissal'),
    );
    expect(error, contains('amount'));
  });
}
