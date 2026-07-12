/// App-wide constants. Keep magic numbers out of the widget tree.
abstract final class AppConstants {
  static const String appName = 'Spy Circle';
  static const String tagline = 'Find the Spy Before They Find the Secret.';
  static const String secondaryTagline = 'Question carefully. Trust no answer.';
  static const String appVersion = '1.0.0';

  static const int minPlayers = 3;
  static const int maxPlayers = 8;

  static const List<int> roundDurationOptionsMinutes = [5, 8, 10];
  static const int defaultRoundMinutes = 8;

  static const Duration holdToRevealDuration = Duration(milliseconds: 1000);
  static const Duration splashDuration = Duration(milliseconds: 2400);

  static const int timerWarningSeconds = 60;
  static const int timerDangerSeconds = 20;

  /// Suggested code names offered on the Create Circle screen.
  static const List<String> suggestedAgentNames = [
    'Agent Nova',
    'Cipher',
    'Echo',
    'Raven',
    'Atlas',
    'Viper',
    'Luna',
    'Orion',
  ];
}
