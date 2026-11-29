# PayHere sandbox checkout

## Run

Copy `config/payhere.sandbox.example.json` to `config/payhere.sandbox.local.json` and enter the sandbox merchant credentials locally. The local file is Git-ignored. Existing local credentials were preserved during this update.

```powershell
./scripts/run-payhere-sandbox.ps1
# Independent native SDK test without Firebase sign-in:
./scripts/run-payhere-sandbox.ps1 -Diagnostic
```

Alternatively, build the normal app with:

```powershell
flutter build apk --debug --dart-define-from-file=config/payhere.sandbox.local.json
```

Builds without these defines show a configuration message. Hot reload does not change compile-time credentials. Android/iOS native checkout is supported; web and desktop are not.

## Verified integration test

On 28 November 2026, the Pixel 6 Android emulator opened the actual PayHere sandbox card screen and completed a LKR 100 payment using the developer diagnostic entry point and the same payment service used by checkout:

- Merchant: `1239581`
- Order: `LQ-SB-1795840484746-d2ee1d`
- PayHere SDK success reference: `320032695804`

This is an actual SDK callback, not a mocked test result. The private merchant dashboard was not inspected. Search its sandbox transactions for this reference/order. The earlier missing transactions cannot be conclusively diagnosed from an in-app message alone.

Use PayHere's documented sandbox cards, for example Visa `4916217501611292`, with a valid name, CVV and future expiry (enter the slash in `MM/YY`, e.g. `12/30`). Do not save test cards to Google Pay. Opening checkout or viewing the review screen does not complete a payment.

## Checkout behavior

Contact → Billing → Review collects required billing information and prefills available profile details. The native PayHere interface collects card details. The app never collects card numbers or CVV. Changing the SDK-owned card form's appearance would require a different integration supported by PayHere.

Each attempt receives a unique order ID. Errors, cancellation and empty payment references are distinct from success. Copyable diagnostics contain merchant/order/payment references without billing information or secrets. Success is shown only after a nonempty PayHere payment reference.

The app remains sandbox-only. It does not record a real conservation donation or update contribution totals. A client SDK callback is not independent server verification. No notification receiver or server-side payment verification has been implemented; `PAYHERE_NOTIFY_URL` may remain empty for SDK-only testing. Before enabling real payments, implement signature-verified notifications and idempotent order reconciliation on a trusted backend.

If SDK checkout fails, confirm sandbox mode/account credentials and that `com.lankaquest.lankanquest` is authorized under PayHere Settings → Domains & Credentials. Retain the displayed order and error for diagnosis. Do not share the merchant secret.

## References

- [PayHere Flutter SDK](https://support.payhere.lk/api-%26-mobile-sdk/flutter-sdk)
- [Sandbox and test cards](https://support.payhere.lk/sandbox-and-testing)
- [Notification verification](https://support.payhere.lk/api-%26-mobile-sdk/checkout-api)

Widget/service tests mock the native channel to check validation and callbacks; they do not create dashboard transactions.
