// Command-line entry for the project guards run by tool/check.ps1.
//
//   dart run tool/guard.dart test-summary <tests.json>
//   dart run tool/guard.dart engine-coverage <lcov.info>
//   dart run tool/guard.dart engine-imports
//   dart run tool/guard.dart design-rules
//   dart run tool/guard.dart network
//   dart run tool/guard.dart apk-permissions <app-release.apk>
//
// Exit code 0 = pass, 1 = problems found, 64 = usage error.
import 'dart:io';

import 'src/apk_permissions.dart';
import 'src/dart_source.dart';
import 'src/design_rules.dart';
import 'src/engine_coverage.dart';
import 'src/engine_imports.dart';
import 'src/network_guard.dart';
import 'src/test_summary.dart';

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    _usage();
    return;
  }
  final rest = args.sublist(1);
  exitCode = switch (args.first) {
    'test-summary' when rest.length == 1 => _testSummary(rest.single),
    'engine-coverage' when rest.length == 1 => _engineCoverage(rest.single),
    'engine-imports' => _engineImports(),
    'design-rules' => _designRules(),
    'network' => _network(),
    'apk-permissions' when rest.length == 1 => _apkPermissions(rest.single),
    _ => _usage(),
  };
}

int _usage() {
  stderr.writeln(
    'usage: dart run tool/guard.dart '
    '(test-summary <json> | engine-coverage <lcov> | engine-imports | '
    'network | apk-permissions <apk>)',
  );
  return 64;
}

int _fail(String title, List<String> problems) {
  stdout.writeln('FAIL $title');
  for (final p in problems) {
    stdout.writeln('  - $p');
  }
  return 1;
}

Map<String, String> _dartSources(String dir) {
  final root = Directory(dir);
  if (!root.existsSync()) return {};
  return {
    for (final f in root.listSync(recursive: true).whereType<File>())
      if (f.path.endsWith('.dart'))
        posixPath(f.path).replaceFirst(RegExp(r'^\./'), ''): f
            .readAsStringSync(),
  };
}

int _testSummary(String jsonPath) {
  final file = File(jsonPath);
  if (!file.existsSync()) return _fail('test report', ['$jsonPath missing']);
  final summary = summarizeTestEvents(file.readAsLinesSync(), (suitePath) {
    final suite = File(suitePath);
    final content = suite.existsSync() ? suite.readAsStringSync() : '';
    return classifyTestFile(suitePath, content);
  });
  String fmt(TestKind kind) {
    final c = summary.counts[kind]!;
    final skipped = c.skipped > 0 ? ' (${c.skipped} skipped)' : '';
    return '${kind.name} ${c.passed}/${c.total}$skipped';
  }

  stdout.writeln(
    'Tests: ${TestKind.values.map(fmt).join(' | ')} | total ${summary.total}',
  );
  if (!summary.allPassed) return _fail('tests', summary.failures);
  return 0;
}

int _engineCoverage(String lcovPath) {
  final lcov = File(lcovPath);
  if (!lcov.existsSync()) {
    return _fail('engine coverage', ['$lcovPath missing']);
  }
  final coverage = parseLcov(
    lcov.readAsStringSync(),
    root: Directory.current.path,
  );
  final engines = _dartSources(enginesDir);
  final problems = engineCoverageProblems(
    coverage: coverage,
    engineSources: engines,
  );
  if (problems.isNotEmpty) return _fail('engine coverage', problems);
  final (hit, found) = engineTotals(coverage);
  stdout.writeln(
    'OK engine coverage: $hit/$found lines in ${engines.length} files',
  );
  return 0;
}

int _engineImports() {
  final problems = engineImportProblems(_dartSources('lib'));
  if (problems.isNotEmpty) return _fail('engine imports', problems);
  stdout.writeln('OK engine imports: engines are pure Dart');
  return 0;
}

int _designRules() {
  final problems = designRuleProblems(_dartSources('lib'));
  if (problems.isNotEmpty) return _fail('design rules', problems);
  stdout.writeln(
    'OK design rules: kit only, no stock widgets or colour literals',
  );
  return 0;
}

int _apkPermissions(String apkPath) {
  if (!File(apkPath).existsSync()) {
    return _fail('apk permissions', ['$apkPath not found']);
  }
  final aapt2 = _findAapt2();
  if (aapt2 == null) {
    return _fail('apk permissions', [
      'aapt2 not found under ANDROID_HOME/build-tools',
    ]);
  }
  final result = Process.runSync(aapt2, ['dump', 'permissions', apkPath]);
  if (result.exitCode != 0) {
    return _fail('apk permissions', ['aapt2 failed: ${result.stderr}']);
  }
  final permissions = usesPermissions(result.stdout as String);
  if (permissions.contains(internetPermission)) {
    return _fail('apk permissions', ['$apkPath requests $internetPermission']);
  }
  final extra = disallowedPermissions(
    permissions,
    appId: 'com.furkan.task_flow',
  );
  if (extra.isNotEmpty) {
    final list = extra.join(', ');
    return _fail('apk permissions', [
      '$apkPath requests permissions outside the allow-list: $list',
    ]);
  }
  stdout.writeln(
    'OK apk permissions: allow-list only, no INTERNET in ${posixPath(apkPath)} '
    '(${permissions.length} permission(s): ${permissions.join(', ')})',
  );
  return 0;
}

String? _findAapt2() {
  final sdk =
      Platform.environment['ANDROID_HOME'] ??
      Platform.environment['ANDROID_SDK_ROOT'];
  if (sdk == null) return null;
  final dir = Directory('$sdk/build-tools');
  if (!dir.existsSync()) return null;
  final names = dir.listSync().whereType<Directory>().map(
    (d) => d.uri.pathSegments.where((s) => s.isNotEmpty).last,
  );
  final exe = Platform.isWindows ? 'aapt2.exe' : 'aapt2';
  for (final version in newestVersionsFirst(names)) {
    final f = File('${dir.path}/$version/$exe');
    if (f.existsSync()) return f.path;
  }
  return null;
}

int _network() {
  final problems = <String>[];

  // Source manifests that end up in release builds.
  for (final path in [
    'android/app/src/main/AndroidManifest.xml',
    'android/app/src/release/AndroidManifest.xml',
  ]) {
    final f = File(path);
    if (f.existsSync() && manifestRequestsInternet(f.readAsStringSync())) {
      problems.add('$path requests android.permission.INTERNET');
    }
  }

  // Merged release manifests (include every plugin's permissions).
  final merged = _mergedReleaseManifests();
  for (final f in merged) {
    if (manifestRequestsInternet(f.readAsStringSync())) {
      problems.add('${posixPath(f.path)} requests INTERNET (merged release)');
    }
  }

  problems
    ..addAll(sourceNetworkProblems(_dartSources('lib')))
    ..addAll(pubspecNetworkProblems(File('pubspec.yaml').readAsStringSync()));

  if (problems.isNotEmpty) return _fail('network isolation', problems);
  if (merged.isEmpty) {
    stdout.writeln(
      'OK network isolation (source manifests, lib/, pubspec). '
      'No merged release manifest yet: run check.ps1 -Full to include it.',
    );
  } else {
    final newest = merged
        .map((f) => f.lastModifiedSync())
        .reduce((a, b) => a.isAfter(b) ? a : b);
    stdout.writeln(
      'OK network isolation (source + ${merged.length} merged release '
      'manifest(s), newest $newest, lib/, pubspec)',
    );
  }
  return 0;
}

List<File> _mergedReleaseManifests() {
  final dir = Directory('build/app/intermediates');
  if (!dir.existsSync()) return [];
  return dir.listSync(recursive: true).whereType<File>().where((f) {
    final p = posixPath(f.path);
    return p.endsWith('/AndroidManifest.xml') &&
        p.contains('/merged_manifest') &&
        p.contains('/release/');
  }).toList();
}
