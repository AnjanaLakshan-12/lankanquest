import 'package:flutter/material.dart';

import '../../config/app_colors.dart';

/// Offline vector illustration of Sigiriya, shared by the welcome and quest views.
class HeritageLandscape extends StatelessWidget {
  const HeritageLandscape({super.key, this.height = 170});
  final double height;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Illustration of Sigiriya rock fortress in the morning sun',
    image: true,
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _LandscapePainter()),
    ),
  );
}

class _LandscapePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 180);
    final paint = Paint();
    canvas.drawCircle(
      const Offset(275, 48),
      31,
      paint..color = AppColors.accentGold,
    );
    final far = Path()
      ..moveTo(0, 132)
      ..quadraticBezierTo(65, 72, 142, 135)
      ..quadraticBezierTo(255, 72, 360, 124)
      ..lineTo(360, 180)
      ..lineTo(0, 180)
      ..close();
    canvas.drawPath(far, paint..color = const Color(0xFFD7DDAB));
    final rock = Path()
      ..moveTo(91, 155)
      ..lineTo(111, 77)
      ..quadraticBezierTo(120, 57, 141, 57)
      ..lineTo(226, 57)
      ..quadraticBezierTo(246, 62, 249, 82)
      ..lineTo(271, 160)
      ..close();
    canvas.drawPath(rock, paint..color = const Color(0xFFC58D54));
    final face = Path()
      ..moveTo(141, 64)
      ..lineTo(226, 64)
      ..lineTo(248, 159)
      ..lineTo(127, 159)
      ..close();
    canvas.drawPath(face, paint..color = const Color(0xFFDCA86B));
    paint
      ..color = const Color(0xFF9C693F)
      ..strokeWidth = 3;
    for (var i = 0; i < 5; i++) {
      canvas.drawLine(
        Offset(148 + i * 18, 82),
        Offset(140 + i * 23, 145),
        paint,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(128, 51, 104, 10),
        const Radius.circular(4),
      ),
      paint..color = const Color(0xFF71834B),
    );
    for (var i = 0; i < 4; i++) {
      canvas.drawRect(
        Rect.fromLTWH(148 + i * 18, 40, 12, 12),
        paint..color = AppColors.clay,
      );
    }
    final near = Path()
      ..moveTo(0, 159)
      ..quadraticBezierTo(80, 137, 170, 163)
      ..quadraticBezierTo(276, 132, 360, 153)
      ..lineTo(360, 180)
      ..lineTo(0, 180)
      ..close();
    canvas.drawPath(near, paint..color = const Color(0xFF9DAD73));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
