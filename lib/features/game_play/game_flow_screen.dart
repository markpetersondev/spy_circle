import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../game/application/game_providers.dart';
import '../game/domain/models/game_phase.dart';
import '../game_result/result_view.dart';
import '../role_reveal/briefing_complete_view.dart';
import '../role_reveal/role_reveal_view.dart';
import '../spy_guess/spy_guess_view.dart';
import '../voting/voting_view.dart';
import 'game_play_view.dart';

/// Hosts the entire in-game flow, rendering the view for the current phase.
///
/// Back navigation is blocked while a game is active (a confirmation dialog
/// guards abandoning), and the timer auto-pauses if the app goes background.
class GameFlowScreen extends ConsumerStatefulWidget {
  const GameFlowScreen({super.key});

  @override
  ConsumerState<GameFlowScreen> createState() => _GameFlowScreenState();
}

class _GameFlowScreenState extends ConsumerState<GameFlowScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Never leave the timer running while the app is backgrounded.
    if (state == AppLifecycleState.paused) {
      ref.read(gameControllerProvider.notifier).pauseMission();
    }
  }

  Future<void> _handleBackAttempt() async {
    final GamePhase phase = ref.read(gameControllerProvider).phase;
    final NavigatorState navigator = Navigator.of(context);

    if (phase == GamePhase.idle) {
      navigator.popUntil((route) => route.settings.name == AppRoutes.home);
      return;
    }
    if (phase == GamePhase.result) {
      // The round is over; leaving is safe.
      ref.read(gameControllerProvider.notifier).abandonGame();
      navigator.popUntil((route) => route.settings.name == AppRoutes.home);
      return;
    }
    final bool abandon = await showConfirmDialog(
      context,
      title: 'Abandon Mission?',
      message: 'The current round will end and no points will be awarded.',
      confirmLabel: 'End Mission',
      cancelLabel: 'Keep Playing',
      destructive: true,
    );
    if (abandon && mounted) {
      ref.read(gameControllerProvider.notifier).abandonGame();
      navigator.popUntil((route) => route.settings.name == AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final GamePhase phase =
        ref.watch(gameControllerProvider.select((s) => s.phase));

    final Widget body = switch (phase) {
      GamePhase.revealingRoles => const RoleRevealView(),
      GamePhase.briefingComplete => const BriefingCompleteView(),
      GamePhase.playing || GamePhase.paused => const GamePlayView(),
      GamePhase.voting => const VotingView(),
      GamePhase.spyGuessing => const SpyGuessView(),
      GamePhase.result => const ResultView(),
      GamePhase.idle || GamePhase.setup => const SizedBox.shrink(),
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBackAttempt();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOut,
            child: KeyedSubtree(key: ValueKey(phase), child: body),
          ),
        ),
      ),
    );
  }
}
