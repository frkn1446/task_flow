/// Helpers for lightweight, regex-based inspection of Dart source files.
library;

/// Removes `//` and `/* */` comments so that patterns mentioned in comments
/// do not trigger guards. String literals are kept as they are.
String stripDartComments(String source) {
  final withoutBlocks = source.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');
  return withoutBlocks
      .split('\n')
      .map((line) {
        final index = line.indexOf('//');
        return index < 0 ? line : line.substring(0, index);
      })
      .join('\n');
}

final _directive = RegExp(
  r'''^\s*(?:import|export|part)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// URIs referenced by `import`, `export` and `part` directives.
List<String> directiveUris(String source) => [
  for (final m in _directive.allMatches(stripDartComments(source))) m[1]!,
];

/// Normalises a path to forward slashes.
String posixPath(String path) => path.replaceAll(r'\', '/');

/// Resolves [uri] referenced from the package file [fromPath] (`lib/...`)
/// to another `lib/...` path, or returns null for external libraries.
String? resolvePackageUri(String uri, String fromPath, String packageName) {
  final packagePrefix = 'package:$packageName/';
  if (uri.startsWith(packagePrefix)) {
    return 'lib/${uri.substring(packagePrefix.length)}';
  }
  if (uri.contains(':')) return null;
  final segments = posixPath(fromPath).split('/')..removeLast();
  for (final part in uri.split('/')) {
    if (part == '..') {
      if (segments.isNotEmpty) segments.removeLast();
    } else if (part != '.') {
      segments.add(part);
    }
  }
  return segments.join('/');
}
