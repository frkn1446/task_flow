import 'dart_source.dart';

/// Stock Material widgets the app must not use (DNT-7, DESIGN §6 rule 1):
/// every screen builds on the component kit (`lib/core/widgets/`), which in
/// turn draws its own shapes. Navigation, buttons, chips, switches, cards,
/// list tiles and dialogs would give the default Flutter look.
const bannedMaterialWidgets = [
  'NavigationBar',
  'NavigationRail',
  'NavigationDrawer',
  'BottomNavigationBar',
  'FloatingActionButton',
  'AppBar',
  'SliverAppBar',
  'TabBar',
  'Switch',
  'SwitchListTile',
  'Checkbox',
  'CheckboxListTile',
  'Radio',
  'RadioListTile',
  'Slider',
  'ElevatedButton',
  'FilledButton',
  'OutlinedButton',
  'TextButton',
  'IconButton',
  'Chip',
  'ChoiceChip',
  'FilterChip',
  'ActionChip',
  'InputChip',
  'Card',
  'ListTile',
  'ExpansionTile',
  'AlertDialog',
  'SimpleDialog',
  'Divider',
  'VerticalDivider',
  'Drawer',
  'PopupMenuButton',
  'DropdownButton',
  'SegmentedButton',
  'CircularProgressIndicator',
  'LinearProgressIndicator',
];

/// Folder that may define colours and shapes of its own.
const themeDir = 'lib/core/theme/';

final _bannedWidget = RegExp(
  r'(?<![\w.])(' + bannedMaterialWidgets.join('|') + r')\s*(?:<[^>()]*>)?\s*\(',
);
final _materialIcons = RegExp(r'\bIcons\.');
final _namedColors = RegExp(r'\bColors\.(?!transparent\b)\w+');
final _colorLiteral = RegExp(
  r'\bColor\s*\(\s*0x|\bColor\.from(?:ARGB|RGBO)\s*\(',
);
final _fontFamily = RegExp(r'\bfontFamily\s*:');
final _stockImport = RegExp(
  r'''package:flutter/(?:material|cupertino)\.dart''',
);

bool _isGenerated(String path) =>
    path.endsWith('.g.dart') ||
    path.endsWith('.freezed.dart') ||
    path.startsWith('lib/l10n/generated/');

/// Design-rule violations in `lib/` (ROADMAP 0.4.6): stock Material widgets,
/// Material icons, colour literals and font names outside the theme folder.
/// [sources] maps `lib/...` paths (posix) to their content.
List<String> designRuleProblems(Map<String, String> sources) {
  final problems = <String>[];
  for (final entry in sources.entries) {
    final path = entry.key;
    if (_isGenerated(path)) continue;
    final code = stripDartComments(entry.value);
    for (final m in _bannedWidget.allMatches(code)) {
      problems.add('$path: stock Material widget ${m[1]}; use the kit');
    }
    if (_materialIcons.hasMatch(code)) {
      problems.add('$path: Material Icons; use AppIcon / AppIcons');
    }
    if (_stockImport.hasMatch(code)) {
      problems.add('$path: imports package:flutter material/cupertino');
    }
    if (path.startsWith(themeDir)) continue;
    if (_namedColors.hasMatch(code)) {
      problems.add('$path: Colors.* constant; use theme tokens');
    }
    if (_colorLiteral.hasMatch(code)) {
      problems.add('$path: colour literal outside lib/core/theme');
    }
    if (_fontFamily.hasMatch(code)) {
      problems.add('$path: font family outside lib/core/theme');
    }
  }
  return problems..sort();
}
