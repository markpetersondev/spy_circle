import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/entrance.dart';
import '../../theme/app_colors.dart';
import '../game/application/game_providers.dart';
import '../game/domain/models/game_settings.dart';

/// App preferences: haptics, default round duration, and local data reset.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmResetAll(BuildContext context, WidgetRef ref) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Reset All Local Data?',
      message: 'Settings and session scores will be cleared. '
          'This cannot be undone.',
      confirmLabel: 'Reset Everything',
      destructive: true,
    );
    if (confirmed) {
      await ref.read(settingsProvider.notifier).resetAllLocalData();
      messenger.showSnackBar(
        const SnackBar(content: Text('All local data has been reset.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GameSettings settings = ref.watch(settingsProvider);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('SETTINGS')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Entrance(
              child: AppCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Haptics', style: textTheme.bodyLarge),
                  subtitle: Text(
                    'Vibration on reveals, votes and timer warnings.',
                    style: textTheme.bodySmall
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                  value: settings.hapticsEnabled,
                  onChanged: (value) => ref
                      .read(settingsProvider.notifier)
                      .setHapticsEnabled(value),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Entrance(
              delayMs: 80,
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Default round duration',
                        style: textTheme.bodyLarge),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        for (final int minutes
                            in AppConstants.roundDurationOptionsMinutes)
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: ChoiceChip(
                              label: Text('$minutes min'),
                              selected: minutes == settings.roundMinutes,
                              selectedColor:
                                  AppColors.primary.withValues(alpha: 0.25),
                              labelStyle: textTheme.bodyMedium?.copyWith(
                                color: minutes == settings.roundMinutes
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                              ),
                              side: BorderSide(
                                color: minutes == settings.roundMinutes
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                              onSelected: (_) => ref
                                  .read(settingsProvider.notifier)
                                  .setRoundMinutes(minutes),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Entrance(
              delayMs: 160,
              child: AppButton(
                label: 'Reset All Local Data',
                icon: Icons.delete_outline_rounded,
                variant: AppButtonVariant.dangerOutline,
                onPressed: () => _confirmResetAll(context, ref),
              ),
            ),
            const SizedBox(height: 32),
            Entrance(
              delayMs: 240,
              child: Column(
                children: [
                  Text(
                    '${AppConstants.appName}  •  v${AppConstants.appVersion}',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Spy Circle is an original local social-deduction game.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary.withValues(alpha: 0.8),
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
