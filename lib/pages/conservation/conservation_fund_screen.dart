import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import 'sandbox_checkout_sheet.dart';

class ConservationFundScreen extends StatefulWidget {
  const ConservationFundScreen({super.key, this.initialCauseId});
  final String? initialCauseId;

  @override
  State<ConservationFundScreen> createState() => _ConservationFundScreenState();
}

class _Program {
  const _Program(
    this.id,
    this.category,
    this.title,
    this.description,
    this.purpose,
    this.icon,
  );
  final String id, category, title, description, purpose;
  final IconData icon;
}

class _ConservationFundScreenState extends State<ConservationFundScreen> {
  static const _programs = [
    _Program(
      'site_care',
      'Site Care',
      'Keep Heritage Sites Clean',
      'Organised cleanups and waste-sorting supplies near heritage sites, with permission from site managers.',
      'Proposed use: cleanup supplies and waste-sorting kits.',
      Icons.wb_sunny_outlined,
    ),
    _Program(
      'youth_access',
      'Youth Access',
      'Help a Student Explore',
      'Transport and entry costs for educational heritage visits for students who need support.',
      'Proposed use: transport and educational entry costs.',
      Icons.school_outlined,
    ),
    _Program(
      'digital_archive',
      'Digital Archive',
      'Protect Ancient Knowledge',
      'Digitising historical documents with a participating library or archive.',
      'Proposed use: document scanning and digital preservation.',
      Icons.menu_book_outlined,
    ),
    _Program(
      'ancient_tanks',
      'Ancient Tanks',
      'Care for Our Reservoirs',
      'Community cleanups and environmental education around historic reservoirs such as Parakrama Samudraya.',
      'Proposed use: cleanup supplies and environmental learning materials.',
      Icons.water_drop_outlined,
    ),
  ];
  int _selected = 0;
  bool _expanded = true;
  final _amounts = List<double>.filled(4, 1500);
  _Program get _program => _programs[_selected];
  String _money(double amount) =>
      'LKR ${amount.round().toString().replaceAllMapped(RegExp(r"(\d)(?=(\d{3})+(?!\d))"), (m) => '${m[1]},')}';

  @override
  void initState() {
    super.initState();
    final index = _programs.indexWhere((p) => p.id == widget.initialCauseId);
    if (index >= 0) _selected = index;
  }

  void _review() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SandboxCheckoutSheet(
        programTitle: _program.title,
        amount: _amounts[_selected],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 20),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                decoration: const BoxDecoration(
                  color: AppColors.conservationNavy,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(26),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Back',
                          onPressed: () => Navigator.maybePop(context),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.onPrimary,
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'HERITAGE PROGRAMS',
                            style: TextStyle(
                              color: AppColors.onPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        const Chip(
                          label: Text(
                            'Sandbox',
                            style: TextStyle(fontSize: 11),
                          ),
                          backgroundColor: AppColors.mintSurface,
                          side: BorderSide.none,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Support Cultural Stewardship',
                      style: TextStyle(
                        color: AppColors.onPrimary,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Explore a proposed program and choose your pledge amount.',
                      style: TextStyle(
                        color: AppColors.onPrimary,
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Text(
                  'Proposed programs · No real money collected',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              for (var i = 0; i < _programs.length; i++) _card(i),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Selected program',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              _program.title,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Pledge',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            _money(_amounts[_selected]),
                            style: const TextStyle(
                              color: AppColors.conservationGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.conservationGreen,
                        foregroundColor: AppColors.onPrimary,
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _review,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: const Text('Review pledge'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _card(int index) {
    final p = _programs[index];
    final open = index == _selected && _expanded;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: open ? AppColors.conservationGreen : AppColors.cardBorder,
        ),
        boxShadow: open
            ? const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          Semantics(
            expanded: open,
            child: InkWell(
              onTap: () => setState(() {
                _expanded = index == _selected ? !_expanded : true;
                _selected = index;
              }),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: open
                            ? AppColors.conservationGreen
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        p.icon,
                        color: open
                            ? AppColors.onPrimary
                            : AppColors.textSecondary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '0${index + 1}  ${p.category}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            p.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      open
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: open
                          ? AppColors.conservationGreen
                          : AppColors.textSecondary,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.description,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Adjust pledge',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                            Text(
                              _money(_amounts[index]),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.conservationGreen,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _amounts[index],
                          min: 500,
                          max: 10000,
                          divisions: 19,
                          activeColor: AppColors.conservationGreen,
                          label: _money(_amounts[index]),
                          semanticFormatterCallback: _money,
                          onChanged: (value) =>
                              setState(() => _amounts[index] = value),
                        ),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('LKR 500', style: TextStyle(fontSize: 10)),
                            Text('LKR 10,000', style: TextStyle(fontSize: 10)),
                          ],
                        ),
                        const Divider(height: 24),
                        Text(
                          p.purpose,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.onMint,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
