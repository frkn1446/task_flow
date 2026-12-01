import 'package:flutter/foundation.dart';
import 'package:task_flow/core/logging/app_logger.dart';

/// Keeps entries in memory; used by tests and as an assertion helper.
class MemoryLogger extends AppLogger {
  new();

  final List<LogRecord> records = [];

  @override
  void log(
    LogLevel level,
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) => records.add(LogRecord(level, tag, message, error, stackTrace));

  /// Records with at least [level].
  Iterable<LogRecord> atLeast(LogLevel level) =>
      records.where((r) => r.level.index >= level.index);
}

/// One entry captured by [MemoryLogger].
class LogRecord {
  const new(this.level, this.tag, this.message, [this.error, this.stackTrace]);

  final LogLevel level;
  final String tag;
  final String message;
  final Object? error;
  final StackTrace? stackTrace;
}

/// Prints to the debug console only (default before the file logger exists).
class ConsoleLogger extends AppLogger {
  const new();

  @override
  void log(
    LogLevel level,
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) => debugPrint(
    formatLogEntry(
      DateTime.now(),
      level,
      tag,
      message,
      error: error,
      stackTrace: stackTrace,
    ),
  );
}
