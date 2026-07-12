import 'dart:math';

import '../../../../core/constants/app_constants.dart';
import '../models/game_location.dart';
import '../models/player.dart';
import '../models/round_result.dart';

/// The setup produced for a new round: the secret location and the player
/// list with exactly one Spy and unique roles for everyone else.
class RoundSetup {
  const RoundSetup({required this.location, required this.players});

  final GameLocation location;
  final List<Player> players;
}

/// Result of counting votes: either a single accused player or a tie.
class VoteTally {
  const VoteTally.accused(int this.accusedIndex);
  const VoteTally.tie() : accusedIndex = null;

  /// Index of the accused player, or null when the top vote count is tied.
  final int? accusedIndex;

  bool get isTie => accusedIndex == null;
}

/// Pure game logic: validation, round creation, votes and scoring.
/// Holds no state beyond an injectable [Random], so it is fully testable.
class GameEngine {
  GameEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const int pointsCirclePerPlayer = 1;
  static const int pointsSpyCorrectGuess = 3;
  static const int pointsSpySurvives = 2;

  /// Validates a list of raw player names. Returns null when valid,
  /// otherwise a user-facing error message.
  static String? validatePlayerNames(List<String> rawNames) {
    final List<String> names =
        rawNames.map((n) => n.trim()).toList(growable: false);

    if (names.any((n) => n.isEmpty)) {
      return 'Every agent needs a name.';
    }
    if (names.length < AppConstants.minPlayers) {
      return 'You need at least ${AppConstants.minPlayers} players.';
    }
    if (names.length > AppConstants.maxPlayers) {
      return 'A circle holds at most ${AppConstants.maxPlayers} players.';
    }
    final Set<String> unique =
        names.map((n) => n.toLowerCase()).toSet();
    if (unique.length != names.length) {
      return 'Each player name must be unique.';
    }
    return null;
  }

  /// Builds a new round: picks a location (avoiding [avoidLocationId] when
  /// alternatives exist), selects one Spy and deals unique roles.
  ///
  /// Throws [ArgumentError] for invalid player lists — callers should
  /// validate with [validatePlayerNames] first.
  RoundSetup createRound({
    required List<String> playerNames,
    required List<GameLocation> locations,
    String? avoidLocationId,
  }) {
    final String? validationError = validatePlayerNames(playerNames);
    if (validationError != null) {
      throw ArgumentError(validationError);
    }
    if (locations.isEmpty) {
      throw ArgumentError('The location pack is empty.');
    }

    final List<GameLocation> candidates = locations.length > 1
        ? locations.where((l) => l.id != avoidLocationId).toList()
        : locations;
    final GameLocation location =
        candidates[_random.nextInt(candidates.length)];

    final List<String> names =
        playerNames.map((n) => n.trim()).toList(growable: false);
    final int spyIndex = _random.nextInt(names.length);

    final List<String> shuffledRoles = List.of(location.roles)
      ..shuffle(_random);

    int roleCursor = 0;
    final List<Player> players = List.generate(names.length, (i) {
      if (i == spyIndex) {
        return Player(name: names[i], isSpy: true);
      }
      return Player(name: names[i], role: shuffledRoles[roleCursor++]);
    });

    return RoundSetup(location: location, players: players);
  }

  /// Counts votes (voter index -> suspect index). Returns the single most
  /// voted player, or a tie when the highest count is shared.
  static VoteTally tallyVotes(Map<int, int> votes) {
    if (votes.isEmpty) {
      return const VoteTally.tie();
    }
    final Map<int, int> counts = {};
    for (final int suspect in votes.values) {
      counts[suspect] = (counts[suspect] ?? 0) + 1;
    }
    final int highest = counts.values.reduce(max);
    final List<int> leaders = counts.entries
        .where((e) => e.value == highest)
        .map((e) => e.key)
        .toList(growable: false);
    return leaders.length == 1
        ? VoteTally.accused(leaders.single)
        : const VoteTally.tie();
  }

  /// Determines how a completed vote ends the round.
  static RoundEndReason resolveVote({
    required List<Player> players,
    required int accusedIndex,
  }) {
    return players[accusedIndex].isSpy
        ? RoundEndReason.spyExposed
        : RoundEndReason.wrongAccusation;
  }

  /// Determines how the Spy's location guess ends the round.
  static RoundEndReason resolveSpyGuess({
    required String guessedLocationId,
    required String actualLocationId,
  }) {
    return guessedLocationId == actualLocationId
        ? RoundEndReason.spyGuessedCorrectly
        : RoundEndReason.spyGuessedWrong;
  }

  /// Points earned by each player for a round that ended for [reason].
  static Map<String, int> calculateScoreDeltas({
    required List<Player> players,
    required RoundEndReason reason,
  }) {
    final Map<String, int> deltas = {};
    for (final Player player in players) {
      deltas[player.name] = switch (reason) {
        RoundEndReason.spyExposed ||
        RoundEndReason.spyGuessedWrong =>
          player.isSpy ? 0 : pointsCirclePerPlayer,
        RoundEndReason.spyGuessedCorrectly =>
          player.isSpy ? pointsSpyCorrectGuess : 0,
        RoundEndReason.wrongAccusation ||
        RoundEndReason.timeExpired =>
          player.isSpy ? pointsSpySurvives : 0,
      };
    }
    return deltas;
  }

  /// Builds the full result summary for a finished round.
  static RoundResult buildResult({
    required RoundEndReason reason,
    required GameLocation location,
    required List<Player> players,
    String? accusedName,
  }) {
    return RoundResult(
      reason: reason,
      location: location,
      players: players,
      accusedName: accusedName,
      scoreDeltas: calculateScoreDeltas(players: players, reason: reason),
    );
  }
}
