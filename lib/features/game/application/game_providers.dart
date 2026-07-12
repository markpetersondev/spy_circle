import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/locations_data.dart';
import '../domain/models/game_location.dart';
import '../domain/models/game_settings.dart';
import '../domain/services/score_service.dart';
import 'game_controller.dart';
import 'game_state.dart';

/// Overridden in main() with the real instance so reads stay synchronous.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in main()'),
);

final gameControllerProvider =
    NotifierProvider<GameController, GameState>(GameController.new);

/// Player names last used to set up a circle; prefills "Change Players".
final playerNamesProvider = StateProvider<List<String>>((ref) => const []);

/// The location pack selected in settings.
final activePackProvider = Provider<LocationPack>((ref) {
  final String packId =
      ref.watch(settingsProvider.select((s) => s.locationPackId));
  return locationPackById(packId);
});

// ------------------------------------------------------------- settings

class SettingsController extends Notifier<GameSettings> {
  static const String _roundMinutesKey = 'settings_round_minutes';
  static const String _packIdKey = 'settings_pack_id';
  static const String _randomizeFirstKey = 'settings_randomize_first';
  static const String _hapticsKey = 'settings_haptics';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  GameSettings build() {
    try {
      final SharedPreferences prefs = ref.watch(sharedPreferencesProvider);
      const GameSettings defaults = GameSettings();
      return GameSettings(
        roundMinutes:
            prefs.getInt(_roundMinutesKey) ?? defaults.roundMinutes,
        locationPackId:
            prefs.getString(_packIdKey) ?? defaults.locationPackId,
        randomizeFirstQuestioner: prefs.getBool(_randomizeFirstKey) ??
            defaults.randomizeFirstQuestioner,
        hapticsEnabled:
            prefs.getBool(_hapticsKey) ?? defaults.hapticsEnabled,
      );
    } catch (_) {
      // Unreadable storage: fall back to defaults rather than crash.
      return const GameSettings();
    }
  }

  void setRoundMinutes(int minutes) {
    state = state.copyWith(roundMinutes: minutes);
    _prefs.setInt(_roundMinutesKey, minutes);
  }

  void setLocationPackId(String packId) {
    state = state.copyWith(locationPackId: packId);
    _prefs.setString(_packIdKey, packId);
  }

  void setRandomizeFirstQuestioner(bool value) {
    state = state.copyWith(randomizeFirstQuestioner: value);
    _prefs.setBool(_randomizeFirstKey, value);
  }

  void setHapticsEnabled(bool value) {
    state = state.copyWith(hapticsEnabled: value);
    _prefs.setBool(_hapticsKey, value);
  }

  /// Clears every persisted preference and session score.
  Future<void> resetAllLocalData() async {
    await ref.read(sessionScoresProvider.notifier).reset();
    await _prefs.remove(_roundMinutesKey);
    await _prefs.remove(_packIdKey);
    await _prefs.remove(_randomizeFirstKey);
    await _prefs.remove(_hapticsKey);
    state = const GameSettings();
  }
}

final settingsProvider =
    NotifierProvider<SettingsController, GameSettings>(SettingsController.new);

// --------------------------------------------------------------- scores

class SessionScoresController extends Notifier<SessionScores> {
  ScoreService get _service =>
      ScoreService(ref.read(sharedPreferencesProvider));

  @override
  SessionScores build() {
    try {
      return ScoreService(ref.watch(sharedPreferencesProvider)).load();
    } catch (_) {
      return const SessionScores();
    }
  }

  /// Merges one round's score deltas and bumps the rounds counter.
  Future<void> applyRound(Map<String, int> deltas) async {
    final Map<String, int> merged = Map.of(state.scores);
    deltas.forEach((name, delta) {
      merged[name] = (merged[name] ?? 0) + delta;
    });
    state = SessionScores(
      scores: merged,
      roundsPlayed: state.roundsPlayed + 1,
    );
    await _service.save(state);
  }

  Future<void> reset() async {
    state = const SessionScores();
    await _service.clear();
  }
}

final sessionScoresProvider =
    NotifierProvider<SessionScoresController, SessionScores>(
        SessionScoresController.new);
