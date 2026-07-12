import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/entrance.dart';
import '../../theme/app_colors.dart';
import '../game/application/game_providers.dart';

/// Shown once every dossier has been delivered.
class BriefingCompleteView extends ConsumerWidget {
  const BriefingCompleteView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.secondary.withValues(alpha: 0.1),
              border: Border.all(
                color: AppColors.secondary.withValues(alpha: 0.6),
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.task_alt_rounded,
              color: AppColors.secondary,
              size: 52,
            ),
          )
              .animate()
              .scaleXY(begin: 0.7, end: 1.0, duration: 450.ms,
                  curve: Curves.easeOutBack)
              .fadeIn(duration: 300.ms),
          const SizedBox(height: 32),
          Entrance(
            delayMs: 150,
            child: Text(
              'Briefing Complete',
              style: textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 14),
          Entrance(
            delayMs: 250,
            child: Text(
              'All dossiers have been delivered.\n'
              'Start asking questions. ${AppConstants.secondaryTagline}',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
          ),
          const Spacer(),
          Entrance(
            delayMs: 350,
            child: AppButton(
              label: 'Start Mission',
              icon: Icons.timer_outlined,
              pulse: true,
              onPressed: () =>
                  ref.read(gameControllerProvider.notifier).startMission(),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
