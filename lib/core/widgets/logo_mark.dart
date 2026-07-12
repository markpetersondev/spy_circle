import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// The Spy Circle logo: a radar/target mark drawn with concentric rings,
/// crosshairs and a glowing center eye.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: size * 0.4,
            spreadRadius: 2,
          ),
        ],
      ),
      child: CustomPaint(painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2;

    final Paint fill = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF1B2233), Color(0xFF0A0D16)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, fill);

    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.030
      ..color = AppColors.primary;
    canvas.drawCircle(center, radius * 0.94, ring);

    ring
      ..strokeWidth = size.width * 0.016
      ..color = AppColors.secondary.withValues(alpha: 0.8);
    canvas.drawCircle(center, radius * 0.66, ring);

    ring.color = AppColors.primary.withValues(alpha: 0.5);
    canvas.drawCircle(center, radius * 0.42, ring);

    // Crosshair ticks at the four compass points.
    final Paint tick = Paint()
      ..strokeWidth = size.width * 0.030
      ..strokeCap = StrokeCap.round
      ..color = AppColors.secondary;
    for (int i = 0; i < 4; i++) {
      final double angle = i * math.pi / 2;
      final Offset direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * radius * 0.76,
        center + direction * radius * 0.92,
        tick,
      );
    }

    // Center eye.
    final Paint pupil = Paint()..color = AppColors.secondary;
    canvas.drawCircle(center, radius * 0.14, pupil);
    final Paint glow = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, radius * 0.2, glow);
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
