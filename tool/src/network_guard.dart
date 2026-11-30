import 'dart_source.dart';

// DECISIONS §1 / DESIGN §1.4: the app never talks to the network.

final _internetPermission = RegExp(
  r'''<uses-permission(?:-sdk-\d+)?\b[^>]*android:name\s*=\s*["']android\.permission\.INTERNET["']''',
);

final _xmlComment = RegExp(r'<!--[\s\S]*?-->');

/// True if an Android manifest requests the INTERNET permission.
bool manifestRequestsInternet(String manifestXml) =>
    _internetPermission.hasMatch(manifestXml.replaceAll(_xmlComment, ''));

/// Code patterns in `lib/` that open network connections or fetch remote
/// resources.
final networkCodePatterns = <String, RegExp>{
  'HttpClient': RegExp(r'\bHttpClient\b'),
  'package:http': RegExp('''['"]package:http/'''),
  'package:dio': RegExp('''['"]package:dio/'''),
  'web sockets': RegExp(r'\bWebSocket\b|package:web_socket'),
  'raw sockets': RegExp(r'\b(Raw|Secure)?Socket\s*\.\s*connect\b'),
  'network images': RegExp(r'\bNetworkImage\b|\bImage\s*\.\s*network\b'),
  'google_fonts': RegExp('''['"]package:google_fonts/'''),
  'dart:html requests': RegExp(r'\bHttpRequest\b'),
};

/// Problems found in `lib/` sources ([sources]: path -> content).
List<String> sourceNetworkProblems(Map<String, String> sources) {
  final problems = <String>[];
  final paths = sources.keys.toList()..sort();
  for (final path in paths) {
    final code = stripDartComments(sources[path]!);
    for (final entry in networkCodePatterns.entries) {
      if (entry.value.hasMatch(code)) {
        problems.add('$path: uses ${entry.key}');
      }
    }
  }
  return problems;
}

/// Packages that exist to talk to the network or to remote services.
const forbiddenPackages = {
  'http',
  'dio',
  'chopper',
  'retrofit',
  'graphql',
  'graphql_flutter',
  'google_fonts',
  'web_socket_channel',
  'connectivity_plus',
  'cached_network_image',
  'flutter_cache_manager',
  'supabase',
  'supabase_flutter',
  'appwrite',
};

const forbiddenPackagePrefixes = ['firebase_', 'cloud_', 'amplify_', 'sentry'];

/// Direct dependency names from the `dependencies:` section of a pubspec.
List<String> directDependencies(String pubspecYaml) {
  final names = <String>[];
  var inSection = false;
  for (final raw in pubspecYaml.split('\n')) {
    final line = raw.trimRight();
    if (line.isEmpty || line.trimLeft().startsWith('#')) continue;
    if (!line.startsWith(' ')) {
      inSection = line == 'dependencies:';
      continue;
    }
    final match = RegExp('^  ([a-z0-9_]+):').firstMatch(line);
    if (inSection && match != null) names.add(match[1]!);
  }
  return names;
}

/// Problems in the app's direct dependencies.
List<String> pubspecNetworkProblems(String pubspecYaml) => [
  for (final name in directDependencies(pubspecYaml))
    if (forbiddenPackages.contains(name) ||
        forbiddenPackagePrefixes.any(name.startsWith))
      'pubspec.yaml: forbidden network package "$name"',
];
