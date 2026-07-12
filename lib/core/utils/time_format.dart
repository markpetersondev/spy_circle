/// Formats a number of seconds as MM:SS (e.g. 480 -> "08:00").
String formatSecondsAsMmSs(int totalSeconds) {
  final int clamped = totalSeconds < 0 ? 0 : totalSeconds;
  final int minutes = clamped ~/ 60;
  final int seconds = clamped % 60;
  final String mm = minutes.toString().padLeft(2, '0');
  final String ss = seconds.toString().padLeft(2, '0');
  return '$mm:$ss';
}
