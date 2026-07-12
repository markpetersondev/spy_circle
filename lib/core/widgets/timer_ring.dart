import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../constants/app_constants.dart';
import '../utils/time_format.dart';

/// Circular countdown ring. Color shifts from teal/violet to gold under one
/// minute and red under twenty seconds.
class TimerRing extends StatelessWidget {
  const TimerRing({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.durationLabel,
    this.size = 190,
    this.paused = false,
  });

  final int remainingSeconds;
  final int totalSeconds;
  final String durationLabel;
  final double size;
  final bool paused;

  Color get _ringColor {
    if (remainingSeconds <= AppConstants.timerDangerSeconds) {
      return AppColors.danger;
    }
    if (remainingSeconds <= AppConstants.timerWarningSeconds) {
      return AppColors.gold;
    }
    return AppColors.secondary;
  }

  @override
  Widget build(BuildContext context) {
    final double progress =
        totalSeconds == 0 ? 0 : remainingSeconds / totalSeconds;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      label: 'Time remaining ${formatSecondsAsMmSs(remainingSeconds)}',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          fit: StackFit.expand,
          alignment: Alignment.center,
          children: [
            CustomPaint(
              painter: _TimerRingPainter(
                progress: progress.clamp(0.0, 1.0),
                color: _ringColor,
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  formatSecondsAsMmSs(remainingSeconds),
                  style: textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: _ringColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  paused ? 'PAUSED' : durationLabel,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  _TimerRingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = math.min(size.width, size.height) / 2 - 8;

    final Paint trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..color = AppColors.surfaceElevated;
    canvas.drawCircle(center, radius, trackPaint);

    final Paint glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..color = color.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final Paint progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = color;

    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);
    final double sweep = 2 * math.pi * progress;
    canvas.drawArc(arcRect, -math.pi / 2, sweep, false, glowPaint);
    canvas.drawArc(arcRect, -math.pi / 2, sweep, false, progressPaint);
  }

  @override
  bool shouldRepaint(_TimerRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
