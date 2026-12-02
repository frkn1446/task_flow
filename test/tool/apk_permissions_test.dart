import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/apk_permissions.dart';

void main() {
  group('usesPermissions', () {
    // Shape of `aapt2 dump permissions` output (build-tools 36).
    const debugApk = '''
package: com.furkan.task_flow
uses-permission: name='android.permission.INTERNET'
permission: name='com.furkan.task_flow.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
uses-permission: name='com.furkan.task_flow.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
uses-permission-sdk-23: name='android.permission.POST_NOTIFICATIONS'
''';

    test('lists uses-permission entries, not declared permissions', () {
      expect(usesPermissions(debugApk), [
        internetPermission,
        'com.furkan.task_flow.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION',
        'android.permission.POST_NOTIFICATIONS',
      ]);
    });

    test('a release APK without INTERNET passes', () {
      const release = '''
package: com.furkan.task_flow
permission: name='com.furkan.task_flow.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
uses-permission: name='com.furkan.task_flow.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
''';
      expect(usesPermissions(release), isNot(contains(internetPermission)));
    });

    test('empty output has no permissions', () {
      expect(usesPermissions(''), isEmpty);
    });
  });

  group('disallowedPermissions (DNT-21 allow-list)', () {
    const appId = 'com.furkan.task_flow';
    List<String> check(List<String> p) =>
        disallowedPermissions(p, appId: appId);

    test('allow-listed and app-own permissions pass', () {
      expect(
        check([
          ...allowedPermissions,
          '$appId.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION',
        ]),
        isEmpty,
      );
    });

    test('forbidden permissions are reported', () {
      expect(
        check([
          'android.permission.INTERNET',
          'android.permission.REQUEST_INSTALL_PACKAGES',
          'android.permission.MANAGE_EXTERNAL_STORAGE',
          'android.permission.WRITE_EXTERNAL_STORAGE',
          'android.permission.READ_MEDIA_IMAGES',
          'android.permission.READ_EXTERNAL_STORAGE',
        ]),
        [
          'android.permission.INTERNET',
          'android.permission.REQUEST_INSTALL_PACKAGES',
          'android.permission.MANAGE_EXTERNAL_STORAGE',
          'android.permission.WRITE_EXTERNAL_STORAGE',
          'android.permission.READ_MEDIA_IMAGES',
          'android.permission.READ_EXTERNAL_STORAGE',
        ],
      );
    });

    test('another app id prefix is not trusted', () {
      expect(check(['com.other.app.X']), ['com.other.app.X']);
    });
  });

  test('newestVersionsFirst orders numerically, odd names last', () {
    expect(
      newestVersionsFirst(['34.0.0', '36.1.0', '37.0.0-rc1', '36.0.0', '9.0']),
      ['36.1.0', '36.0.0', '34.0.0', '9.0', '37.0.0-rc1'],
    );
    expect(newestVersionsFirst(['36.1', '36.1.0']), ['36.1', '36.1.0']);
  });
}
