import 'package:task_flow/core/format/minutes.dart';

/// Formats a duration the way the app shows it: `1 sa 40 dk`, `2 sa`,
/// `45 dk`, `0 dk` (ENGINES §0). Negative values (overruns) get a leading
/// minus: `-5 dk`.
String formatMinutes(Minutes minutes) {
  final total = minutes.value;
  final sign = total < 0 ? '-' : '';
  final abs = total.abs();
  final hours = abs ~/ 60;
  final rest = abs % 60;
  if (hours == 0) return '$sign$rest dk';
  if (rest == 0) return '$sign$hours sa';
  return '$sign$hours sa $rest dk';
}
