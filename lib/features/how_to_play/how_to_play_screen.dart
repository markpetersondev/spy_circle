import 'package:flutter/material.dart';

import '../../app/router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/entrance.dart';
import '../../theme/app_colors.dart';

class _Step {
  const _Step(this.icon, this.accent, this.title, this.description);

  final IconData icon;
  final Color accent;
  final String title;
  final String description;
}

const List<_Step> _steps = [
  _Step(
    Icons.group_add_outlined,
    AppColors.primary,
    'Join the Circle',
    'Add ${AppConstants.minPlayers} to ${AppConstants.maxPlayers} player '
        'names. One phone, everyone in the same room.',
  ),
  _Step(
    Icons.badge_outlined,
    AppColors.secondary,
    'Receive Your Secret Role',
    'Most players learn the secret location and get a role there. '
        'One player becomes the Spy — and learns nothing.',
  ),
  _Step(
    Icons.question_answer_outlined,
    AppColors.gold,
    'Ask Smart Questions',
    'Take turns asking each other about the place. Prove you belong '
        'without exposing the location too easily.',
  ),
  _Step(
    Icons.how_to_vote_outlined,
    AppColors.primary,
    'Expose the Spy',
    'Suspicious of someone? Call a vote. If the Circle agrees on the '
        'right person, the Spy is caught.',
  ),
  _Step(
    Icons.psychology_outlined,
    AppColors.danger,
    "Spy's Final Move",
    'At any moment the Spy can try to name the hidden location. '
        'Guess right and the Spy steals the round.',
  ),
];

/// Five-step visual explanation of the game.
class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('HOW TO PLAY')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                itemCount: _steps.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final _Step step = _steps[index];
                  return Entrance(
                    delayMs: 70 * index,
                    child: AppCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: step.accent.withValues(alpha: 0.12),
                              border: Border.all(
                                color: step.accent.withValues(alpha: 0.5),
                              ),
                            ),
                            child:
                                Icon(step.icon, color: step.accent, size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'STEP ${index + 1}',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: step.accent,
                                    letterSpacing: 2,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  step.title,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  step.description,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: AppButton(
                label: 'Start a Circle',
                icon: Icons.play_arrow_rounded,
                onPressed: () => Navigator.of(context)
                    .pushReplacementNamed(AppRoutes.createCircle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
