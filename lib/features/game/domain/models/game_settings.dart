import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';

/// User-configurable game settings, persisted between sessions.
@immutable
class GameSettings {
  const GameSettings({
    this.roundMinutes = AppConstants.defaultRoundMinutes,
    this.locationPackId = 'midnight_missions',
    this.randomizeFirstQuestioner = true,
    this.hapticsEnabled = true,
  });

  final int roundMinutes;
  final String locationPackId;
  final bool randomizeFirstQuestioner;
  final bool hapticsEnabled;

  int get roundSeconds => roundMinutes * 60;

  GameSettings copyWith({
    int? roundMinutes,
    String? locationPackId,
    bool? randomizeFirstQuestioner,
    bool? hapticsEnabled,
  }) {
    return GameSettings(
      roundMinutes: roundMinutes ?? this.roundMinutes,
      locationPackId: locationPackId ?? this.locationPackId,
      randomizeFirstQuestioner:
          randomizeFirstQuestioner ?? this.randomizeFirstQuestioner,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }
}
