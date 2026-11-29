import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../services/payhere_service.dart';
import '../../state/auth_provider.dart';

class SandboxCheckoutSheet extends StatefulWidget {
  const SandboxCheckoutSheet({
    super.key,
    required this.programTitle,
    required this.amount,
    this.payHere,
  });
  final String programTitle;
  final double amount;
  final PayHereService? payHere;
  @override
  State<SandboxCheckoutSheet> createState() => _SandboxCheckoutSheetState();
}

class _SandboxCheckoutSheetState extends State<SandboxCheckoutSheet> {
  final _form = GlobalKey<FormState>();
  final _scroll = ScrollController();
  final _fields = <String, TextEditingController>{
    for (final name in [
      'First name',
      'Last name',
      'Email',
      'Phone',
      'Address',
      'City',
    ])
      name: TextEditingController(),
  };
  late final _payHere = widget.payHere ?? PayHereService();
  int _step = 0;
  bool _busy = false;
  bool _cancelled = false;
  String? _error;
  String? _orderId;
  String? _paymentId;
  String get _money =>
      'LKR ${widget.amount.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+\.)'), (m) => '${m[1]},')}';
  String value(String name) => _fields[name]!.text.trim();
  String? get _unavailable => !_payHere.supported
      ? 'Continue in the Android or iOS app to use PayHere checkout.'
      : _payHere.config.error;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider?>()?.currentUser;
    if (user != null && user.email != 'guest@lankaquest.lk') {
      final name = user.name.trim().split(RegExp(r'\s+'));
      _fields['First name']!.text = name.first;
      _fields['Last name']!.text = name.skip(1).join(' ');
      _fields['Email']!.text = user.email;
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _go(int step) {
    FocusScope.of(context).unfocus();
    setState(() {
      _step = step;
      _error = null;
      _cancelled = false;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _next() {
    if (_busy || !_form.currentState!.validate()) return;
    if (_step < 2) {
      _go(_step + 1);
    } else {
      _pay();
    }
  }

  void _pay() {
    if (_busy || _paymentId != null) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _cancelled = false;
      _orderId = _payHere.newOrderId();
    });
    _payHere.launchPayment(
      orderId: _orderId!,
      itemsTitle: widget.programTitle,
      amount: widget.amount,
      donorName: value('First name'),
      lastName: value('Last name'),
      email: value('Email'),
      phone: value('Phone'),
      address: value('Address'),
      city: value('City'),
      onCompleted: (id) {
        if (mounted) {
          setState(() {
            _busy = false;
            _paymentId = id;
            _step = 3;
          });
        }
      },
      onError: (message) {
        if (mounted) {
          setState(() {
            _busy = false;
            _error = message;
          });
        }
      },
      onDismissed: () {
        if (mounted) {
          setState(() {
            _busy = false;
            _cancelled = true;
          });
        }
      },
    );
  }

  Future<void> _copyReference() async {
    await Clipboard.setData(
      ClipboardData(
        text:
            'LankaQuest PayHere sandbox\nMerchant: ${_payHere.config.merchantId}\nOrder: $_orderId\nPayment: ${_paymentId ?? 'No successful payment reference returned'}\nAmount: $_money',
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment references copied')),
      );
    }
  }

  Widget _field(String name, {TextInputType? type, List<String>? autofill}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          key: ValueKey(name),
          controller: _fields[name],
          enabled: !_busy,
          autofillHints: autofill,
          keyboardType: type,
          textInputAction: TextInputAction.next,
          textCapitalization: type == null
              ? TextCapitalization.words
              : TextCapitalization.none,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            labelText: name,
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
          ),
          validator: (input) {
            final text = input?.trim() ?? '';
            if (text.isEmpty) return 'Enter ${name.toLowerCase()}';
            if (name == 'Email' &&
                !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) {
              return 'Enter a valid email address';
            }
            if (name == 'Phone' &&
                !RegExp(r'^\+?[\d\s()-]{9,20}$').hasMatch(text)) {
              return 'Enter a valid phone number';
            }
            return null;
          },
        ),
      );

  Widget _panel(Widget child, {Color color = AppColors.surface}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.cardBorder),
    ),
    child: child,
  );

  Widget _summary() => _panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'YOUR PLEDGE',
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1.2,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.programTitle,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Text(
          _money,
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            color: AppColors.onMint,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Sandbox · No real money will be charged',
          style: TextStyle(fontSize: 12, color: AppColors.onMint),
        ),
      ],
    ),
    color: AppColors.mintSurface,
  );

  Widget _reviewBlock(
    String title,
    String detail,
    int editStep,
    IconData icon,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: _panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              TextButton(
                onPressed: _busy ? null : () => _go(editStep),
                child: const Text('Edit'),
              ),
            ],
          ),
          Text(
            detail,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
        ],
      ),
    ),
  );

  Widget _references() => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    title: const Text('Payment references'),
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: SelectableText(
          'Environment: PayHere sandbox\nMerchant: ${_payHere.config.merchantId}\nOrder: $_orderId\nPayment: ${_paymentId ?? 'Not returned'}',
          style: const TextStyle(fontSize: 12, height: 1.7),
        ),
      ),
      TextButton.icon(
        onPressed: _copyReference,
        icon: const Icon(Icons.copy_outlined),
        label: const Text('Copy references'),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return PopScope(
      canPop: !_busy,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: keyboard),
          child: SizedBox(
            height: (MediaQuery.sizeOf(context).height * .90 - keyboard).clamp(
              220,
              900,
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _step == 3 ? 'Payment result' : 'Review your pledge',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close checkout',
                        onPressed: _busy
                            ? null
                            : () => Navigator.maybePop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                if (_step < 3)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                    child: Row(
                      children: [
                        for (var i = 0; i < 3; i++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: i <= _step
                                          ? AppColors.primary
                                          : AppColors.cardBorder,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    ['1 Contact', '2 Billing', '3 Review'][i],
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: i == _step
                                          ? AppColors.primary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: AutofillGroup(
                      child: Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _summary(),
                            const SizedBox(height: 24),
                            if (_unavailable != null) ...[
                              _panel(
                                Text(_unavailable!),
                                color: AppColors.lavenderSurface,
                              ),
                              const SizedBox(height: 20),
                            ],
                            if (_step == 0) ...[
                              const Text(
                                'Who is making this pledge?',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Use your billing contact details for PayHere.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _field(
                                'First name',
                                autofill: const [AutofillHints.givenName],
                              ),
                              _field(
                                'Last name',
                                autofill: const [AutofillHints.familyName],
                              ),
                              _field(
                                'Email',
                                type: TextInputType.emailAddress,
                                autofill: const [AutofillHints.email],
                              ),
                              _field(
                                'Phone',
                                type: TextInputType.phone,
                                autofill: const [AutofillHints.telephoneNumber],
                              ),
                            ] else if (_step == 1) ...[
                              const Text(
                                'Billing address',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'PayHere requires a billing address. Nothing will be shipped.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _field(
                                'Address',
                                autofill: const [
                                  AutofillHints.streetAddressLine1,
                                ],
                              ),
                              _field(
                                'City',
                                autofill: const [AutofillHints.addressCity],
                              ),
                              const ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  Icons.public,
                                  color: AppColors.primary,
                                ),
                                title: Text('Sri Lanka'),
                                subtitle: Text('Billing country'),
                              ),
                            ] else if (_step == 2) ...[
                              _reviewBlock(
                                'Contact',
                                '${value('First name')} ${value('Last name')}\n${value('Email')}\n${value('Phone')}',
                                0,
                                Icons.person_outline,
                              ),
                              _reviewBlock(
                                'Billing address',
                                '${value('Address')}\n${value('City')}, Sri Lanka',
                                1,
                                Icons.location_on_outlined,
                              ),
                              _panel(
                                const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.lock_outline,
                                          color: AppColors.primary,
                                        ),
                                        SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            'Card payment with PayHere',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12),
                                    Text(
                                      'Enter your test card in the PayHere window next. LankaQuest does not collect your card number or security code.',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ] else ...[
                              const Icon(
                                Icons.check_circle_outline,
                                size: 56,
                                color: AppColors.onMint,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'PayHere reported success',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 12),
                              SelectableText(
                                'Payment reference: $_paymentId',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'This is a sandbox payment. No real donation was collected. This result came from the PayHere app window; dashboard and server confirmation have not been checked.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                            if (_error != null || _cancelled) ...[
                              const SizedBox(height: 16),
                              Semantics(
                                liveRegion: true,
                                child: _panel(
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _cancelled
                                            ? 'Checkout cancelled'
                                            : 'Payment not completed',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        _cancelled
                                            ? 'No successful payment reference was returned. Your details are here if you want to try again.'
                                            : _error!,
                                      ),
                                    ],
                                  ),
                                  color: AppColors.lavenderSurface,
                                ),
                              ),
                            ],
                            if (_orderId != null) _references(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      top: BorderSide(color: AppColors.cardBorder),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton(
                        onPressed: _busy || (_step == 2 && _unavailable != null)
                            ? null
                            : _step == 3
                            ? () => Navigator.maybePop(context)
                            : _next,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                        child: _busy
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.onPrimary,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Flexible(
                                    child: Text('PayHere checkout open…'),
                                  ),
                                ],
                              )
                            : Text(
                                _step == 0
                                    ? 'Continue to billing'
                                    : _step == 1
                                    ? 'Review payment'
                                    : _step == 2
                                    ? 'Pay $_money · test'
                                    : 'Done',
                                textAlign: TextAlign.center,
                              ),
                      ),
                      if (_step > 0 && _step < 3 && !_busy)
                        TextButton(
                          onPressed: () => _go(_step - 1),
                          child: const Text('Back'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
