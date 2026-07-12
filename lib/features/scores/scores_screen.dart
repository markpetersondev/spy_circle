import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/entrance.dart';
import '../../core/widgets/player_avatar.dart';
import '../../theme/app_colors.dart';
import '../game/application/game_providers.dart';
import '../game/domain/services/score_service.dart';

/// Local session scoreboard, persisted across app restarts.
class ScoresScreen extends ConsumerWidget {
  const ScoresScreen({super.key});

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Reset Session Scores?',
      message: 'All points and the round counter will be cleared. '
          'This cannot be undone.',
      confirmLabel: 'Reset Scores',
      destructive: true,
    );
    if (confirmed) {
      await ref.read(sessionScoresProvider.notifier).reset();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SessionScores scores = ref.watch(sessionScoresProvider);
    final List<MapEntry<String, int>> ranked = scores.ranked;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('SESSION SCORES')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Entrance(
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.flag_outlined,
                          size: 18, color: AppColors.textSecondary),
                      const SizedBox(width: 10),
                      Text(
                        'Rounds played: ${scores.roundsPlayed}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ranked.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.emoji_events_outlined,
                                size: 56, color: AppColors.textSecondary),
                            const SizedBox(height: 16),
                            Text(
                              'No scores yet',
                              style: textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Finish a round and the points will land here.',
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                      itemCount: ranked.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final MapEntry<String, int> entry = ranked[index];
                        final bool isLeader =
                            index == 0 && entry.value > 0;
                        return Entrance(
                          delayMs: 50 * index,
                          child: AppCard(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            borderColor: isLeader
                                ? AppColors.gold.withValues(alpha: 0.6)
                                : null,
                            glowColor: isLeader ? AppColors.gold : null,
                            child: Row(
                              children: [
                                Text(
                                  '${index + 1}',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: isLeader
                                        ? AppColors.gold
                                        : AppColors.textSecondary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                PlayerAvatar(
                                  name: entry.key,
                                  size: 40,
                                  highlighted: isLeader,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (isLeader) ...[
                                  const Icon(Icons.workspace_premium_rounded,
                                      color: AppColors.gold, size: 20),
                                  const SizedBox(width: 8),
                                ],
                                Text(
                                  '${entry.value} pts',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: isLeader
                                        ? AppColors.gold
                                        : AppColors.secondary,
                                    fontWeight: FontWeight.w800,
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
              child: Column(
                children: [
                  AppButton(
                    label: 'Reset Session Scores',
                    icon: Icons.restart_alt_rounded,
                    variant: AppButtonVariant.dangerOutline,
                    onPressed: ranked.isEmpty && scores.roundsPlayed == 0
                        ? null
                        : () => _confirmReset(context, ref),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Back to Home',
                    icon: Icons.home_outlined,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).popUntil(
                      (route) =>
                          route.settings.name == AppRoutes.home ||
                          route.isFirst,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
