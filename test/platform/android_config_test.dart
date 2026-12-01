import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the Android project settings from ROADMAP 0.1.8 / DECISIONS R11.
void main() {
  final gradle = File('android/app/build.gradle.kts').readAsStringSync();
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();

  int sdk(String name) {
    final match = RegExp('$name\\s*=\\s*(\\d+)').firstMatch(gradle);
    expect(match, isNotNull, reason: '$name must be a literal number');
    return int.parse(match![1]!);
  }

  test('the taskflow:// deep link scheme is registered (DESIGN 2.1)', () {
    expect(manifest, contains('android:scheme="taskflow"'));
    expect(manifest, contains('android.intent.action.VIEW'));
    expect(manifest, contains('android.intent.category.BROWSABLE'));
  });

  test('minSdk is 31 (Android 12)', () {
    expect(sdk('minSdk'), 31);
  });

  test('compileSdk and targetSdk are at least 36 (Android 16)', () {
    expect(sdk('compileSdk'), greaterThanOrEqualTo(36));
    expect(sdk('targetSdk'), greaterThanOrEqualTo(36));
    expect(sdk('targetSdk'), lessThanOrEqualTo(sdk('compileSdk')));
  });

  test('application id and label', () {
    expect(gradle, contains('applicationId = "com.furkan.task_flow"'));
    expect(manifest, contains('android:label="task_flow"'));
  });

  test('launcher icon is the adaptive placeholder with a themed variant', () {
    expect(manifest, contains('android:icon="@mipmap/ic_launcher"'));
    const res = 'android/app/src/main/res';
    final icon = File('$res/mipmap-anydpi-v26/ic_launcher.xml')
        .readAsStringSync();
    expect(icon, contains('<adaptive-icon'));
    expect(icon, contains('@drawable/ic_launcher_foreground'));
    expect(icon, contains('<monochrome'));
    for (final drawable in [
      'ic_launcher_foreground',
      'ic_launcher_monochrome',
    ]) {
      expect(
        File('$res/drawable/$drawable.xml').existsSync(),
        isTrue,
        reason: drawable,
      );
    }
  });
}
