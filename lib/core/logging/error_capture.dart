import 'package:flutter/foundation.dart';
import 'package:task_flow/core/logging/app_logger.dart';

/// Routes uncaught framework and platform errors into [logger]
/// (DESIGN §1.2 "global error capture"). Returns a function that restores
/// the previous handlers (used by tests).
VoidCallback installGlobalErrorHandlers(AppLogger logger) {
  final previousFlutter = FlutterError.onError;
  final previousPlatform = PlatformDispatcher.instance.onError;

  FlutterError.onError = (details) {
    logger.error(
      'flutter',
      details.exceptionAsString(),
      error: details.exception,
      stackTrace: details.stack,
    );
    // Keep the usual console dump while developing.
    FlutterError.dumpErrorToConsole(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    logger.error('platform', 'Uncaught error', error: error, stackTrace: stack);
    return true;
  };

  return () {
    FlutterError.onError = previousFlutter;
    PlatformDispatcher.instance.onError = previousPlatform;
  };
}
