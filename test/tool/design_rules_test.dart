import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/design_rules.dart';

void main() {
  group('designRuleProblems', () {
    test('clean kit code passes', () {
      final problems = designRuleProblems({
        'lib/features/today/x.dart': '''
import 'package:material_ui/material_ui.dart';
class X extends StatelessWidget {
  Widget build(BuildContext context) => TaskRow(title: 'a');
}
''',
        'lib/core/theme/themes/sade.dart': 'final c = Color(0xFF112233); const f = TextStyle(fontFamily: "Inter");',
        'lib/core/widgets/kit/y.dart':
            'Widget w() => Container(color: Colors.transparent);',
      });
      expect(problems, isEmpty);
    });

    for (final widget in [
      'NavigationBar',
      'NavigationRail',
      'FloatingActionButton',
      'Switch',
      'ElevatedButton',
      'TextButton',
      'IconButton',
      'Card',
      'ListTile',
      'Chip',
      'AlertDialog',
      'AppBar',
      'Divider',
      'Checkbox',
    ]) {
      test('$widget is reported, also with type arguments', () {
        final plain = designRuleProblems({
          'lib/features/a.dart': 'Widget w() => $widget(child: x);',
        });
        expect(plain, [
          'lib/features/a.dart: stock Material widget $widget; use the kit',
        ]);
        final generic = designRuleProblems({
          'lib/features/a.dart': 'Widget w() => $widget<int>(x);',
        });
        expect(generic, hasLength(1));
      });
    }

    test('theme data classes and look-alikes are not widgets', () {
      final problems = designRuleProblems({
        'lib/core/theme/build_theme_data.dart': '''
final t = NavigationBarThemeData();
final d = DividerThemeData();
final a = AppBarTheme();
bool switchOn = true; // Switch( in a comment
final s = AppSwitch(value: true);
final c = TaskChip();
''',
      });
      expect(problems, isEmpty);
    });

    test('Material icons, stock imports and named colours are reported', () {
      final problems = designRuleProblems({
        'lib/features/a.dart': '''
import 'package:flutter/material.dart';
final i = Icon(Icons.add);
final c = Colors.red;
''',
      });
      expect(problems, [
        'lib/features/a.dart: Colors.* constant; use theme tokens',
        'lib/features/a.dart: Material Icons; use AppIcon / AppIcons',
        'lib/features/a.dart: imports package:flutter material/cupertino',
      ]);
    });

    test('colour literals and font names outside the theme folder', () {
      final problems = designRuleProblems({
        'lib/features/a.dart': 'final c = Color(0xFF000000);',
        'lib/features/b.dart': 'final c = Color.fromARGB(255, 1, 2, 3);',
        'lib/features/c.dart': 'final c = Color.fromRGBO(1, 2, 3, 1);',
        'lib/features/d.dart': 'final s = TextStyle(fontFamily: "Inter");',
      });
      expect(problems, hasLength(4));
      expect(problems.every((p) => p.contains('outside')), isTrue);
    });

    test('generated files are skipped', () {
      final problems = designRuleProblems({
        'lib/core/db/app_database.g.dart':
            'final c = Color(0xFF000000); Card();',
        'lib/l10n/generated/app_localizations.dart': 'Switch();',
      });
      expect(problems, isEmpty);
    });
  });

  test('the real lib/ follows the design rules (ROADMAP 0.4.6)', () {
    final sources = {
      for (final f in Directory(
        'lib',
      ).listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart'))
          f.path.replaceAll(r'\', '/'): f.readAsStringSync(),
    };
    expect(sources, isNotEmpty);
    expect(designRuleProblems(sources), isEmpty);
  });
}
