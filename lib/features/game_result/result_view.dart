import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/entrance.dart';
import '../../core/widgets/player_avatar.dart';
import '../../theme/app_colors.dart';
import '../game/application/game_providers.dart';
import '../game/domain/models/player.dart';
import '../game/domain/models/round_result.dart';

/// Cinematic end-of-round summary: outcome, secret location, spy identity,
/// roles, score changes and rematch actions.
class ResultView extends ConsumerWidget {
  const ResultView({super.key});

  void _changePlayers(BuildContext context, WidgetRef ref) {
    ref.read(gameControllerProvider.notifier).abandonGame();
    Navigator.of(context).pushReplacementNamed(AppRoutes.createCircle);
  }

  void _backToHome(BuildContext context, WidgetRef ref) {
    ref.read(gameControllerProvider.notifier).abandonGame();
    Navigator.of(context)
        .popUntil((route) => route.settings.name == AppRoutes.home);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RoundResult? result =
        ref.watch(gameControllerProvider.select((s) => s.result));
    if (result == null) {
      return const SizedBox.shrink();
    }

    final bool circleWins = result.outcome == RoundOutcome.circleWins;
    final Color accent = circleWins ? AppColors.secondary : AppColors.danger;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 108,
            height: 108,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.10),
              border: Border.all(
                color: accent.withValues(alpha: 0.65),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.3),
                  blurRadius: 40,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(
              circleWins
                  ? Icons.shield_outlined
                  : Icons.visibility_off_outlined,
              size: 52,
              color: accent,
            ),
          )
              .animate()
              .scaleXY(begin: 0.6, end: 1.0, duration: 500.ms,
                  curve: Curves.easeOutBack)
              .fadeIn(duration: 350.ms),
          const SizedBox(height: 20),
          Entrance(
            delayMs: 150,
            child: Text(
              circleWins ? 'CIRCLE WINS' : 'SPY ESCAPES',
              textAlign: TextAlign.center,
              style: textTheme.headlineMedium?.copyWith(
                color: accent,
                fontWeight: FontWeight.w800,
                letterSpacing: 3,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Entrance(
            delayMs: 220,
            child: Text(
              result.reason == RoundEndReason.timeExpired
                  ? 'Mission time expired. The Spy remained hidden.'
                  : result.reason.description,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          if (result.accusedName != null &&
              result.reason == RoundEndReason.wrongAccusation) ...[
            const SizedBox(height: 4),
            Entrance(
              delayMs: 260,
              child: Text(
                '${result.accusedName} was innocent.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall
                    ?.copyWith(color: AppColors.textSecondary),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Entrance(
            delayMs: 300,
            child: AppCard(
              glowColor: AppColors.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SECRET LOCATION',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    result.location.locationName,
                    style: textTheme.headlineSmall?.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    result.location.shortFlavorText,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      PlayerAvatar(name: result.spyName, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: result.spyName,
                                style: textTheme.titleMedium?.copyWith(
                                  color: AppColors.danger,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              TextSpan(
                                text: '  was the Spy',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Entrance(
            delayMs: 380,
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ROUND SUMMARY',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final Player player in result.players) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          PlayerAvatar(name: player.name, size: 34),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  player.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  player.isSpy
                                      ? 'The Spy'
                                      : (player.role ?? ''),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: player.isSpy
                                        ? AppColors.danger
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _ScoreDelta(
                              delta: result.scoreDeltas[player.name] ?? 0),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Entrance(
            delayMs: 460,
            child: AppButton(
              label: 'Play Again',
              icon: Icons.replay_rounded,
              pulse: true,
              onPressed: () =>
                  ref.read(gameControllerProvider.notifier).playAgain(),
            ),
          ),
          const SizedBox(height: 12),
          Entrance(
            delayMs: 520,
            child: AppButton(
              label: 'Change Players',
              icon: Icons.group_outlined,
              variant: AppButtonVariant.secondary,
              onPressed: () => _changePlayers(context, ref),
            ),
          ),
          const SizedBox(height: 12),
          Entrance(
            delayMs: 580,
            child: AppButton(
              label: 'Back to Home',
              icon: Icons.home_outlined,
              variant: AppButtonVariant.outline,
              onPressed: () => _backToHome(context, ref),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreDelta extends StatelessWidget {
  const _ScoreDelta({required this.delta});

  final int delta;

  @override
  Widget build(BuildContext context) {
    final bool scored = delta > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scored
            ? AppColors.gold.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: scored
              ? AppColors.gold.withValues(alpha: 0.5)
              : AppColors.border,
        ),
      ),
      child: Text(
        scored ? '+$delta' : '±0',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: scored ? AppColors.gold : AppColors.textSecondary,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}
