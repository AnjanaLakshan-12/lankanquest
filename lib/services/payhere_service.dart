import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:payhere_mobilesdk_flutter/payhere_mobilesdk_flutter.dart';

class PayHereConfig {
  const PayHereConfig({
    this.merchantId = const String.fromEnvironment('PAYHERE_MERCHANT_ID'),
    this.merchantSecret = const String.fromEnvironment(
      'PAYHERE_MERCHANT_SECRET',
    ),
    this.notifyUrl = const String.fromEnvironment('PAYHERE_NOTIFY_URL'),
  });
  final String merchantId;
  final String merchantSecret;
  final String notifyUrl;
  String? get error {
    if (!RegExp(r'^\d+$').hasMatch(merchantId) ||
        merchantSecret.trim().isEmpty) {
      return 'Sandbox checkout is not configured in this build.';
    }
    if (notifyUrl.isNotEmpty) {
      final uri = Uri.tryParse(notifyUrl);
      if (uri == null ||
          uri.scheme != 'https' ||
          uri.host.isEmpty ||
          uri.host == 'localhost' ||
          uri.host == '127.0.0.1') {
        return 'The sandbox payment notification address is not configured correctly.';
      }
    }
    return null;
  }
}

class PayHereService {
  PayHereService({this.config = const PayHereConfig()});
  final PayHereConfig config;
  static const isSandbox = true;
  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  String newOrderId() =>
      'LQ-SB-${DateTime.now().millisecondsSinceEpoch}-${Random.secure().nextInt(0xFFFFFF).toRadixString(16)}';

  /// An SDK result is not independent server or dashboard verification.
  /// Never synthesize a payment ID or report a local pledge as a payment.
  void launchPayment({
    required String orderId,
    required String itemsTitle,
    required double amount,
    required String donorName,
    required String email,
    required String phone,
    required String lastName,
    required String address,
    required String city,
    required ValueChanged<String> onCompleted,
    required ValueChanged<String> onError,
    required VoidCallback onDismissed,
  }) {
    if (!supported) {
      onError('PayHere checkout is available in the Android and iOS apps.');
      return;
    }
    if (config.error != null) {
      onError(config.error!);
      return;
    }
    if (!amount.isFinite ||
        amount <= 0 ||
        orderId.trim().isEmpty ||
        [
          itemsTitle,
          donorName,
          lastName,
          email,
          phone,
          address,
          city,
        ].any((s) => s.trim().isEmpty)) {
      onError('Check the amount and billing details before continuing.');
      return;
    }
    final payment = <String, dynamic>{
      'sandbox': true,
      'merchant_id': config.merchantId,
      'merchant_secret': config.merchantSecret,
      // The native bridge requires this key, including for SDK-only tests.
      'notify_url': config.notifyUrl,
      'order_id': orderId, 'items': itemsTitle,
      'amount': amount.toStringAsFixed(2), 'currency': 'LKR',
      'first_name': donorName.trim(), 'last_name': lastName.trim(),
      'email': email.trim(), 'phone': phone.trim(),
      'address': address.trim(), 'city': city.trim(), 'country': 'Sri Lanka',
      'custom_1': 'LankaQuest sandbox', 'custom_2': orderId,
    };
    // Native SDK initiation does not use a Checkout-API hash. Nothing is shipped.
    var settled = false;
    void fail(String message) {
      if (settled) return;
      settled = true;
      onError(
        message.trim().isEmpty
            ? 'PayHere could not complete this payment.'
            : message,
      );
    }

    try {
      PayHere.startPayment(
        payment,
        (id) {
          if (settled) return;
          if (id.trim().isEmpty) {
            fail('PayHere returned no payment reference.');
            return;
          }
          settled = true;
          onCompleted(id.trim());
        },
        fail,
        () {
          if (settled) return;
          settled = true;
          onDismissed();
        },
      );
    } catch (_) {
      fail('PayHere could not open. Please try again from the mobile app.');
    }
  }
}
