import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_button.dart';
import '../../theme/app_colors.dart';
import '../game/application/game_providers.dart';
import '../game/data/locations_data.dart';
import '../game/domain/models/game_location.dart';

/// The Spy's all-or-nothing move: pick the secret location from the pack.
class SpyGuessView extends ConsumerStatefulWidget {
  const SpyGuessView({super.key});

  @override
  ConsumerState<SpyGuessView> createState() => _SpyGuessViewState();
}

class _SpyGuessViewState extends ConsumerState<SpyGuessView> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final String packId =
        ref.watch(gameControllerProvider.select((s) => s.settings.locationPackId));
    final List<GameLocation> locations = locationPackById(packId).locations;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Text(
            'SPY GUESS',
            textAlign: TextAlign.center,
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.danger,
              letterSpacing: 3,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Name the secret location',
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'One shot. Guess right and you steal the round.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall
                ?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.4,
              ),
              itemCount: locations.length,
              itemBuilder: (context, index) {
                final GameLocation location = locations[index];
                final bool selected = location.id == _selectedId;
                return Semantics(
                  button: true,
                  selected: selected,
                  label: 'Guess ${location.locationName}',
                  child: InkWell(
                    onTap: () => setState(() => _selectedId = location.id),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.danger.withValues(alpha: 0.16)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                              selected ? AppColors.danger : AppColors.border,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        location.locationName,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Lock In Guess',
            icon: Icons.gps_fixed_rounded,
            variant: AppButtonVariant.danger,
            onPressed: _selectedId == null
                ? null
                : () => ref
                    .read(gameControllerProvider.notifier)
                    .submitSpyGuess(_selectedId!),
          ),
          const SizedBox(height: 10),
          AppButton(
            label: 'Abort — Return to Mission',
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                ref.read(gameControllerProvider.notifier).cancelSpyGuess(),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}
