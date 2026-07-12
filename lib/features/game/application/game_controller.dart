import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/haptics_service.dart';
import '../data/locations_data.dart';
import '../data/question_prompts.dart';
import '../domain/models/game_phase.dart';
import '../domain/models/game_settings.dart';
import '../domain/models/round_result.dart';
import '../domain/services/game_engine.dart';
import 'game_providers.dart';
import 'game_state.dart';

/// Orchestrates the round lifecycle: reveal flow, timer, questioner turns,
/// voting, spy guess and results. All rule decisions delegate to [GameEngine].
class GameController extends Notifier<GameState> {
  final Random _random = Random();
  late final GameEngine _engine = GameEngine(random: _random);
  Timer? _timer;

  @override
  GameState build() {
    ref.onDispose(_cancelTimer);
    return const GameState();
  }

  bool get _haptics => state.settings.hapticsEnabled;

  // ---------------------------------------------------------------- rounds

  /// Validates and starts a brand-new round. Returns an error message when
  /// setup is invalid, or null on success.
  String? startNewGame({
    required List<String> playerNames,
    required GameSettings settings,
  }) {
    final String? error = GameEngine.validatePlayerNames(playerNames);
    if (error != null) {
      return error;
    }
    _beginRound(playerNames: playerNames, settings: settings);
    return null;
  }

  /// Rematch with the same players and settings; avoids repeating the
  /// previous location when alternatives exist.
  void playAgain() {
    final List<String> names =
        state.players.map((p) => p.name).toList(growable: false);
    _beginRound(playerNames: names, settings: state.settings);
  }

  void _beginRound({
    required List<String> playerNames,
    required GameSettings settings,
  }) {
    _cancelTimer();
    final RoundSetup setup = _engine.createRound(
      playerNames: playerNames,
      locations: locationPackById(settings.locationPackId).locations,
      avoidLocationId: state.lastLocationId,
    );
    state = GameState(
      phase: GamePhase.revealingRoles,
      players: setup.players,
      location: setup.location,
      settings: settings,
      totalSeconds: settings.roundSeconds,
      remainingSeconds: settings.roundSeconds,
      questionerIndex: settings.randomizeFirstQuestioner
          ? _random.nextInt(setup.players.length)
          : 0,
      promptIndex: _random.nextInt(questionPrompts.length),
      lastLocationId: setup.location.id,
    );
  }

  /// Ends any active game and returns to the idle state (used by
  /// "End Mission" and "Back to Home").
  void abandonGame() {
    _cancelTimer();
    state = GameState(lastLocationId: state.lastLocationId);
  }

  // ---------------------------------------------------------- role reveal

  void onRoleRevealed() {
    if (_haptics) {
      HapticsService.medium();
    }
  }

  /// Called when the current player taps "Hide & Pass".
  void advanceReveal() {
    if (state.revealIndex + 1 < state.players.length) {
      state = state.copyWith(revealIndex: state.revealIndex + 1);
    } else {
      state = state.copyWith(phase: GamePhase.briefingComplete);
    }
  }

  // ---------------------------------------------------------------- timer

  void startMission() {
    if (state.phase != GamePhase.briefingComplete) {
      return;
    }
    state = state.copyWith(phase: GamePhase.playing);
    _startTimer();
  }

  void _startTimer() {
    _cancelTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _tick() {
    if (state.phase != GamePhase.playing) {
      return;
    }
    final int remaining = state.remainingSeconds - 1;
    state = state.copyWith(remainingSeconds: remaining < 0 ? 0 : remaining);

    if (_haptics &&
        (remaining == AppConstants.timerWarningSeconds ||
            remaining == AppConstants.timerDangerSeconds)) {
      HapticsService.heavy();
    }
    if (remaining <= 0) {
      _endRound(RoundEndReason.timeExpired);
    }
  }

  void pauseMission() {
    if (state.phase != GamePhase.playing) {
      return;
    }
    _cancelTimer();
    state = state.copyWith(phase: GamePhase.paused);
  }

  void resumeMission() {
    if (state.phase != GamePhase.paused) {
      return;
    }
    state = state.copyWith(phase: GamePhase.playing);
    _startTimer();
  }

  // ------------------------------------------------------------- gameplay

  void nextQuestioner() {
    if (state.players.isEmpty) {
      return;
    }
    if (_haptics) {
      HapticsService.light();
    }
    state = state.copyWith(
      questionerIndex: (state.questionerIndex + 1) % state.players.length,
    );
  }

  void refreshPrompt() {
    if (questionPrompts.length < 2) {
      return;
    }
    int next = state.promptIndex;
    while (next == state.promptIndex) {
      next = _random.nextInt(questionPrompts.length);
    }
    state = state.copyWith(promptIndex: next);
  }

  // --------------------------------------------------------------- voting

  void startVote() {
    if (state.phase != GamePhase.playing && state.phase != GamePhase.paused) {
      return;
    }
    _cancelTimer();
    state = state.copyWith(
      phase: GamePhase.voting,
      voterIndex: 0,
      votes: const {},
      voteTied: false,
    );
  }

  /// Records the current voter's choice and advances to the next voter or
  /// resolves the vote.
  void submitVote(int suspectIndex) {
    if (state.phase != GamePhase.voting || state.voteTied) {
      return;
    }
    if (_haptics) {
      HapticsService.medium();
    }
    final Map<int, int> votes = Map.of(state.votes)
      ..[state.voterIndex] = suspectIndex;

    if (state.voterIndex + 1 < state.players.length) {
      state = state.copyWith(votes: votes, voterIndex: state.voterIndex + 1);
      return;
    }

    final VoteTally tally = GameEngine.tallyVotes(votes);
    if (tally.isTie) {
      // Keep vote details secret: clear ballots before announcing the tie.
      state = state.copyWith(votes: const {}, voteTied: true);
      return;
    }
    final int accused = tally.accusedIndex!;
    _endRound(
      GameEngine.resolveVote(players: state.players, accusedIndex: accused),
      accusedName: state.players[accused].name,
    );
  }

  /// Dismisses the "no consensus" announcement and resumes the mission with
  /// the remaining time.
  void continueAfterTiedVote() {
    if (state.phase != GamePhase.voting || !state.voteTied) {
      return;
    }
    state = state.copyWith(phase: GamePhase.playing, voteTied: false);
    _startTimer();
  }

  // ------------------------------------------------------------ spy guess

  void startSpyGuess() {
    if (state.phase != GamePhase.playing && state.phase != GamePhase.paused) {
      return;
    }
    _cancelTimer();
    state = state.copyWith(phase: GamePhase.spyGuessing);
  }

  /// Backs out of the guess screen (accidental tap) and resumes play.
  void cancelSpyGuess() {
    if (state.phase != GamePhase.spyGuessing) {
      return;
    }
    state = state.copyWith(phase: GamePhase.playing);
    _startTimer();
  }

  void submitSpyGuess(String guessedLocationId) {
    if (state.phase != GamePhase.spyGuessing || state.location == null) {
      return;
    }
    _endRound(GameEngine.resolveSpyGuess(
      guessedLocationId: guessedLocationId,
      actualLocationId: state.location!.id,
    ));
  }

  // --------------------------------------------------------------- result

  void _endRound(RoundEndReason reason, {String? accusedName}) {
    _cancelTimer();
    final RoundResult result = GameEngine.buildResult(
      reason: reason,
      location: state.location!,
      players: state.players,
      accusedName: accusedName,
    );
    if (_haptics) {
      HapticsService.heavy();
    }
    ref.read(sessionScoresProvider.notifier).applyRound(result.scoreDeltas);
    state = state.copyWith(phase: GamePhase.result, result: () => result);
  }
}
