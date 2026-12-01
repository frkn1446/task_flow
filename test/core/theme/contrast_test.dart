import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/theme.dart';

/// Per-channel distance between two colours (0–255).
int _distance(Color a, Color b) {
  int channel(double v) => (v * 255).round();
  return [
    (channel(a.r) - channel(b.r)).abs(),
    (channel(a.g) - channel(b.g)).abs(),
    (channel(a.b) - channel(b.b)).abs(),
  ].reduce((x, y) => x > y ? x : y);
}

void main() {
  group('contrastRatio', () {
    test('known values', () {
      const black = Color(0xFF000000);
      const white = Color(0xFFFFFFFF);
      expect(contrastRatio(black, white), closeTo(21, 0.001));
      expect(contrastRatio(white, black), closeTo(21, 0.001));
      expect(contrastRatio(white, white), closeTo(1, 0.001));
      // #767676 on white is the classic 4.54:1 boundary.
      expect(
        contrastRatio(const Color(0xFF767676), white),
        closeTo(4.54, 0.01),
      );
    });
  });

  group('ensureContrast', () {
    const white = Color(0xFFFFFFFF);
    const ink = Color(0xFF101010);

    test('leaves a passing colour alone', () {
      const fine = Color(0xFF222222);
      expect(ensureContrast(fine, [white], darken: true), fine);
    });

    test('darkens the least amount needed and keeps the hue', () {
      const accent = Color(0xFF3B6FF5);
      final out = ensureContrast(accent, [white], darken: true);
      expect(contrastRatio(out, white), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(out, white), lessThan(4.6));
      expect(
        HSLColor.fromColor(out).hue,
        closeTo(HSLColor.fromColor(accent).hue, 1.5),
      );
    });

    test('lightens for dark backgrounds', () {
      const dim = Color(0xFF3A4A8A);
      final out = ensureContrast(dim, [ink], darken: false);
      expect(contrastRatio(out, ink), greaterThanOrEqualTo(4.5));
      expect(
        HSLColor.fromColor(out).lightness,
        greaterThan(HSLColor.fromColor(dim).lightness),
      );
    });

    test('satisfies several backgrounds at once', () {
      const accent = Color(0xFFF0603E);
      const page = Color(0xFFFBFAF8);
      final out = ensureContrast(accent, [white, page], darken: true);
      expect(contrastRatio(out, white), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(out, page), greaterThanOrEqualTo(4.5));
    });

    test('a custom ratio (large text, 3:1) moves less', () {
      const accent = Color(0xFFE0844A);
      final strict = ensureContrast(accent, [white], darken: true);
      final large = ensureContrast(
        accent,
        [white],
        darken: true,
        ratio: Contrast.large,
      );
      expect(contrastRatio(large, white), greaterThanOrEqualTo(3));
      expect(
        HSLColor.fromColor(large).lightness,
        greaterThan(HSLColor.fromColor(strict).lightness),
      );
    });

    test('can reach black or white when nothing else passes', () {
      const grey = Color(0xFF808080);
      final out = ensureContrast(
        grey,
        [const Color(0xFF000000)],
        darken: false,
        ratio: 21,
      );
      expect(contrastRatio(out, const Color(0xFF000000)), greaterThan(20));
    });
  });

  group('DNT-11 expected accentStrong values', () {
    // The auditor's examples: #3B6FF5→#376CF5, #2383E2→#1C77D2,
    // #F0603E→#DD3811, #E0844A→#BB5C20 (derived against white text).
    final cases = {
      'Sade': (sadeLight, const Color(0xFF376CF5)),
      'Belge': (belgeLight, const Color(0xFF1C77D2)),
      'Akış': (akisLight, const Color(0xFFDD3811)),
      'Pastel (orange option)': (
        pastelLight.withAccentIndex(3),
        const Color(0xFFBB5C20),
      ),
    };
    // ignore: cascade_invocations, the table is declared right above.
    cases.forEach((name, pair) {
      test(name, () {
        expect(
          _distance(pair.$1.colors.accentStrong, pair.$2),
          lessThanOrEqualTo(2),
        );
      });
    });

    test('reference accents are kept untouched in accent', () {
      expect(sadeLight.colors.accent, const Color(0xFF3B6FF5));
      expect(belgeLight.colors.accent, const Color(0xFF2383E2));
      expect(akisLight.colors.accent, const Color(0xFFF0603E));
      expect(pastelLight.colors.accent, const Color(0xFF7A5AF8));
      expect(geceDark.colors.accent, const Color(0xFF8A8FFF));
    });
  });

  group('contrast of every theme (DESIGN §6 rule 6, DNT-11)', () {
    final all = {
      for (final spec in appThemes.values) ...{
        '${spec.id.name} light': spec.light!,
        '${spec.id.name} dark': spec.dark!,
      },
    };

    // ignore: cascade_invocations, the table is declared right above.
    all.forEach((name, t) {
      final c = t.colors;
      void atLeast(String what, Color fg, Color bg, [double ratio = 4.5]) {
        expect(
          contrastRatio(fg, bg),
          greaterThanOrEqualTo(ratio),
          reason: '$name: $what (${contrastRatio(fg, bg).toStringAsFixed(2)})',
        );
      }

      test('$name: text', () {
        atLeast('text/background', c.text, c.background);
        atLeast('text/surface', c.text, c.surface);
        atLeast('text/surfaceMuted', c.text, c.surfaceMuted);
        atLeast('secondary/background', c.textSecondary, c.background);
        atLeast('secondary/surface', c.textSecondary, c.surface);
        atLeast('accentText/background', c.accentText, c.background);
        atLeast('accentText/surface', c.accentText, c.surface);
        atLeast(
          'onAccentStrong/accentStrong',
          c.onAccentStrong,
          c.accentStrong,
        );
        atLeast('onDanger/danger', c.onDanger, c.danger);
      });

      test('$name: timer card, buttons, bars', () {
        atLeast('onTimerCard', c.onTimerCard, c.timerCard);
        atLeast('onTimerCardMuted', c.onTimerCardMuted, c.timerCard);
        atLeast('timerCaption', c.timerCaption, c.timerCard);
        atLeast('onTimerButton', c.onTimerButton, c.timerButton);
        atLeast('tabActive', c.tabActive, c.barBackground);
        atLeast('tabInactive', c.tabInactive, c.barBackground);
        for (final (label, b) in [
          ('primary', c.primaryButton),
          ('secondary', c.secondaryButton),
        ]) {
          atLeast('$label button', b.foreground, b.fill);
        }
        atLeast(
          'soft button',
          c.softButton.foreground,
          c.softButton.fill.a == 0 ? c.background : c.softButton.fill,
        );
      });

      test('$name: graphics and glyphs reach 3:1', () {
        atLeast('accentGraphic/background', c.accentGraphic, c.background, 3);
        atLeast('accentGraphic/surface', c.accentGraphic, c.surface, 3);
        atLeast('onFab/fab', c.onFab, c.fab, 3);
        for (final accent in c.accentOptions) {
          // Each selectable accent has a contrast-safe form.
          final set = AccentSet.derive(
            accent: accent,
            background: c.background,
            surface: c.surface,
            ink: t.isDark ? c.background : c.text,
          );
          atLeast(
            'strong ${accent.toARGB32().toRadixString(16)}',
            set.text,
            c.background,
          );
        }
      });

      test('$name: tonal families', () {
        for (final (i, tone) in c.tonals.indexed) {
          // Akış' solid blue capsule only carries a white tick glyph (3:1).
          final glyphOnly = t.themeId == AppThemeId.akis && i == 0 && !t.isDark;
          final ratio = glyphOnly ? 3.0 : 4.5;
          atLeast('tonal $i text', tone.text, tone.background, ratio);
          atLeast('tonal $i muted', tone.muted, tone.background, ratio);
        }
      });
    });

    test('faded text colours are deliberately quiet', () {
      // textFaint / textGhost mark finished and upcoming items (D3); they
      // are not asked to reach 4.5:1 (documented in the 0.4 report).
      expect(
        contrastRatio(sadeLight.colors.textFaint, sadeLight.colors.background),
        lessThan(4.5),
      );
    });
  });

  group('derived variants', () {
    test('withAccentIndex swaps accent colours, keeps the rest', () {
      final changed = sadeLight.withAccentIndex(2);
      expect(changed.colors.accent, const Color(0xFF7C3AED));
      expect(changed.colors.background, sadeLight.colors.background);
      expect(
        contrastRatio(changed.colors.accentStrong, const Color(0xFFFFFFFF)),
        greaterThanOrEqualTo(4.5),
      );
      expect(changed.colors.primaryButton.fill, changed.colors.accentStrong);
      expect(changed.colors.tabActive, changed.colors.accentText);
      expect(
        sadeLight.withAccentIndex(9).colors.accent,
        const Color(0xFFC2410C),
      );
    });

    test('accent change moves the Gece add button (accent fill)', () {
      final changed = geceDark.withAccentIndex(1);
      expect(changed.colors.fab, changed.colors.accent);
    });

    test('withHighContrast strengthens text and lines', () {
      for (final base in [sadeLight, sadeDark, geceDark, akisLight]) {
        final high = base.withHighContrast();
        final c = high.colors;
        final extreme = base.isDark
            ? const Color(0xFFFFFFFF)
            : const Color(0xFF000000);
        expect(c.text, extreme);
        expect(c.textSecondary, extreme);
        expect(c.controlBorder, base.colors.textSecondary);
        expect(contrastRatio(c.text, c.background), greaterThanOrEqualTo(7));
        expect(high.borders.hairline, greaterThan(base.borders.hairline));
        expect(high.typography.body.color, extreme);
        expect(high.typography.meta.color, extreme);
        expect(c.accent, base.colors.accentText);
      }
    });

    test('resolveTokens applies accent index and high contrast', () {
      final tokens = resolveTokens(
        AppThemeId.pastel,
        Brightness.dark,
        accentIndex: 1,
        highContrast: true,
      );
      expect(tokens.themeId, AppThemeId.pastel);
      expect(tokens.colors.text, const Color(0xFFFFFFFF));
      expect(
        resolveTokens(AppThemeId.belge, Brightness.light),
        same(belgeLight),
      );
    });
  });
}
