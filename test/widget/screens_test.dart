import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spy_circle/app/router.dart';
import 'package:spy_circle/core/widgets/hold_to_reveal_button.dart';
import 'package:spy_circle/core/widgets/timer_ring.dart';
import 'package:spy_circle/features/game/application/game_controller.dart';
import 'package:spy_circle/features/game/application/game_providers.dart';
import 'package:spy_circle/features/game/application/game_state.dart';
import 'package:spy_circle/features/game/domain/models/game_phase.dart';
import 'package:spy_circle/features/game/domain/models/game_settings.dart';

import 'test_harness.dart';

const List<String> names = ['Nova', 'Cipher', 'Echo'];

/// Drives the controller from a fresh game to an active mission.
GameController startMission(ProviderContainer container) {
  final GameController controller =
      container.read(gameControllerProvider.notifier);
  controller.startNewGame(
    playerNames: names,
    settings: const GameSettings(),
  );
  for (int i = 0; i < names.length; i++) {
    controller.advanceReveal();
  }
  controller.startMission();
  return controller;
}

void main() {
  group('Home screen', () {
    testWidgets('shows the primary CTA and navigates to Create Circle',
        (tester) async {
      final ProviderContainer container = await createContainer();
      await pumpAppShell(tester, container);

      expect(find.text('Start a Circle'), findsOneWidget);
      expect(find.text('How to Play'), findsOneWidget);

      await tester.tap(find.text('Start a Circle'));
      await pumpFrames(tester);

      expect(find.text('CREATE CIRCLE'), findsOneWidget);
    });
  });

  group('Create Circle validation', () {
    testWidgets('starts with the minimum three fields and no remove action',
        (tester) async {
      final ProviderContainer container = await createContainer();
      await pumpAppShell(tester, container,
          initialRoute: AppRoutes.createCircle);

      expect(find.byType(TextField), findsNWidgets(3));
      expect(find.byTooltip('Remove player'), findsNothing);
      await pumpFrames(tester);
    });

    testWidgets('rejects empty names inline', (tester) async {
      final ProviderContainer container = await createContainer();
      await pumpAppShell(tester, container,
          initialRoute: AppRoutes.createCircle);

      await tester.tap(find.text('Begin Briefing'));
      await pumpFrames(tester);

      expect(find.text('Name required'), findsNWidgets(3));
      expect(container.read(gameControllerProvider).phase, GamePhase.idle);
    });

    testWidgets('rejects duplicate names inline', (tester) async {
      final ProviderContainer container = await createContainer();
      await pumpAppShell(tester, container,
          initialRoute: AppRoutes.createCircle);

      await tester.enterText(find.byType(TextField).at(0), 'Nova');
      await tester.enterText(find.byType(TextField).at(1), 'nova');
      await tester.enterText(find.byType(TextField).at(2), 'Echo');
      await tester.tap(find.text('Begin Briefing'));
      await pumpFrames(tester);

      expect(find.text('Duplicate name'), findsOneWidget);
      expect(container.read(gameControllerProvider).phase, GamePhase.idle);
    });

    testWidgets('valid names start the role reveal flow', (tester) async {
      final ProviderContainer container = await createContainer();
      await pumpAppShell(tester, container,
          initialRoute: AppRoutes.createCircle);

      for (int i = 0; i < names.length; i++) {
        await tester.enterText(find.byType(TextField).at(i), names[i]);
      }
      await tester.tap(find.text('Begin Briefing'));
      await pumpFrames(tester);

      expect(container.read(gameControllerProvider).phase,
          GamePhase.revealingRoles);
      expect(find.text('Pass the phone to'), findsOneWidget);
    });
  });

  group('Timer display', () {
    testWidgets('renders remaining time as MM:SS', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(
            body: TimerRing(
              remainingSeconds: 480,
              totalSeconds: 480,
              durationLabel: '8 MIN ROUND',
            ),
          ),
        ),
      );
      expect(find.text('08:00'), findsOneWidget);
      expect(find.text('8 MIN ROUND'), findsOneWidget);
    });
  });

  group('Role reveal privacy', () {
    testWidgets('masks the dossier until held, and never leaks the location',
        (tester) async {
      final ProviderContainer container = await createContainer();
      container.read(gameControllerProvider.notifier).startNewGame(
            playerNames: names,
            settings: const GameSettings(),
          );
      await pumpAppShell(tester, container, initialRoute: AppRoutes.game);
      await pumpFrames(tester);

      final GameState state = container.read(gameControllerProvider);
      final String firstPlayer = state.players.first.name;
      final String locationName = state.location!.locationName;

      expect(find.text('Pass the phone to'), findsOneWidget);
      expect(find.text(firstPlayer), findsOneWidget);
      expect(find.text('CLASSIFIED DOSSIER'), findsNothing);
      expect(find.text(locationName), findsNothing);

      // Press and hold for the full reveal duration. Stepped pumps let the
      // hold AnimationController tick from zero through completion.
      final TestGesture gesture =
          await tester.press(find.byType(HoldToRevealButton));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pump();
      await gesture.up();
      await pumpFrames(tester);

      expect(find.text('CLASSIFIED DOSSIER'), findsOneWidget);
      if (state.players.first.isSpy) {
        expect(find.text('YOU ARE THE SPY'), findsOneWidget);
        expect(find.text(locationName), findsNothing);
      } else {
        expect(find.text(locationName), findsOneWidget);
      }

      // Hide & Pass returns to a privacy mask for the next player.
      await tester.tap(find.text('Hide & Pass'));
      await pumpFrames(tester);
      expect(find.text('Pass the phone to'), findsOneWidget);
      expect(find.text('CLASSIFIED DOSSIER'), findsNothing);
    });
  });

  group('Voting flow', () {
    testWidgets('ballot excludes the current voter', (tester) async {
      final ProviderContainer container = await createContainer();
      final GameController controller = startMission(container);
      controller.startVote();

      await pumpAppShell(tester, container, initialRoute: AppRoutes.game);
      await pumpFrames(tester);

      // Voter 0 is the first player in order.
      expect(find.text('Pass the phone to'), findsOneWidget);
      expect(find.text('Nova'), findsOneWidget);

      await tester.tap(find.text('Reveal Voting Screen'));
      await pumpFrames(tester);

      // Suspect tiles show plain names; the voter must not be listed.
      expect(find.text('Nova'), findsNothing);
      expect(find.text('Cipher'), findsOneWidget);
      expect(find.text('Echo'), findsOneWidget);

      // Confirm requires a selection first.
      await tester.tap(find.text('Confirm Vote'));
      await pumpFrames(tester);
      expect(container.read(gameControllerProvider).voterIndex, 0);

      await tester.tap(find.text('Cipher'));
      await pumpFrames(tester);
      await tester.tap(find.text('Confirm Vote'));
      await pumpFrames(tester);

      expect(container.read(gameControllerProvider).voterIndex, 1);
      expect(find.text('Pass the phone to'), findsOneWidget);
    });
  });

  group('Result screen', () {
    testWidgets('reveals the secret location and spy identity',
        (tester) async {
      final ProviderContainer container = await createContainer();
      final GameController controller = startMission(container);

      final GameState playing = container.read(gameControllerProvider);
      final String actualId = playing.location!.id;
      // Pick any wrong location so the Circle wins.
      controller.startSpyGuess();
      controller.submitSpyGuess(actualId == 'grand_casino'
          ? 'royal_palace'
          : 'grand_casino');

      await pumpAppShell(tester, container, initialRoute: AppRoutes.game);
      await pumpFrames(tester);

      final GameState state = container.read(gameControllerProvider);
      expect(state.phase, GamePhase.result);
      expect(find.text('CIRCLE WINS'), findsOneWidget);
      expect(find.text(state.result!.location.locationName), findsOneWidget);
      expect(find.text('The Spy guessed incorrectly.'), findsOneWidget);

      // Scores were applied and persisted for the session.
      expect(container.read(sessionScoresProvider).roundsPlayed, 1);
      final int totalPoints = container
          .read(sessionScoresProvider)
          .scores
          .values
          .fold(0, (a, b) => a + b);
      expect(totalPoints, names.length - 1);
    });
  });
}
