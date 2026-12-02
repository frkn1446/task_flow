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

/// Permissions the release APK may request (DNT-21). Anything else breaks the
/// build. Adding one needs a DECISIONS entry. `INTERNET`,
/// `REQUEST_INSTALL_PACKAGES`, `MANAGE_EXTERNAL_STORAGE` and legacy wide
/// storage writes are deliberately absent.
const allowedPermissions = <String>{
  // Plugin-contributed, scoped media reads (file/photo pickers).
  'android.permission.READ_EXTERNAL_STORAGE',
  'android.permission.READ_MEDIA_IMAGES',
  'android.permission.READ_MEDIA_VIDEO',
  'android.permission.READ_MEDIA_AUDIO',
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
