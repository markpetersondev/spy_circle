import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/app_colors.dart';

enum AppButtonVariant { primary, secondary, outline, danger, dangerOutline }

/// The app's standard button. Primary buttons carry a soft pulsing glow.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.expanded = true,
    this.pulse = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool expanded;

  /// When true, the button glow gently pulses (primary CTAs only).
  final bool pulse;

  bool get _isFilled =>
      variant == AppButtonVariant.primary || variant == AppButtonVariant.danger;

  Color get _accent => switch (variant) {
        AppButtonVariant.primary => AppColors.primary,
        AppButtonVariant.secondary => AppColors.textPrimary,
        AppButtonVariant.outline => AppColors.secondary,
        AppButtonVariant.danger ||
        AppButtonVariant.dangerOutline =>
          AppColors.danger,
      };

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;

    final Gradient? gradient = switch (variant) {
      AppButtonVariant.primary => AppColors.primaryGradient,
      AppButtonVariant.danger => AppColors.dangerGradient,
      _ => null,
    };

    final Color textColor = _isFilled
        ? AppColors.textPrimary
        : (variant == AppButtonVariant.secondary
            ? AppColors.textPrimary
            : _accent);

    Widget button = Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            gradient: enabled ? gradient : null,
            color: !enabled
                ? AppColors.surface
                : (_isFilled
                    ? null
                    : (variant == AppButtonVariant.secondary
                        ? AppColors.surfaceElevated
                        : Colors.transparent)),
            borderRadius: BorderRadius.circular(18),
            border: _isFilled && enabled
                ? null
                : Border.all(
                    color: enabled
                        ? (variant == AppButtonVariant.secondary
                            ? AppColors.border
                            : _accent.withValues(alpha: 0.65))
                        : AppColors.border,
                  ),
            boxShadow: enabled && _isFilled
                ? [
                    BoxShadow(
                      color: _accent.withValues(alpha: 0.35),
                      blurRadius: 22,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon,
                        size: 20,
                        color: enabled ? textColor : AppColors.textSecondary),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color:
                                enabled ? textColor : AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (pulse && enabled && _isFilled) {
      button = button
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .scaleXY(
            begin: 1.0,
            end: 1.02,
            duration: 1200.ms,
            curve: Curves.easeInOut,
          );
    }

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
