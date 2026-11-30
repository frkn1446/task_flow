import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/network_guard.dart';

void main() {
  group('manifestRequestsInternet', () {
    test('detects the permission in either quote style', () {
      expect(
        manifestRequestsInternet(
          '<uses-permission android:name="android.permission.INTERNET"/>',
        ),
        isTrue,
      );
      expect(
        manifestRequestsInternet(
          "<uses-permission\n    android:maxSdkVersion='40'\n    android:name='android.permission.INTERNET' />",
        ),
        isTrue,
      );
      expect(
        manifestRequestsInternet(
          '<uses-permission-sdk-23 android:name="android.permission.INTERNET"/>',
        ),
        isTrue,
      );
    });

    test('ignores other permissions and commented-out entries', () {
      expect(
        manifestRequestsInternet('''
<manifest>
  <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
  <uses-permission android:name="android.permission.INTERNET_EXTRA"/>
  <!-- <uses-permission android:name="android.permission.INTERNET"/> -->
</manifest>'''),
        isFalse,
      );
    });

    test('the Flutter template release manifest is clean', () {
      expect(
        manifestRequestsInternet(
          '<manifest><application android:label="task_flow"/></manifest>',
        ),
        isFalse,
      );
    });
  });

  group('sourceNetworkProblems', () {
    test('clean sources pass', () {
      expect(
        sourceNetworkProblems({
          'lib/a.dart':
              "import 'dart:io';\nvoid f() => File('x').readAsStringSync();",
          'lib/b.dart': '// HttpClient is forbidden here',
        }),
        isEmpty,
      );
    });

    final cases = {
      'HttpClient': 'final c = HttpClient();',
      'package:http': "import 'package:http/http.dart' as http;",
      'package:dio': "import 'package:dio/dio.dart';",
      'web sockets': 'WebSocket.connect(url);',
      'raw sockets': 'await Socket.connect(host, 80);',
      'network images': "Image.network('https://x')",
      'google_fonts': "import 'package:google_fonts/google_fonts.dart';",
      'dart:html requests': 'HttpRequest.getString(url);',
    };
    for (final entry in cases.entries) {
      test('reports ${entry.key}', () {
        expect(sourceNetworkProblems({'lib/x.dart': entry.value}), [
          'lib/x.dart: uses ${entry.key}',
        ]);
      });
    }

    test('every pattern has a test case', () {
      expect(cases.keys.toSet(), networkCodePatterns.keys.toSet());
    });
  });

  group('pubspec', () {
    const pubspec = '''
name: task_flow
# comment

dependencies:
  drift: ^2.35.4
  flutter:
    sdk: flutter
  http: ^1.0.0
  firebase_core: any
  sentry_flutter: any

dev_dependencies:
  dio: any
flutter:
  uses-material-design: true
''';

    test('directDependencies reads only the dependencies section', () {
      expect(directDependencies(pubspec), [
        'drift',
        'flutter',
        'http',
        'firebase_core',
        'sentry_flutter',
      ]);
    });

    test('forbidden packages are reported', () {
      expect(pubspecNetworkProblems(pubspec), [
        'pubspec.yaml: forbidden network package "http"',
        'pubspec.yaml: forbidden network package "firebase_core"',
        'pubspec.yaml: forbidden network package "sentry_flutter"',
      ]);
    });

    test('the clean dependency set passes', () {
      expect(
        pubspecNetworkProblems(
          'dependencies:\n  drift: any\n  go_router: any\n',
        ),
        isEmpty,
      );
    });
  });
}
