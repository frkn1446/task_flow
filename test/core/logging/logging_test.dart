import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/logging/logging.dart';

void main() {
  group('formatLogEntry', () {
    test('single line without error', () {
      expect(
        formatLogEntry(
          DateTime(2026, 12, 1, 9, 30, 15, 123),
          LogLevel.info,
          'db',
          'opened',
        ),
        '2026-12-01T09:30:15.123 I [db] opened',
      );
    });

    test('error and stack trace are indented below', () {
      final text = formatLogEntry(
        DateTime(2026, 12),
        LogLevel.error,
        'x',
        'boom',
        error: StateError('bad'),
        stackTrace: StackTrace.fromString('#0 a\n#1 b\n'),
      );
      expect(
        text,
        contains('E [x] boom\n  error: Bad state: bad\n    #0 a\n    #1 b'),
      );
    });
  });

  group('MemoryLogger / ConsoleLogger', () {
    test('records every level through the helpers', () {
      final logger = MemoryLogger()
        ..debug('t', 'd')
        ..info('t', 'i')
        ..warning('t', 'w', error: 'e', stack: StackTrace.empty)
        ..error('t', 'x', error: 'e2', stackTrace: StackTrace.empty);
      expect(logger.records.map((r) => r.level), LogLevel.values);
      expect(logger.records[2].error, 'e');
      expect(logger.records[3].stackTrace, StackTrace.empty);
      expect(logger.atLeast(LogLevel.warning).map((r) => r.message), [
        'w',
        'x',
      ]);
    });

    test('ConsoleLogger prints through debugPrint', () {
      final printed = <String?>[];
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) => printed.add(message);
      addTearDown(() => debugPrint = original);
      const ConsoleLogger().info('tag', 'hello');
      expect(printed.single, contains('I [tag] hello'));
    });
  });

  group('FileLogger', () {
    late Directory dir;
    late FixedClock clock;
    late FileLogger logger;

    setUp(() {
      Directory('tmp').createSync(recursive: true);
      dir = Directory('tmp').createTempSync('log_test_');
      clock = FixedClock(DateTime(2026, 12, 1, 9, 30));
      logger = FileLogger(
        directory: Directory('${dir.path}/logs'),
        clock: clock,
      );
    });
    tearDown(() => dir.deleteSync(recursive: true));

    String read(LogicalDate date) => logger.fileFor(date).readAsStringSync();

    test('writes entries to the file of the day, in order', () async {
      await logger.init();
      logger
        ..info('a', 'first')
        ..warning('b', 'second');
      await logger.flush();
      final text = read(LogicalDate(2026, 12, 1));
      expect(text.indexOf('first'), lessThan(text.indexOf('second')));
      expect(text, contains('I [a] first'));
      expect(text, contains('W [b] second'));
    });

    test('starts a new file when the day changes', () async {
      logger.info('a', 'today');
      clock.advance(const Duration(days: 1));
      logger.info('a', 'tomorrow');
      await logger.flush();
      expect(read(LogicalDate(2026, 12, 1)), contains('today'));
      expect(read(LogicalDate(2026, 12, 2)), contains('tomorrow'));
      expect(read(LogicalDate(2026, 12, 2)), isNot(contains('today')));
    });

    test('init prunes files older than 7 days and keeps others', () async {
      final folder = Directory('${dir.path}/logs')..createSync();
      for (final name in [
        'app_2026-11-23.log', // 8 days old -> deleted
        'app_2026-11-24.log', // 7 days old -> deleted (keeps today + 6)
        'app_2026-11-25.log', // 6 days old -> kept
        'app_2026-12-01.log',
        'notes.txt', // not a log file -> untouched
      ]) {
        File('${folder.path}/$name').writeAsStringSync('x');
      }
      Directory('${folder.path}/sub').createSync();
      await logger.init();
      final left = folder
          .listSync()
          .map((e) => e.uri.pathSegments.lastWhere((s) => s.isNotEmpty))
          .toSet();
      expect(left, {
        'app_2026-11-25.log',
        'app_2026-12-01.log',
        'notes.txt',
        'sub',
      });
    });

    test('prunes again after midnight', () async {
      final folder = Directory('${dir.path}/logs')..createSync();
      File('${folder.path}/app_2026-11-25.log').writeAsStringSync('x');
      logger.info('a', 'now');
      await logger.flush();
      expect(File('${folder.path}/app_2026-11-25.log').existsSync(), isTrue);
      clock.advance(const Duration(days: 1));
      logger.info('a', 'later');
      await logger.flush();
      expect(File('${folder.path}/app_2026-11-25.log').existsSync(), isFalse);
    });

    test('a write failure is reported to the console, not thrown', () async {
      final printed = <String?>[];
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) => printed.add(message);
      addTearDown(() => debugPrint = original);
      // A file where the log folder should be makes every write fail.
      File('${dir.path}/logs').writeAsStringSync('block');
      logger.info('a', 'lost');
      await logger.flush();
      expect(printed.join(), contains('FileLogger failure'));
    });
  });

  group('installGlobalErrorHandlers', () {
    test('framework and platform errors reach the logger', () {
      final logger = MemoryLogger();
      final restore = installGlobalErrorHandlers(logger);
      addTearDown(restore);
      // Keep the console quiet: FlutterError.dumpErrorToConsole is expected.
      FlutterError.onError!(
        FlutterErrorDetails(
          exception: StateError('widget failed'),
          stack: StackTrace.empty,
        ),
      );
      final handled = PlatformDispatcher.instance.onError!(
        ArgumentError('async failed'),
        StackTrace.empty,
      );
      expect(handled, isTrue);
      expect(logger.records.map((r) => r.tag), ['flutter', 'platform']);
      expect(logger.records.first.message, contains('widget failed'));
      expect(logger.records.last.error, isA<ArgumentError>());
    });

    test('restore puts the previous handlers back', () {
      final beforeFlutter = FlutterError.onError;
      final beforePlatform = PlatformDispatcher.instance.onError;
      final restore = installGlobalErrorHandlers(MemoryLogger());
      expect(FlutterError.onError, isNot(beforeFlutter));
      restore();
      expect(FlutterError.onError, beforeFlutter);
      expect(PlatformDispatcher.instance.onError, beforePlatform);
    });
  });
}
