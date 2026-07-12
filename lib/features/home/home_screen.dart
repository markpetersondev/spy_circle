import 'package:flutter/material.dart';

import '../../app/router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/entrance.dart';
import '../../core/widgets/logo_mark.dart';
import '../../core/widgets/radar_background.dart';
import '../../theme/app_colors.dart';

/// Main entry screen: brand, primary CTA and tertiary navigation.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const RadarBackground(opacity: 0.55),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  const Entrance(child: LogoMark(size: 108)),
                  const SizedBox(height: 28),
                  Entrance(
                    delayMs: 80,
                    child: Text(
                      AppConstants.appName,
                      style: textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Entrance(
                    delayMs: 140,
                    child: Text(
                      AppConstants.tagline,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                  Entrance(
                    delayMs: 200,
                    child: AppButton(
                      label: 'Start a Circle',
                      icon: Icons.play_arrow_rounded,
                      pulse: true,
                      onPressed: () => Navigator.of(context)
                          .pushNamed(AppRoutes.createCircle),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Entrance(
                    delayMs: 260,
                    child: AppButton(
                      label: 'How to Play',
                      variant: AppButtonVariant.secondary,
                      icon: Icons.menu_book_rounded,
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.howToPlay),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Entrance(
                    delayMs: 320,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _TertiaryAction(
                          label: 'Session Scores',
                          icon: Icons.emoji_events_outlined,
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.scores),
                        ),
                        Container(
                          width: 1,
                          height: 20,
                          color: AppColors.border,
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        _TertiaryAction(
                          label: 'Settings',
                          icon: Icons.settings_outlined,
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.settings),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Entrance(
                    delayMs: 380,
                    child: Text(
                      'Local party game  •  '
                      '${AppConstants.minPlayers}–${AppConstants.maxPlayers} players'
                      '  •  No internet required',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TertiaryAction extends StatelessWidget {
  const _TertiaryAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: AppColors.textSecondary),
      label: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}
