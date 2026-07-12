import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:spy_circle/core/utils/time_format.dart';
import 'package:spy_circle/features/game/data/locations_data.dart';
import 'package:spy_circle/features/game/domain/models/game_location.dart';
import 'package:spy_circle/features/game/domain/models/player.dart';
import 'package:spy_circle/features/game/domain/models/round_result.dart';
import 'package:spy_circle/features/game/domain/services/game_engine.dart';

const List<String> threePlayers = ['Nova', 'Cipher', 'Echo'];
const List<String> eightPlayers = [
  'Nova', 'Cipher', 'Echo', 'Raven', 'Atlas', 'Viper', 'Luna', 'Orion',
];

List<Player> playersWithSpyAt(int spyIndex, List<String> names) {
  return [
    for (int i = 0; i < names.length; i++)
      Player(name: names[i], isSpy: i == spyIndex, role: i == spyIndex ? null : 'Role $i'),
  ];
}

void main() {
  group('player validation', () {
    test('accepts a valid list', () {
      expect(GameEngine.validatePlayerNames(threePlayers), isNull);
      expect(GameEngine.validatePlayerNames(eightPlayers), isNull);
    });

    test('rejects empty names', () {
      expect(GameEngine.validatePlayerNames(['Nova', ' ', 'Echo']), isNotNull);
    });

    test('rejects fewer than three players', () {
      expect(GameEngine.validatePlayerNames(['Nova', 'Echo']), isNotNull);
    });

    test('rejects more than eight players', () {
      expect(
        GameEngine.validatePlayerNames([...eightPlayers, 'Extra']),
        isNotNull,
      );
    });

    test('rejects duplicate names, case-insensitively', () {
      expect(
        GameEngine.validatePlayerNames(['Nova', 'nova', 'Echo']),
        isNotNull,
      );
    });

    test('trims whitespace before comparing', () {
      expect(
        GameEngine.validatePlayerNames(['Nova ', ' Nova', 'Echo']),
        isNotNull,
      );
    });
  });

  group('round creation', () {
    final List<GameLocation> pool = midnightMissionsPack.locations;

    test('assigns exactly one spy', () {
      for (int seed = 0; seed < 25; seed++) {
        final RoundSetup setup = GameEngine(random: Random(seed)).createRound(
          playerNames: eightPlayers,
          locations: pool,
        );
        expect(setup.players.where((p) => p.isSpy).length, 1);
      }
    });

    test('assigns unique roles to every non-spy', () {
      for (int seed = 0; seed < 25; seed++) {
        final RoundSetup setup = GameEngine(random: Random(seed)).createRound(
          playerNames: eightPlayers,
          locations: pool,
        );
        final List<String?> roles = setup.players
            .where((p) => !p.isSpy)
            .map((p) => p.role)
            .toList();
        expect(roles, everyElement(isNotNull));
        expect(roles.toSet().length, roles.length,
            reason: 'roles must not repeat in one game');
        for (final String? role in roles) {
          expect(setup.location.roles, contains(role));
        }
      }
    });

    test('deals player count minus one roles', () {
      final RoundSetup setup = GameEngine(random: Random(1)).createRound(
        playerNames: threePlayers,
        locations: pool,
      );
      expect(
        setup.players.where((p) => !p.isSpy).length,
        threePlayers.length - 1,
      );
      expect(setup.players.firstWhere((p) => p.isSpy).role, isNull);
    });

    test('avoids repeating the previous location when possible', () {
      final String avoidId = pool.first.id;
      for (int seed = 0; seed < 50; seed++) {
        final RoundSetup setup = GameEngine(random: Random(seed)).createRound(
          playerNames: threePlayers,
          locations: pool,
          avoidLocationId: avoidId,
        );
        expect(setup.location.id, isNot(avoidId));
      }
    });

    test('uses the only location when no alternative exists', () {
      final GameLocation only = pool.first;
      final RoundSetup setup = GameEngine(random: Random(3)).createRound(
        playerNames: threePlayers,
        locations: [only],
        avoidLocationId: only.id,
      );
      expect(setup.location.id, only.id);
    });

    test('throws for invalid player lists', () {
      expect(
        () => GameEngine(random: Random(0)).createRound(
          playerNames: ['Nova'],
          locations: pool,
        ),
        throwsArgumentError,
      );
    });

    test('every location in the pack offers at least seven roles', () {
      for (final GameLocation location in pool) {
        expect(location.roles.length, greaterThanOrEqualTo(7),
            reason: '${location.locationName} needs at least 7 roles');
        expect(location.roles.toSet().length, location.roles.length,
            reason: '${location.locationName} has duplicate roles');
      }
      expect(pool.length, 16);
    });
  });

  group('vote tallying', () {
    test('finds a clear majority', () {
      final VoteTally tally =
          GameEngine.tallyVotes({0: 2, 1: 2, 2: 0, 3: 2});
      expect(tally.isTie, isFalse);
      expect(tally.accusedIndex, 2);
    });

    test('reports a tie for the highest count', () {
      final VoteTally tally =
          GameEngine.tallyVotes({0: 1, 1: 0, 2: 3, 3: 2});
      expect(tally.isTie, isTrue);
      expect(tally.accusedIndex, isNull);
    });

    test('accusing the spy exposes them', () {
      final List<Player> players = playersWithSpyAt(1, threePlayers);
      expect(
        GameEngine.resolveVote(players: players, accusedIndex: 1),
        RoundEndReason.spyExposed,
      );
    });

    test('accusing an innocent player lets the spy win', () {
      final List<Player> players = playersWithSpyAt(1, threePlayers);
      expect(
        GameEngine.resolveVote(players: players, accusedIndex: 0),
        RoundEndReason.wrongAccusation,
      );
    });
  });

  group('spy guess', () {
    test('correct guess wins the round for the spy', () {
      expect(
        GameEngine.resolveSpyGuess(
          guessedLocationId: 'grand_casino',
          actualLocationId: 'grand_casino',
        ),
        RoundEndReason.spyGuessedCorrectly,
      );
    });

    test('incorrect guess loses the round for the spy', () {
      expect(
        GameEngine.resolveSpyGuess(
          guessedLocationId: 'royal_palace',
          actualLocationId: 'grand_casino',
        ),
        RoundEndReason.spyGuessedWrong,
      );
    });
  });

  group('score calculation', () {
    final List<Player> players = playersWithSpyAt(0, threePlayers);

    test('spy exposed: every non-spy earns one point', () {
      final Map<String, int> deltas = GameEngine.calculateScoreDeltas(
        players: players,
        reason: RoundEndReason.spyExposed,
      );
      expect(deltas, {'Nova': 0, 'Cipher': 1, 'Echo': 1});
    });

    test('correct spy guess: spy earns three points', () {
      final Map<String, int> deltas = GameEngine.calculateScoreDeltas(
        players: players,
        reason: RoundEndReason.spyGuessedCorrectly,
      );
      expect(deltas, {'Nova': 3, 'Cipher': 0, 'Echo': 0});
    });

    test('wrong accusation: spy earns two points', () {
      final Map<String, int> deltas = GameEngine.calculateScoreDeltas(
        players: players,
        reason: RoundEndReason.wrongAccusation,
      );
      expect(deltas, {'Nova': 2, 'Cipher': 0, 'Echo': 0});
    });

    test('time expired: spy earns two points', () {
      final Map<String, int> deltas = GameEngine.calculateScoreDeltas(
        players: players,
        reason: RoundEndReason.timeExpired,
      );
      expect(deltas, {'Nova': 2, 'Cipher': 0, 'Echo': 0});
    });

    test('wrong spy guess: every non-spy earns one point', () {
      final Map<String, int> deltas = GameEngine.calculateScoreDeltas(
        players: players,
        reason: RoundEndReason.spyGuessedWrong,
      );
      expect(deltas, {'Nova': 0, 'Cipher': 1, 'Echo': 1});
    });

    test('reasons map to the right outcome', () {
      expect(RoundEndReason.spyExposed.outcome, RoundOutcome.circleWins);
      expect(RoundEndReason.spyGuessedWrong.outcome, RoundOutcome.circleWins);
      expect(RoundEndReason.wrongAccusation.outcome, RoundOutcome.spyEscapes);
      expect(
          RoundEndReason.spyGuessedCorrectly.outcome, RoundOutcome.spyEscapes);
      expect(RoundEndReason.timeExpired.outcome, RoundOutcome.spyEscapes);
    });
  });

  group('time formatting', () {
    test('formats minutes and seconds as MM:SS', () {
      expect(formatSecondsAsMmSs(480), '08:00');
      expect(formatSecondsAsMmSs(75), '01:15');
      expect(formatSecondsAsMmSs(9), '00:09');
      expect(formatSecondsAsMmSs(600), '10:00');
    });

    test('clamps negative values to zero', () {
      expect(formatSecondsAsMmSs(-5), '00:00');
    });
  });
}
