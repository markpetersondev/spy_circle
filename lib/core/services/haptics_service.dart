import 'package:flutter/services.dart';

/// Thin wrapper around the platform haptics API.
///
/// Callers are responsible for checking the user's haptics setting before
/// triggering feedback; this keeps the service free of state dependencies.
abstract final class HapticsService {
  /// Soft tick, e.g. advancing the questioner.
  static void light() => HapticFeedback.selectionClick();

  /// Noticeable pulse, e.g. role reveal or vote confirmation.
  static void medium() => HapticFeedback.mediumImpact();

  /// Strong pulse, e.g. timer danger warning or game result.
  static void heavy() => HapticFeedback.heavyImpact();
}
