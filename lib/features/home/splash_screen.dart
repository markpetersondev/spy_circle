import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../app/router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/logo_mark.dart';
import '../../core/widgets/radar_background.dart';
import '../../theme/app_colors.dart';

/// Brief branded launch screen that transitions to Home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(AppConstants.splashDuration, () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const RadarBackground(opacity: 0.7),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LogoMark(size: 120)
                    .animate(
                        onPlay: (controller) => controller.repeat(reverse: true))
                    .scaleXY(
                      begin: 1.0,
                      end: 1.05,
                      duration: 1400.ms,
                      curve: Curves.easeInOut,
                    )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .scaleXY(begin: 0.85, end: 1.0, duration: 600.ms),
                const SizedBox(height: 32),
                Text(
                  AppConstants.appName,
                  style: textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                  ),
                ).animate(delay: 250.ms).fadeIn(duration: 500.ms),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    AppConstants.tagline,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ).animate(delay: 450.ms).fadeIn(duration: 500.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
