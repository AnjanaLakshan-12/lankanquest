import 'package:flutter/material.dart';

class LankaQuestLogo extends StatelessWidget {
  const LankaQuestLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 4),
      child: Image.asset(
        'assets/images/lankaquest_logo.jpg',
        width: size,
        height: size,
        excludeFromSemantics: true,
      ),
    );
  }
}
