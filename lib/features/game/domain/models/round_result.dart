import 'package:flutter/foundation.dart';

import 'game_location.dart';
import 'player.dart';

enum RoundOutcome { circleWins, spyEscapes }

enum RoundEndReason {
  spyExposed,
  wrongAccusation,
  spyGuessedCorrectly,
  spyGuessedWrong,
  timeExpired,
}

extension RoundEndReasonX on RoundEndReason {
  RoundOutcome get outcome => switch (this) {
        RoundEndReason.spyExposed ||
        RoundEndReason.spyGuessedWrong =>
          RoundOutcome.circleWins,
        RoundEndReason.wrongAccusation ||
        RoundEndReason.spyGuessedCorrectly ||
        RoundEndReason.timeExpired =>
          RoundOutcome.spyEscapes,
      };

  String get description => switch (this) {
        RoundEndReason.spyExposed => 'The Spy was exposed.',
        RoundEndReason.wrongAccusation => 'The wrong player was accused.',
        RoundEndReason.spyGuessedCorrectly =>
          'The Spy correctly identified the location.',
        RoundEndReason.spyGuessedWrong => 'The Spy guessed incorrectly.',
        RoundEndReason.timeExpired => 'Time expired.',
      };
}

/// Immutable summary of a finished round, shown on the result screen.
@immutable
class RoundResult {
  const RoundResult({
    required this.reason,
    required this.location,
    required this.players,
    required this.scoreDeltas,
    this.accusedName,
  });

  final RoundEndReason reason;
  final GameLocation location;
  final List<Player> players;

  /// Points earned this round, keyed by player name.
  final Map<String, int> scoreDeltas;

  /// Set when the round ended through a vote.
  final String? accusedName;

  RoundOutcome get outcome => reason.outcome;

  String get spyName => players.firstWhere((p) => p.isSpy).name;

  List<Player> get nonSpyPlayers =>
      players.where((p) => !p.isSpy).toList(growable: false);
}
