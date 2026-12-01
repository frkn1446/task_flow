import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/logging/app_logger.dart';
import 'package:task_flow/core/logging/simple_loggers.dart';

part 'logging_providers.g.dart';

/// The app-wide logger. `main` overrides it with the file logger; tests and
/// previews fall back to the console.
@Riverpod(keepAlive: true)
AppLogger appLogger(Ref ref) => const ConsoleLogger();
