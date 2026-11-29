// Developer-only entry point: invokes the real sandbox SDK without app sign-in.
// flutter run -t tool/payhere_sandbox_probe.dart --dart-define-from-file=config/payhere.sandbox.local.json
import 'package:flutter/material.dart';
import 'package:lankanquest/services/payhere_service.dart';

void main() => runApp(const MaterialApp(home: SandboxProbe()));

class SandboxProbe extends StatefulWidget {
  const SandboxProbe({super.key});
  @override
  State<SandboxProbe> createState() => _SandboxProbeState();
}

class _SandboxProbeState extends State<SandboxProbe> {
  final service = PayHereService();
  String status =
      'This invokes PayHere sandbox, not a mock. No real money is charged.';
  bool busy = false;
  void result(String text) {
    if (mounted) {
      setState(() {
        busy = false;
        status = text;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('PayHere sandbox diagnostic')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Merchant: ${service.config.merchantId}'),
          const SizedBox(height: 16),
          SelectableText(status),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: busy
                ? null
                : () {
                    final order = service.newOrderId();
                    setState(() {
                      busy = true;
                      status = 'Order: $order\nOpening the native SDK…';
                    });
                    service.launchPayment(
                      orderId: order,
                      itemsTitle: 'LankaQuest integration test',
                      amount: 100,
                      donorName: 'Test',
                      lastName: 'User',
                      email: 'test@example.com',
                      phone: '0771234567',
                      address: '1 Test Road',
                      city: 'Colombo',
                      onCompleted: (id) => result(
                        'PayHere success\nOrder: $order\nPayment: $id',
                      ),
                      onError: (error) =>
                          result('PayHere error\nOrder: $order\n$error'),
                      onDismissed: () =>
                          result('PayHere dismissed\nOrder: $order'),
                    );
                  },
            child: const Text('Open real PayHere sandbox'),
          ),
        ],
      ),
    ),
  );
}
