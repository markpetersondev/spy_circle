import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Session scores: cumulative points per player plus rounds played.
@immutable
class SessionScores {
  const SessionScores({this.scores = const {}, this.roundsPlayed = 0});

  final Map<String, int> scores;
  final int roundsPlayed;

  /// Players sorted by score (highest first), name as tiebreaker.
  List<MapEntry<String, int>> get ranked {
    final List<MapEntry<String, int>> entries = scores.entries.toList()
      ..sort((a, b) {
        final int byScore = b.value.compareTo(a.value);
        return byScore != 0 ? byScore : a.key.compareTo(b.key);
      });
    return entries;
  }

  SessionScores copyWith({Map<String, int>? scores, int? roundsPlayed}) {
    return SessionScores(
      scores: scores ?? this.scores,
      roundsPlayed: roundsPlayed ?? this.roundsPlayed,
    );
  }
}

/// Persists session scores in local storage so a session survives an app
/// restart. Read failures degrade to an empty session instead of crashing.
class ScoreService {
  ScoreService(this._prefs);

  final SharedPreferences _prefs;

  static const String _scoresKey = 'session_scores_v1';
  static const String _roundsKey = 'session_rounds_v1';

  SessionScores load() {
    try {
      final String? raw = _prefs.getString(_scoresKey);
      final int rounds = _prefs.getInt(_roundsKey) ?? 0;
      if (raw == null) {
        return SessionScores(roundsPlayed: rounds);
      }
      final Map<String, dynamic> decoded =
          jsonDecode(raw) as Map<String, dynamic>;
      return SessionScores(
        scores: decoded.map((k, v) => MapEntry(k, (v as num).toInt())),
        roundsPlayed: rounds,
      );
    } catch (_) {
      // Corrupt or unreadable storage: start a fresh session.
      return const SessionScores();
    }
  }

  Future<void> save(SessionScores scores) async {
    try {
      await _prefs.setString(_scoresKey, jsonEncode(scores.scores));
      await _prefs.setInt(_roundsKey, scores.roundsPlayed);
    } catch (_) {
      // Persistence is best-effort; in-memory scores remain correct.
    }
  }

  Future<void> clear() async {
    try {
      await _prefs.remove(_scoresKey);
      await _prefs.remove(_roundsKey);
    } catch (_) {
      // Ignore storage failures on clear.
    }
  }
}
