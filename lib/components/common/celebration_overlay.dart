import 'dart:math';

import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../services/feedback_service.dart';

/// Shows a full-screen celebratory confetti burst with haptic feedback
class CelebrationOverlay {
  static void show(
    BuildContext context, {
    required String title,
    required String subtitle,
    int? xpAwarded,
  }) {
    FeedbackService.celebrationBurst();

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Celebration',
      barrierColor: Colors.black.withValues(alpha: 0.75),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (ctx, anim1, anim2) => _CelebrationDialog(
        title: title,
        subtitle: subtitle,
        xpAwarded: xpAwarded,
      ),
      transitionBuilder: (ctx, anim, _, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
        child: child,
      ),
    );
  }
}

class _CelebrationDialog extends StatefulWidget {
  const _CelebrationDialog({
    required this.title,
    required this.subtitle,
    this.xpAwarded,
  });

  final String title;
  final String subtitle;
  final int? xpAwarded;

  @override
  State<_CelebrationDialog> createState() => _CelebrationDialogState();
}

class _CelebrationDialogState extends State<_CelebrationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();

    final rng = Random();
    final colors = [
      AppColors.accentGold,
      AppColors.primaryLight,
      const Color(0xFFF59E0B),
      const Color(0xFFEC4899),
      const Color(0xFF8B5CF6),
      Colors.white,
    ];

    _particles = List.generate(45, (i) {
      return _ConfettiParticle(
        x: rng.nextDouble(),
        y: -rng.nextDouble() * 0.4,
        vx: (rng.nextDouble() - 0.5) * 0.5,
        vy: 0.4 + rng.nextDouble() * 0.7,
        size: 5.0 + rng.nextDouble() * 7.0,
        color: colors[rng.nextInt(colors.length)],
        rotation: rng.nextDouble() * 2 * pi,
        rotationSpeed: (rng.nextDouble() - 0.5) * 6,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Confetti Particle Canvas
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (ctx, _) => CustomPaint(
              painter: _ConfettiPainter(
                progress: _controller.value,
                particles: _particles,
              ),
            ),
          ),
        ),

        // 2. Centered Celebration Medal Box
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Material(
              color: Colors.transparent,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 28),
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: AppColors.onMint.withValues(alpha: 0.8),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 28,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Glowing Trophy / Star Icon
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [AppColors.mintSurface, AppColors.accentGold],
                        ),
                        boxShadow: [
                          BoxShadow(color: AppColors.shadow, blurRadius: 20),
                        ],
                      ),
                      child: const Icon(
                        Icons.military_tech_rounded,
                        size: 46,
                        color: AppColors.onMint,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Celebration Title
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Subtitle
                    Text(
                      widget.subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),

                    // XP Award Badge
                    if (widget.xpAwarded != null && widget.xpAwarded! > 0) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.mintSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.onMint.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Icon(
                              Icons.stars_rounded,
                              color: AppColors.onMint,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '+${widget.xpAwarded} EXP EARNED',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.onMint,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    // Continue Button
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Awesome!',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfettiParticle {
  _ConfettiParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.rotation,
    required this.rotationSpeed,
  });

  double x;
  double y;
  final double vx;
  final double vy;
  final double size;
  final Color color;
  double rotation;
  final double rotationSpeed;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress, required this.particles});

  final double progress;
  final List<_ConfettiParticle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      final currentY = (p.y + p.vy * progress) * size.height;
      final currentX = (p.x + p.vx * progress) * size.width;
      final currentRot = p.rotation + p.rotationSpeed * progress;

      if (currentY > size.height) continue;

      paint.color = p.color.withValues(
        alpha: (1.0 - progress * 0.4).clamp(0.0, 1.0),
      );

      canvas.save();
      canvas.translate(currentX, currentY);
      canvas.rotate(currentRot);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: p.size,
          height: p.size * 0.6,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => true;
}
