import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/app_colors.dart';
import 'player_avatar.dart';

/// Full-screen "pass the phone" privacy screen used by the role reveal and
/// voting flows. The [action] slot holds whatever unlocks the next step
/// (a hold-to-reveal button or a plain button).
class PrivacyMask extends StatelessWidget {
  const PrivacyMask({
    super.key,
    required this.playerName,
    required this.supportingText,
    required this.action,
    this.stepLabel,
  });

  final String playerName;
  final String supportingText;
  final Widget action;
  final String? stepLabel;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          const Spacer(),
          if (stepLabel != null) ...[
            Text(
              stepLabel!,
              style: textTheme.labelLarge?.copyWith(
                color: AppColors.textSecondary,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 24),
          ],
          PlayerAvatar(name: playerName, size: 88, highlighted: true),
          const SizedBox(height: 28),
          Text(
            'Pass the phone to',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium
                ?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            playerName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            supportingText,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary, height: 1.5),
          ),
          const Spacer(),
          action,
          const SizedBox(height: 24),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 350.ms)
        .slideY(begin: 0.04, end: 0, duration: 350.ms, curve: Curves.easeOut);
  }
}
