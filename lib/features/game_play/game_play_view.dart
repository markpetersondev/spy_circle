import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/player_avatar.dart';
import '../../core/widgets/timer_ring.dart';
import '../../theme/app_colors.dart';
import '../game/application/game_providers.dart';
import '../game/application/game_state.dart';
import '../game/data/question_prompts.dart';
import '../game/domain/models/game_phase.dart';
import '../game/domain/models/player.dart';

/// The live mission dashboard: countdown, questioner rotation, question
/// inspiration and the vote / spy-guess / pause actions.
class GamePlayView extends ConsumerWidget {
  const GamePlayView({super.key});

  Future<void> _confirmVote(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Call a vote now?',
      message: 'Every player will secretly select who they suspect.',
      confirmLabel: 'Start Voting',
    );
    if (confirmed) {
      ref.read(gameControllerProvider.notifier).startVote();
    }
  }

  Future<void> _confirmSpyGuess(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Only the Spy should continue.',
      message: 'A wrong guess ends the mission immediately.',
      confirmLabel: 'I Am the Spy',
      destructive: true,
    );
    if (confirmed) {
      ref.read(gameControllerProvider.notifier).startSpyGuess();
    }
  }

  Future<void> _confirmEndMission(BuildContext context, WidgetRef ref) async {
    final NavigatorState navigator = Navigator.of(context);
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'End Mission?',
      message: 'The round will be abandoned and no points will be awarded.',
      confirmLabel: 'End Mission',
      destructive: true,
    );
    if (confirmed) {
      ref.read(gameControllerProvider.notifier).abandonGame();
      navigator.popUntil((route) => route.settings.name == AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GameState state = ref.watch(gameControllerProvider);
    final bool paused = state.phase == GamePhase.paused;
    if (state.players.isEmpty) {
      return const SizedBox.shrink();
    }
    final Player questioner = state.players[state.questionerIndex];
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              TimerRing(
                remainingSeconds: state.remainingSeconds,
                totalSeconds: state.totalSeconds,
                durationLabel: '${state.settings.roundMinutes} MIN ROUND',
                paused: paused,
              ),
              const SizedBox(height: 20),
              AppCard(
                glowColor: AppColors.primary,
                child: Column(
                  children: [
                    Text(
                      'QUESTION TURN',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        PlayerAvatar(
                          name: questioner.name,
                          size: 48,
                          highlighted: true,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            questioner.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        AppButton(
                          label: 'Next',
                          icon: Icons.skip_next_rounded,
                          variant: AppButtonVariant.outline,
                          expanded: false,
                          onPressed: paused
                              ? null
                              : () => ref
                                  .read(gameControllerProvider.notifier)
                                  .nextQuestioner(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.players.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) => PlayerAvatar(
                          name: state.players[index].name,
                          size: 40,
                          highlighted: index == state.questionerIndex,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'QUESTION INSPIRATION',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.textSecondary,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            questionPrompts[state.promptIndex],
                            style: textTheme.bodyLarge?.copyWith(
                              color: AppColors.secondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'New question idea',
                      onPressed: paused
                          ? null
                          : () => ref
                              .read(gameControllerProvider.notifier)
                              .refreshPrompt(),
                      icon: const Icon(Icons.refresh_rounded,
                          color: AppColors.secondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Call a Vote',
                icon: Icons.how_to_vote_outlined,
                variant: AppButtonVariant.outline,
                onPressed: paused ? null : () => _confirmVote(context, ref),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'I Am the Spy: Guess Location',
                icon: Icons.psychology_outlined,
                variant: AppButtonVariant.dangerOutline,
                onPressed:
                    paused ? null : () => _confirmSpyGuess(context, ref),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: paused ? 'Mission Paused' : 'Pause Mission',
                icon: Icons.pause_rounded,
                variant: AppButtonVariant.secondary,
                onPressed: paused
                    ? null
                    : () => ref
                        .read(gameControllerProvider.notifier)
                        .pauseMission(),
              ),
            ],
          ),
        ),
        if (paused)
          _PausedOverlay(
            onResume: () =>
                ref.read(gameControllerProvider.notifier).resumeMission(),
            onEnd: () => _confirmEndMission(context, ref),
          ),
      ],
    );
  }
}

class _PausedOverlay extends StatelessWidget {
  const _PausedOverlay({required this.onResume, required this.onEnd});

  final VoidCallback onResume;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ColoredBox(
      color: AppColors.background.withValues(alpha: 0.92),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.pause_circle_outline_rounded,
                size: 72, color: AppColors.gold),
            const SizedBox(height: 20),
            Text(
              'MISSION PAUSED',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'The countdown is frozen. Keep the conversation on hold.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 36),
            AppButton(
              label: 'Resume Mission',
              icon: Icons.play_arrow_rounded,
              onPressed: onResume,
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'End Mission',
              icon: Icons.flag_outlined,
              variant: AppButtonVariant.dangerOutline,
              onPressed: onEnd,
            ),
          ],
        ),
      ),
    );
  }
}
