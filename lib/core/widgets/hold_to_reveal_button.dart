import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../constants/app_constants.dart';

/// A press-and-hold button that fires [onRevealed] after the hold completes.
///
/// The fill animates across the button while held, and resets if the finger
/// lifts early — preventing accidental role reveals during pass-and-play.
class HoldToRevealButton extends StatefulWidget {
  const HoldToRevealButton({
    super.key,
    required this.onRevealed,
    this.label = 'Hold to Reveal',
    this.accentColor = AppColors.primary,
  });

  final VoidCallback onRevealed;
  final String label;
  final Color accentColor;

  @override
  State<HoldToRevealButton> createState() => _HoldToRevealButtonState();
}

class _HoldToRevealButtonState extends State<HoldToRevealButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppConstants.holdToRevealDuration,
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatusChanged);
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.onRevealed();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startHold() => _controller.forward(from: 0);

  void _cancelHold() {
    if (!_controller.isCompleted) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${widget.label}. Press and hold for one second.',
      child: GestureDetector(
        onTapDown: (_) => _startHold(),
        onTapUp: (_) => _cancelHold(),
        onTapCancel: _cancelHold,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Container(
              height: 64,
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: widget.accentColor
                      .withValues(alpha: 0.4 + 0.6 * _controller.value),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.accentColor
                        .withValues(alpha: 0.15 + 0.3 * _controller.value),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: _controller.value,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: widget.accentColor.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.fingerprint,
                            color: widget.accentColor, size: 24),
                        const SizedBox(width: 10),
                        Text(
                          widget.label,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
