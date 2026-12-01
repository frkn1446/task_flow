import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/locale.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/fonts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final support = await getApplicationSupportDirectory();
  final logger = FileLogger(
    directory: Directory('${support.path}${Platform.pathSeparator}logs'),
    clock: const SystemClock(),
  );
  await logger.init();
  installGlobalErrorHandlers(logger);
  logger.info('app', 'Starting task_flow');

  await initializeAppLocale();
  registerFontLicenses();
  runApp(
    ProviderScope(
      overrides: [appLoggerProvider.overrideWithValue(logger)],
      child: const TaskFlowApp(),
    ),
  );
}
