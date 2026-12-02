/// "5:00" for 300 seconds; a minus sign when the time is over.
String formatRunClock(int seconds) {
  final abs = seconds.abs();
  final text = '${abs ~/ 60}:${(abs % 60).toString().padLeft(2, '0')}';
  return seconds < 0 ? '-$text' : text;
}
