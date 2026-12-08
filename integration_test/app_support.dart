import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/bootstrap.dart';

/// [bootstrapApp] for a test. The app routes framework errors into its own
/// log; the test needs its handlers back, or a failed expectation is never
/// reported and the run hangs until Patrol's two hour limit (DNT-32).
Future<Widget> bootstrapForTest({
  List<Override> overrides = const [],
  bool showOnboarding = false,
}) async {
  final onFlutterError = FlutterError.onError;
  final onPlatformError = PlatformDispatcher.instance.onError;
  final app = await bootstrapApp(
    overrides: overrides,
    showOnboarding: showOnboarding,
  );
  FlutterError.onError = onFlutterError;
  PlatformDispatcher.instance.onError = onPlatformError;
  return app;
}

/// How long a test waits for the app to get the answer of a permission
/// dialog. Without a limit a dialog nobody can reach stalls the whole run.
const permissionAnswerLimit = Duration(seconds: 30);
