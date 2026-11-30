import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _readArb(String name) =>
    jsonDecode(File('lib/l10n/$name').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _messageKeys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

void main() {
  final tr = _readArb('app_tr.arb');
  final en = _readArb('app_en.arb');

  test('locales are declared', () {
    expect(tr['@@locale'], 'tr');
    expect(en['@@locale'], 'en');
  });

  test('English skeleton has exactly the Turkish keys', () {
    expect(_messageKeys(en), _messageKeys(tr));
  });

  test('every Turkish message has a description', () {
    for (final key in _messageKeys(tr)) {
      final meta = tr['@$key'] as Map<String, dynamic>?;
      expect(meta?['description'], isA<String>(), reason: key);
    }
  });
}
