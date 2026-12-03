/// Release APK permission check (ROADMAP 0.2.7, DESIGN §1.4).
library;

const internetPermission = 'android.permission.INTERNET';

final _usesPermission = RegExp(
  r"^uses-permission(?:-sdk-\d+)?: name='([^']+)'",
  multiLine: true,
);

/// Permissions an APK requests, from `aapt2 dump permissions <apk>` output.
List<String> usesPermissions(String aapt2Output) => [
  for (final m in _usesPermission.allMatches(aapt2Output)) m.group(1)!,
];

/// Permissions the release APK may request (DNT-21, narrowed by DNT-22).
/// Anything else breaks the build. Adding one needs a DECISIONS entry (the
/// notification and alarm permissions are approved in DNT-26). `INTERNET`,
/// `REQUEST_INSTALL_PACKAGES`, `MANAGE_EXTERNAL_STORAGE` and every storage or
/// media read permission are deliberately absent: the system photo picker and
/// the document picker need none.
const allowedPermissions = <String>{
  'android.permission.POST_NOTIFICATIONS', // timer / reminder notifications
  'android.permission.USE_EXACT_ALARM', // exact timer-end and routine alarms
  'android.permission.RECEIVE_BOOT_COMPLETED', // re-arm alarms after reboot
  'android.permission.VIBRATE', // timer-done vibration
  'android.permission.WAKE_LOCK', // notification / alarm handlers
  'android.permission.POST_PROMOTED_NOTIFICATIONS', // Android 16 Live Update
  'android.permission.ACCESS_NOTIFICATION_POLICY', // optional Do Not Disturb
};

/// Permissions in [requested] that are neither on [allowed] nor the app's own
/// (`<appId>.*`, e.g. the AndroidX dynamic receiver permission).
List<String> disallowedPermissions(
  Iterable<String> requested, {
  required String appId,
  Set<String> allowed = allowedPermissions,
}) => [
  for (final p in requested)
    if (!allowed.contains(p) && !p.startsWith('$appId.')) p,
];

/// Build-tools versions (directory names such as `36.1.0`), newest first.
/// Names that are not dotted numbers (e.g. `37.0.0-rc1`) sort last.
List<String> newestVersionsFirst(Iterable<String> versions) {
  List<int>? parse(String v) {
    final parts = v.split('.').map(int.tryParse).toList();
    return parts.contains(null) ? null : parts.cast<int>();
  }

  int compare(String a, String b) {
    final pa = parse(a);
    final pb = parse(b);
    if (pa == null || pb == null) {
      return (pa == null ? 1 : 0) - (pb == null ? 1 : 0);
    }
    for (var i = 0; i < pa.length || i < pb.length; i++) {
      final d = (i < pb.length ? pb[i] : 0) - (i < pa.length ? pa[i] : 0);
      if (d != 0) return d;
    }
    return 0;
  }

  return versions.toList()..sort(compare);
}
