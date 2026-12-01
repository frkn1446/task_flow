/// Severity of a log line.
enum LogLevel {
  debug('D'),
  info('I'),
  warning('W'),
  error('E');

  new(this.letter);

  /// One-letter code written to the log file.
  final String letter;
}

/// Application log sink (DESIGN §1.2). Every `catch` in the app logs through
/// this interface; nothing is swallowed silently (working guide §8).
abstract class AppLogger {
  const new();

  void log(
    LogLevel level,
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  });

  void debug(String tag, String message) => log(LogLevel.debug, tag, message);

  void info(String tag, String message) => log(LogLevel.info, tag, message);

  void warning(
    String tag,
    String message, {
    Object? error,
    StackTrace? stack,
  }) => log(LogLevel.warning, tag, message, error: error, stackTrace: stack);

  void error(
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) => log(LogLevel.error, tag, message, error: error, stackTrace: stackTrace);
}

/// Formats one entry the way it appears in the log file:
/// `2026-12-01T09:30:15.123 E [tag] message`, followed by indented error and
/// stack-trace lines.
String formatLogEntry(
  DateTime time,
  LogLevel level,
  String tag,
  String message, {
  Object? error,
  StackTrace? stackTrace,
}) {
  final buffer = StringBuffer()
    ..write(time.toIso8601String())
    ..write(' ')
    ..write(level.letter)
    ..write(' [')
    ..write(tag)
    ..write('] ')
    ..write(message);
  if (error != null) buffer.write('\n  error: $error');
  if (stackTrace != null) {
    for (final line in stackTrace.toString().trimRight().split('\n')) {
      buffer.write('\n    $line');
    }
  }
  return buffer.toString();
}
