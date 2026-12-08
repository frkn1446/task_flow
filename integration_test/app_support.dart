import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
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

/// Answers the system permission dialog and makes sure the answer landed.
///
/// DNT-33: a tap that arrives while the dialog still blocks input is
/// dropped by Android ("Not sending touch gesture to ... ActivityRecordInput
/// Sink"), yet Patrol reports it as done; the dialog then stays open and the
/// next request of the app is cancelled at once. So the dialog must be gone
/// afterwards, else the answer is tapped again (at most three times).
Future<void> answerPermissionDialog(
  PatrolIntegrationTester $, {
  required bool grant,
}) async {
  final mobile = $.platform.mobile;
  expect(
    await mobile.isPermissionDialogVisible(
      timeout: const Duration(seconds: 10),
    ),
    isTrue,
    reason: 'the permission dialog did not appear',
  );
  for (var attempt = 0; attempt < 3; attempt++) {
    if (grant) {
      await mobile.grantPermissionWhenInUse();
    } else {
      await mobile.denyPermission();
    }
    final stillOpen = await mobile.isPermissionDialogVisible(
      timeout: const Duration(seconds: 3),
    );
    if (!stillOpen) return;
  }
  fail('The permission dialog stayed open after three answers');
}

/// [PatrolIntegrationTester.pump], but a missing frame fails the test instead
/// of waiting forever: a backgrounded app draws no frames (DNT-33).
Future<void> pumpOrFail(
  PatrolIntegrationTester $, [
  Duration duration = const Duration(milliseconds: 500),
]) => $
    .pump(duration)
    .timeout(
      const Duration(seconds: 20),
      onTimeout: () => fail('No frame for 20 s: the app is not in front'),
    );
