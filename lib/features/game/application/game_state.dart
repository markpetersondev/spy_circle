import 'package:flutter/foundation.dart';

import '../domain/models/game_location.dart';
import '../domain/models/game_phase.dart';
import '../domain/models/game_settings.dart';
import '../domain/models/player.dart';
import '../domain/models/round_result.dart';

/// Immutable snapshot of the entire game flow. Every screen renders from
/// this single source of truth.
@immutable
class GameState {
  const GameState({
    this.phase = GamePhase.idle,
    this.players = const [],
    this.location,
    this.settings = const GameSettings(),
    this.revealIndex = 0,
    this.totalSeconds = 0,
    this.remainingSeconds = 0,
    this.questionerIndex = 0,
    this.promptIndex = 0,
    this.voterIndex = 0,
    this.votes = const {},
    this.voteTied = false,
    this.result,
    this.lastLocationId,
  });

  final GamePhase phase;
  final List<Player> players;
  final GameLocation? location;

  /// Settings snapshot taken when the round started.
  final GameSettings settings;

  /// Index of the player currently seeing (or about to see) their dossier.
  final int revealIndex;

  final int totalSeconds;
  final int remainingSeconds;

  final int questionerIndex;
  final int promptIndex;

  /// Index of the player currently voting.
  final int voterIndex;

  /// Votes cast so far: voter index -> suspected player index.
  final Map<int, int> votes;

  /// True while the "no consensus" announcement is showing after a tied vote.
  final bool voteTied;

  final RoundResult? result;

  /// Location used in the previous round, so rematches avoid repeating it.
  final String? lastLocationId;

  bool get hasActiveGame =>
      phase != GamePhase.idle &&
      phase != GamePhase.setup &&
      phase != GamePhase.result;

  GameState copyWith({
    GamePhase? phase,
    List<Player>? players,
    GameLocation? Function()? location,
    GameSettings? settings,
    int? revealIndex,
    int? totalSeconds,
    int? remainingSeconds,
    int? questionerIndex,
    int? promptIndex,
    int? voterIndex,
    Map<int, int>? votes,
    bool? voteTied,
    RoundResult? Function()? result,
    String? lastLocationId,
  }) {
    return GameState(
      phase: phase ?? this.phase,
      players: players ?? this.players,
      location: location != null ? location() : this.location,
      settings: settings ?? this.settings,
      revealIndex: revealIndex ?? this.revealIndex,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      questionerIndex: questionerIndex ?? this.questionerIndex,
      promptIndex: promptIndex ?? this.promptIndex,
      voterIndex: voterIndex ?? this.voterIndex,
      votes: votes ?? this.votes,
      voteTied: voteTied ?? this.voteTied,
      result: result != null ? result() : this.result,
      lastLocationId: lastLocationId ?? this.lastLocationId,
    );
  }
}
