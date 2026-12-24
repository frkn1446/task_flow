import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:task_flow/core/db/connection.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/features/widgets/presentation/widget_refresh.dart';

const _channel = MethodChannel('task_flow/headless');

/// Dart entry of the headless engine that does what was tapped outside the
/// app (`SurfaceActions.kt`), with the app possibly closed. It takes one job
/// after the other, so two quick taps never work against each other, and
/// ends when none is left (DNT-34 F7).
@pragma('vm:entry-point')
Future<void> surfaceActionMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  const logger = ConsoleLogger();
  final db = openAppDatabase();
  try {
    while (true) {
      final job = await _channel.invokeMapMethod<String, Object?>('next');
      if (job == null) break;
      final args = (job['args']! as List).cast<String>();
      var ok = false;
      try {
        await runSurfaceJob(
          args,
          db: db,
          logger: logger,
          deviceBit: job['deviceBit']! as int,
          at: DateTime.fromMillisecondsSinceEpoch(job['at']! as int),
        );
        ok = true;
      } on Object catch (error, stack) {
        logger.error(
          'surface',
          'Action $args failed',
          error: error,
          stackTrace: stack,
        );
      }
      await _channel.invokeMethod<void>('finished', {'ok': ok});
    }
  } finally {
    await db.close();
    await _channel.invokeMethod<void>('closed');
  }
}
