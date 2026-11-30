import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/fonts.dart';

import '../../support/ttf_cmap.dart';

/// Turkish letters plus common UI punctuation used in the ARB texts.
const _requiredCharacters = 'çÇğĞıİöÖşŞüÜ…·–’';

double _textWidth(String family, FontWeight weight, {double? wght}) {
  final painter = TextPainter(
    text: TextSpan(
      text: 'Hamburgefonstiv Ğİş',
      style: TextStyle(
        fontFamily: family,
        fontSize: 40,
        fontWeight: weight,
        fontVariations: wght == null ? null : [FontVariation('wght', wght)],
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (final font in AppFont.values) {
      final loader = FontLoader(font.family)
        ..addFont(rootBundle.load(font.asset));
      await loader.load();
    }
  });

  group('embedded fonts', () {
    test('the six DESIGN §6 families are registered', () {
      expect(AppFont.values.map((f) => f.family), [
        'Inter',
        'Nunito',
        'Roboto',
        'Source Serif 4',
        'JetBrains Mono',
        'Caveat',
      ]);
    });

    test('every font is declared in pubspec.yaml with its licence', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      for (final font in AppFont.values) {
        expect(pubspec, contains('- family: ${font.family}\n'));
        expect(pubspec, contains('- asset: ${font.asset}\n'));
        expect(pubspec, contains('- ${font.licenseAsset}\n'));
      }
    });

    for (final font in AppFont.values) {
      group(font.family, () {
        test('is a TrueType file covering Turkish characters', () async {
          final data = await rootBundle.load(font.asset);
          expect(data.getUint32(0), 0x00010000, reason: 'TrueType header');
          final codePoints = cmapCodePoints(data);
          for (final rune in _requiredCharacters.runes) {
            expect(
              codePoints,
              contains(rune),
              reason: 'missing ${String.fromCharCode(rune)}',
            );
          }
        });

        test('licence is the SIL Open Font License 1.1', () async {
          final text = await rootBundle.loadString(font.licenseAsset);
          expect(text, contains('SIL Open Font License, Version 1.1'));
        });

        test('renders with real metrics, not the test fallback font', () {
          final fallback = _textWidth('NoSuchFont', FontWeight.w400);
          expect(_textWidth(font.family, FontWeight.w400), isNot(fallback));
        });

        test('FontWeight drives the variable wght axis', () {
          final bold = _textWidth(font.family, FontWeight.w700);
          expect(
            bold,
            _textWidth(font.family, FontWeight.w400, wght: 700),
            reason: 'w700 should equal an explicit wght=700 variation',
          );
          if (!font.monospace) {
            // Proportional fonts get wider when bolder; monospace keeps the
            // advance width, so only the equality above applies to them.
            expect(bold, isNot(_textWidth(font.family, FontWeight.w400)));
          }
        });
      });
    }
  });

  test('font licences are added to the licence registry', () async {
    final entries = await fontLicenseEntries(rootBundle).toList();
    expect(
      entries.expand((e) => e.packages),
      AppFont.values.map((f) => f.family),
    );
    for (final entry in entries) {
      expect(entry.paragraphs, isNotEmpty);
    }

    registerFontLicenses();
    final registered = await LicenseRegistry.licenses.toList();
    expect(
      registered.expand((e) => e.packages),
      containsAll(AppFont.values.map((f) => f.family)),
    );
  });
}
