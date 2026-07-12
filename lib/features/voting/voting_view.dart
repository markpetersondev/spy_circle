import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/entrance.dart';
import '../../core/widgets/player_avatar.dart';
import '../../core/widgets/privacy_mask.dart';
import '../../theme/app_colors.dart';
import '../game/application/game_providers.dart';
import '../game/application/game_state.dart';

/// Discreet pass-the-phone voting: privacy mask, then a secret ballot for
/// each player, then either the result or a "no consensus" announcement.
class VotingView extends ConsumerWidget {
  const VotingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GameState state = ref.watch(gameControllerProvider);
    if (state.players.isEmpty) {
      return const SizedBox.shrink();
    }

    if (state.voteTied) {
      return const _TieAnnouncement();
    }

    // Key resets the ballot sub-state (mask + selection) per voter.
    return _VoterStep(
      key: ValueKey(state.voterIndex),
      voterIndex: state.voterIndex,
      playerNames:
          state.players.map((p) => p.name).toList(growable: false),
      stepLabel: 'VOTE ${state.voterIndex + 1} OF ${state.players.length}',
      onConfirm: (suspectIndex) =>
          ref.read(gameControllerProvider.notifier).submitVote(suspectIndex),
    );
  }
}

class _VoterStep extends StatefulWidget {
  const _VoterStep({
    super.key,
    required this.voterIndex,
    required this.playerNames,
    required this.stepLabel,
    required this.onConfirm,
  });

  final int voterIndex;
  final List<String> playerNames;
  final String stepLabel;
  final ValueChanged<int> onConfirm;

  @override
  State<_VoterStep> createState() => _VoterStepState();
}

class _VoterStepState extends State<_VoterStep> {
  bool _ballotVisible = false;
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final String voterName = widget.playerNames[widget.voterIndex];

    if (!_ballotVisible) {
      return PrivacyMask(
        playerName: voterName,
        stepLabel: widget.stepLabel,
        supportingText: 'Select the player you believe is the Spy.',
        action: AppButton(
          label: 'Reveal Voting Screen',
          icon: Icons.how_to_vote_outlined,
          onPressed: () => setState(() => _ballotVisible = true),
        ),
      );
    }

    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Text(
            'SECRET BALLOT',
            textAlign: TextAlign.center,
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.danger,
              letterSpacing: 3,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$voterName, who is the Spy?',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              itemCount: widget.playerNames.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                // A player cannot vote for themselves.
                if (index == widget.voterIndex) {
                  return const SizedBox.shrink();
                }
                final bool selected = index == _selectedIndex;
                return _SuspectTile(
                  name: widget.playerNames[index],
                  selected: selected,
                  onTap: () => setState(() => _selectedIndex = index),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Confirm Vote',
            icon: Icons.check_rounded,
            onPressed: _selectedIndex == null
                ? null
                : () => widget.onConfirm(_selectedIndex!),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _SuspectTile extends StatelessWidget {
  const _SuspectTile({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Suspect $name',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.danger.withValues(alpha: 0.14)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.danger : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              PlayerAvatar(name: name, size: 40),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: selected ? AppColors.danger : AppColors.textSecondary,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TieAnnouncement extends ConsumerWidget {
  const _TieAnnouncement();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.balance_rounded, size: 64, color: AppColors.gold)
              .animate()
              .scaleXY(begin: 0.7, end: 1.0, duration: 400.ms,
                  curve: Curves.easeOutBack)
              .fadeIn(),
          const SizedBox(height: 24),
          Entrance(
            delayMs: 120,
            child: Text(
              'No consensus.',
              textAlign: TextAlign.center,
              style: textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 10),
          Entrance(
            delayMs: 200,
            child: Text(
              'The mission continues. Keep questioning — the Spy is still '
              'among you.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 40),
          Entrance(
            delayMs: 280,
            child: AppButton(
              label: 'Resume Mission',
              icon: Icons.play_arrow_rounded,
              onPressed: () => ref
                  .read(gameControllerProvider.notifier)
                  .continueAfterTiedVote(),
            ),
          ),
        ],
      ),
    );
  }
}
