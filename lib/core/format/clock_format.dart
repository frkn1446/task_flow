/// A time span as a clock: `18:42`, or `1:05:09` from an hour on (the timer
/// display). The sign is dropped; the caller says whether it counts down or
/// up.
String formatClock(int ms) {
  final total = (ms.abs() / 1000).floor();
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final seconds = total % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return hours == 0
      ? '${two(minutes)}:${two(seconds)}'
      : '$hours:${two(minutes)}:${two(seconds)}';
}
