import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/logging/app_logger.dart';

/// Writes `app_<YYYY-MM-DD>.log` files into [directory] and deletes files
/// older than [keepDays] days (DESIGN §1.2: 7-day rotation).
///
/// Writes are queued, so entries keep their order and the caller never
/// waits. A failure to write cannot be logged to the file itself, so it goes
/// to the debug console instead.
class FileLogger extends AppLogger {
  new({required this.directory, required this._clock, this.keepDays = 7});

  static final _fileName = RegExp(r'^app_(\d{4}-\d{2}-\d{2})\.log$');

  final Directory directory;
  final int keepDays;
  final Clock _clock;

  Future<void> _queue = Future.value();
  LogicalDate? _lastPruned;

  /// Creates the folder and removes expired files. Call once at start-up.
  Future<void> init() => _enqueue(_prune);

  /// Completes when every entry logged so far is on disk.
  Future<void> flush() => _queue;

  /// The log file for [date].
  File fileFor(LogicalDate date) =>
      File('${directory.path}${Platform.pathSeparator}app_${date.toIso()}.log');

  @override
  void log(
    LogLevel level,
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    final now = _clock.now();
    final line = formatLogEntry(
      now,
      level,
      tag,
      message,
      error: error,
      stackTrace: stackTrace,
    );
    final date = LogicalDate.fromDateTime(now);
    unawaited(
      _enqueue(() async {
        if (_lastPruned != date) await _prune();
        await fileFor(date)
            .writeAsString('$line\n', mode: FileMode.append, flush: true);
      }),
    );
  }

  Future<void> _enqueue(Future<void> Function() job) {
    final next = _queue.then((_) async {
      try {
        await job();
      } on Exception catch (error, stack) {
        debugPrint('FileLogger failure: $error\n$stack');
      }
    });
    _queue = next;
    return next;
  }

  Future<void> _prune() async {
    final today = LogicalDate.fromDateTime(_clock.now());
    _lastPruned = today;
    await directory.create(recursive: true);
    await for (final entry in directory.list()) {
      if (entry is! File) continue;
      final name = entry.uri.pathSegments.last;
      final match = _fileName.firstMatch(name);
      if (match == null) continue;
      final fileDate = LogicalDate.parse(match.group(1)!);
      if (today.daysSince(fileDate) >= keepDays) await entry.delete();
    }
  }
}
