import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/hold_to_reveal_button.dart';
import '../../core/widgets/privacy_mask.dart';
import '../../theme/app_colors.dart';
import '../game/application/game_providers.dart';
import '../game/application/game_state.dart';
import '../game/domain/models/player.dart';

/// Pass-the-phone dossier delivery. For each player: privacy mask with a
/// hold-to-reveal gate, then the classified role card, then Hide & Pass.
class RoleRevealView extends ConsumerWidget {
  const RoleRevealView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GameState state = ref.watch(gameControllerProvider);
    if (state.players.isEmpty || state.location == null) {
      return const SizedBox.shrink();
    }

    // The key resets the revealed/hidden sub-state for every new player, so
    // a previous player's dossier can never reappear.
    return _RevealStep(
      key: ValueKey(state.revealIndex),
      player: state.players[state.revealIndex],
      locationName: state.location!.locationName,
      locationFlavor: state.location!.shortFlavorText,
      stepLabel:
          'DOSSIER ${state.revealIndex + 1} OF ${state.players.length}',
      onRevealed: () =>
          ref.read(gameControllerProvider.notifier).onRoleRevealed(),
      onHideAndPass: () =>
          ref.read(gameControllerProvider.notifier).advanceReveal(),
    );
  }
}

class _RevealStep extends StatefulWidget {
  const _RevealStep({
    super.key,
    required this.player,
    required this.locationName,
    required this.locationFlavor,
    required this.stepLabel,
    required this.onRevealed,
    required this.onHideAndPass,
  });

  final Player player;
  final String locationName;
  final String locationFlavor;
  final String stepLabel;
  final VoidCallback onRevealed;
  final VoidCallback onHideAndPass;

  @override
  State<_RevealStep> createState() => _RevealStepState();
}

class _RevealStepState extends State<_RevealStep> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    if (!_revealed) {
      return PrivacyMask(
        playerName: widget.player.name,
        stepLabel: widget.stepLabel,
        supportingText: 'Make sure nobody else can see your dossier.',
        // Accent stays neutral here so the mask never hints at spy status.
        action: HoldToRevealButton(
          onRevealed: () {
            widget.onRevealed();
            setState(() => _revealed = true);
          },
        ),
      );
    }
    return _DossierCard(
      player: widget.player,
      locationName: widget.locationName,
      locationFlavor: widget.locationFlavor,
      onHideAndPass: widget.onHideAndPass,
    );
  }
}

class _DossierCard extends StatelessWidget {
  const _DossierCard({
    required this.player,
    required this.locationName,
    required this.locationFlavor,
    required this.onHideAndPass,
  });

  final Player player;
  final String locationName;
  final String locationFlavor;
  final VoidCallback onHideAndPass;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isSpy = player.isSpy;
    final Color accent = isSpy ? AppColors.danger : AppColors.secondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: accent.withValues(alpha: 0.55)),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.15),
                  blurRadius: 36,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lock_outline, size: 16, color: accent),
                    const SizedBox(width: 8),
                    Text(
                      'CLASSIFIED DOSSIER',
                      style: textTheme.labelMedium?.copyWith(
                        color: accent,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _DashedDivider(color: accent.withValues(alpha: 0.4)),
                const SizedBox(height: 16),
                Text(
                  player.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                if (isSpy) ...[
                  Text(
                    'YOU ARE THE SPY',
                    style: textTheme.headlineMedium?.copyWith(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'You do not know the location. Listen closely, blend in, '
                    'and identify the secret before the Circle identifies '
                    'you.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.55,
                    ),
                  ),
                ] else ...[
                  Text(
                    'LOCATION',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    locationName,
                    style: textTheme.headlineSmall?.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    locationFlavor,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'YOUR ROLE',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    player.role ?? '',
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Answer naturally. Do not reveal the location too '
                    'clearly.',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          )
              .animate()
              .fadeIn(duration: 320.ms)
              .flipV(begin: -0.08, end: 0, duration: 420.ms)
              .scaleXY(begin: 0.96, end: 1.0, duration: 320.ms),
          const Spacer(),
          AppButton(
            label: 'Hide & Pass',
            icon: Icons.visibility_off_outlined,
            variant: isSpy ? AppButtonVariant.danger : AppButtonVariant.primary,
            onPressed: onHideAndPass,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double dashWidth = 6;
        const double gap = 5;
        final int count =
            (constraints.maxWidth / (dashWidth + gap)).floor();
        return Row(
          children: List.generate(
            count,
            (_) => Container(
              width: dashWidth,
              height: 1,
              margin: const EdgeInsets.only(right: gap),
              color: color,
            ),
          ),
        );
      },
    );
  }
}
