import 'package:flutter/material.dart';

import '../features/game_play/game_flow_screen.dart';
import '../features/game_setup/create_circle_screen.dart';
import '../features/home/home_screen.dart';
import '../features/home/splash_screen.dart';
import '../features/how_to_play/how_to_play_screen.dart';
import '../features/scores/scores_screen.dart';
import '../features/settings/settings_screen.dart';

abstract final class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String howToPlay = '/how-to-play';
  static const String createCircle = '/create-circle';
  static const String game = '/game';
  static const String scores = '/scores';
  static const String settings = '/settings';
}

Route<dynamic> onGenerateRoute(RouteSettings settings) {
  final Widget screen = switch (settings.name) {
    AppRoutes.splash => const SplashScreen(),
    AppRoutes.home => const HomeScreen(),
    AppRoutes.howToPlay => const HowToPlayScreen(),
    AppRoutes.createCircle => const CreateCircleScreen(),
    AppRoutes.game => const GameFlowScreen(),
    AppRoutes.scores => const ScoresScreen(),
    AppRoutes.settings => const SettingsScreen(),
    _ => const HomeScreen(),
  };
  return PageRouteBuilder(
    settings: settings,
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, __, ___) => screen,
    transitionsBuilder: (_, animation, __, child) {
      final CurvedAnimation curved =
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
