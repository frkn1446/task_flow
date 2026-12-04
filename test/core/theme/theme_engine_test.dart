import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';

void main() {
  group('registry', () {
    test('five themes, each with light and dark', () {
      expect(appThemes.keys, AppThemeId.values);
      expect(appThemes, hasLength(5));
      for (final spec in appThemes.values) {
        expect(spec.isComplete, isTrue, reason: spec.id.name);
        expect(spec.light!.brightness, Brightness.light);
        expect(spec.dark!.brightness, Brightness.dark);
        expect(spec.light!.themeId, spec.id);
        expect(spec.dark!.themeId, spec.id);
        expect(spec.variant(Brightness.dark), same(spec.dark));
      }
    });

    test('theme ids match the settings choices', () {
      expect(AppThemeId.values.map((t) => t.id), AppSettings.theme.choices);
      expect(AppThemeId.fromId('gece'), AppThemeId.gece);
      expect(AppThemeId.fromId('unknown'), AppThemeId.sade);
    });

    test('an undesigned variant falls back to Sade', () {
      const spec = AppThemeSpec(id: AppThemeId.gece);
      expect(spec.isComplete, isFalse);
      expect(spec.variant(Brightness.light), isNull);
    });
  });

  group('approved light references (TOKENS.md)', () {
    test('Sade', () {
      final c = sadeLight.colors;
      expect(c.background, const Color(0xFFFFFFFF));
      expect(c.surfaceMuted, const Color(0xFFF3F4F6));
      expect(c.text, const Color(0xFF111318));
      expect(c.textSecondary, const Color(0xFF6B7280));
      expect(c.textFaint, const Color(0xFF9AA0A9));
      // The approved #B3B8C0 was derived up to 3:1 (DNT-16 item 7).
      expect(c.textGhost, isNot(const Color(0xFFB3B8C0)));
      expect(c.divider, const Color(0xFFECEDF0));
      expect(c.dividerRow, const Color(0xFFF1F2F4));
      expect(c.controlBorder, const Color(0xFFE3E5E8));
      expect(c.checkboxBorder, const Color(0xFFC9CDD3));
      expect(c.accentOptions, const [
        Color(0xFF3B6FF5),
        Color(0xFF0F766E),
        Color(0xFF7C3AED),
        Color(0xFFC2410C),
      ]);
      expect(c.timerCard, const Color(0xFF111318));
      expect(c.onTimerCardMuted, const Color(0xFFA7ABB4));
      expect(c.budgetFree, const Color(0xFFECEDF0));
      expect(c.fab, const Color(0xFF111318));
      expect(sadeLight.radii.card, 16);
      expect(sadeLight.radii.fab, 18);
      expect(sadeLight.structure.checkSize, 22);
      expect(sadeLight.fabShadow.single.blurRadius, 24);
      expect(sadeLight.fabShadow.single.offset, const Offset(0, 8));
      expect(sadeLight.cardShadow, isEmpty);
    });

    test('Belge', () {
      final c = belgeLight.colors;
      expect(c.background, const Color(0xFFFFFFFF));
      expect(c.surfaceMuted, const Color(0xFFF7F6F3));
      expect(c.text, const Color(0xFF37352F));
      expect(c.textSecondary, const Color(0xFF6F6E69));
      expect(c.textFaint, const Color(0xFF9B9A97));
      expect(c.divider, const Color(0xFFE9E9E7));
      expect(c.checkboxBorder, const Color(0xFFC7C6C3));
      expect(c.accentOptions, const [
        Color(0xFF2383E2),
        Color(0xFF37352F),
        Color(0xFFD9730D),
        Color(0xFF448361),
      ]);
      expect(c.tonals[0].background, const Color(0xFFDBEDDB));
      expect(c.tonals[0].text, const Color(0xFF1C3829));
      expect(c.tonals[1].background, const Color(0xFFFBE4E4));
      expect(c.tonals[2].background, const Color(0xFFE7F3F8));
      expect(c.tonals[3].background, const Color(0xFFFDECC8));
      expect(c.barBackground, const Color(0xFFFBFBFA));
      expect(belgeLight.radii.button, 6);
      expect(belgeLight.radii.chip, 4);
      expect(belgeLight.structure.checkRadius, 3);
      expect(belgeLight.structure.checkShape, CheckShape.square);
    });

    test('Gece (dark reference)', () {
      final c = geceDark.colors;
      expect(c.background, const Color(0xFF0D0E11));
      expect(c.surface, const Color(0xFF16181D));
      expect(c.surfaceMuted, const Color(0xFF121418));
      expect(c.text, const Color(0xFFE8E9ED));
      expect(c.textSecondary, const Color(0xFF8B8F99));
      expect(c.divider, const Color(0xFF23262D));
      expect(c.dividerRow, const Color(0xFF1C1F25));
      expect(c.controlBorder, const Color(0xFF2A2D35));
      expect(c.accentOptions, const [
        Color(0xFF8A8FFF),
        Color(0xFF4CC38A),
        Color(0xFFF2A65A),
        Color(0xFFE5E7EB),
      ]);
      expect(geceDark.typography.monoFamily, 'JetBrains Mono');
      expect(geceDark.structure.showTaskIds, isTrue);
      expect(geceDark.structure.showPriorityBars, isTrue);
    });

    test('Akış', () {
      final c = akisLight.colors;
      expect(c.background, const Color(0xFFFBFAF8));
      expect(c.text, const Color(0xFF1D1B20));
      expect(c.textSecondary, const Color(0xFF6E6A72));
      expect(c.textFaint, const Color(0xFFA9A4AD));
      expect(c.accentOptions, const [
        Color(0xFFF0603E),
        Color(0xFF5B7CFA),
        Color(0xFF1F8A5E),
        Color(0xFF1D1B20),
      ]);
      expect(c.tonals[0].background, const Color(0xFF5B7CFA));
      expect(c.tonals[1].background, const Color(0xFFF4D9CF));
      expect(c.tonals[2].background, const Color(0xFFCDEFE0));
      expect(c.tonals[3].background, const Color(0xFFFBE7B8));
      expect(akisLight.radii.fab, 28);
      expect(akisLight.structure.tabLayout, TabLayout.floating);
      expect(akisLight.cardShadow.single.blurRadius, 10);
      expect(akisLight.tabBarShadow.single.offset, const Offset(0, 6));
    });

    test('Pastel', () {
      final c = pastelLight.colors;
      expect(c.background, const Color(0xFFF6F3FA));
      expect(c.surface, const Color(0xFFFFFFFF));
      expect(c.text, const Color(0xFF24212F));
      expect(c.textSecondary, const Color(0xFF6C6880));
      expect(c.accentOptions, const [
        Color(0xFF7A5AF8),
        Color(0xFFE06A93),
        Color(0xFF2E9E83),
        Color(0xFFE0844A),
      ]);
      expect(c.tonals[0].background, const Color(0xFFE7E0F8));
      expect(c.tonals[1].background, const Color(0xFFDDF2E8));
      expect(c.tonals[2].background, const Color(0xFFFDE5D6));
      expect(c.tonals[3].background, const Color(0xFFE3EAFE));
      expect(c.tabIndicator, const Color(0xFFEEE8FC));
      expect(c.budgetFree, const Color(0xFFEFEAF8));
      expect(pastelLight.radii.card, inInclusiveRange(20, 24));
      expect(pastelLight.structure.buttonHeight, 46);
    });
  });

  group('fonts and type scale', () {
    test('families per theme', () {
      expect(sadeLight.typography.family, 'Inter');
      expect(belgeLight.typography.family, 'Inter');
      expect(geceLight.typography.family, 'Inter');
      expect(akisLight.typography.family, 'Manrope');
      expect(pastelLight.typography.family, 'Plus Jakarta Sans');
    });

    test('sizes follow TOKENS.md', () {
      expect(sadeLight.typography.display.fontSize, 30);
      expect(sadeLight.typography.display.fontWeight, FontWeight.w700);
      expect(sadeLight.typography.label.fontSize, 11);
      expect(sadeLight.typography.timerDigits.fontSize, 26);
      expect(belgeLight.typography.display.fontSize, 32);
      expect(belgeLight.typography.heading.fontSize, 18);
      expect(geceLight.typography.display.fontSize, 22);
      expect(geceLight.typography.body.fontSize, 14);
      expect(geceLight.typography.mono.fontSize, 11);
      expect(akisLight.typography.display.fontSize, 26);
      expect(akisLight.typography.display.fontWeight, FontWeight.w800);
      expect(pastelLight.typography.display.fontSize, 26);
      expect(pastelLight.typography.timerDigits.fontSize, 24);
    });

    test('numbers are tabular', () {
      for (final spec in appThemes.values) {
        expect(spec.light!.typography.meta.fontFeatures, isNotEmpty);
        expect(spec.light!.typography.timerDigits.fontFeatures, isNotEmpty);
      }
    });

    test('toTextTheme carries the scale into Material text styles', () {
      final text = akisLight.typography.toTextTheme();
      expect(text.headlineLarge!.fontFamily, 'Manrope');
      expect(text.bodyMedium!.fontSize, akisLight.typography.body.fontSize);
    });
  });

  group('structure differs by theme, not only by colour', () {
    test('row, header, tab, timer and budget layouts', () {
      final layouts = {
        for (final spec in appThemes.values)
          spec.id: (
            spec.light!.structure.rowLayout,
            spec.light!.structure.headerLayout,
            spec.light!.structure.tabLayout,
            spec.light!.structure.timerLayout,
            spec.light!.structure.budgetLayout,
          ),
      };
      expect(layouts[AppThemeId.sade], (
        RowLayout.hairline,
        HeaderLayout.dot,
        TabLayout.flat,
        TimerLayout.darkCard,
        BudgetLayout.segmentedBar,
      ));
      expect(layouts[AppThemeId.belge], (
        RowLayout.plain,
        HeaderLayout.collapsible,
        TabLayout.flat,
        TimerLayout.note,
        BudgetLayout.properties,
      ));
      expect(layouts[AppThemeId.gece], (
        RowLayout.hairlineTop,
        HeaderLayout.compact,
        TabLayout.flat,
        TimerLayout.bordered,
        BudgetLayout.strip,
      ));
      expect(layouts[AppThemeId.akis], (
        RowLayout.capsule,
        HeaderLayout.dot,
        TabLayout.floating,
        TimerLayout.card,
        BudgetLayout.barLine,
      ));
      expect(layouts[AppThemeId.pastel], (
        RowLayout.card,
        HeaderLayout.card,
        TabLayout.roundedTop,
        TimerLayout.tonal,
        BudgetLayout.ring,
      ));
    });

    test('spacing sits on the 4 px grid and touch size is 44', () {
      for (final spec in appThemes.values) {
        final s = spec.light!.space;
        for (final v in [s.xxs, s.xs, s.sm, s.md, s.lg, s.xl, s.xxl]) {
          expect(v % 4, 0);
        }
        expect(s.minTouch, greaterThanOrEqualTo(44));
        expect(s.pageGutter, inInclusiveRange(18, 22));
        expect(spec.light!.iconStroke, inInclusiveRange(1.8, 2.2));
        final m = spec.light!.motion;
        expect(m.fast.inMilliseconds, greaterThanOrEqualTo(150));
        expect(m.slow.inMilliseconds, lessThanOrEqualTo(400));
      }
    });

    test('dark variants are separately tuned, not inverted', () {
      for (final spec in appThemes.values) {
        final light = spec.light!.colors;
        final dark = spec.dark!.colors;
        expect(dark.background, isNot(const Color(0xFF000000)));
        expect(dark.surface, isNot(dark.background));
        expect(dark.background.computeLuminance(), lessThan(0.1));
        expect(light.background.computeLuminance(), greaterThan(0.7));
        expect(dark.accent, isNot(light.accent));
      }
    });
  });

  group('ThemeTokens', () {
    test('copyWith replaces only what is given', () {
      final changed = sadeLight.copyWith(iconStroke: 1.8);
      expect(changed.iconStroke, 1.8);
      expect(changed.colors, same(sadeLight.colors));
      expect(sadeLight.copyWith().typography, same(sadeLight.typography));
      final all = sadeLight.copyWith(
        themeId: AppThemeId.gece,
        brightness: Brightness.dark,
        colors: sadeDark.colors,
        typography: sadeDark.typography,
        space: const TokenSpacing(pageGutter: 18),
        radii: const TokenRadii(
          card: 8,
          sheet: 8,
          control: 8,
          fab: 8,
          button: 8,
        ),
        borders: const TokenBorders(hairline: 2),
        motion: const TokenMotion(fast: Duration(milliseconds: 200)),
        structure: geceDark.structure,
        listStyle: ListStyle.card,
        fabShadow: const [BoxShadow()],
        cardShadow: const [BoxShadow()],
        tabBarShadow: const [BoxShadow()],
        projectPalette: const [Color(0xFF000000)],
      );
      expect(all.themeId, AppThemeId.gece);
      expect(all.space.pageGutter, 18);
      expect(all.listStyle, ListStyle.card);
      expect(all.projectPalette, hasLength(1));
      expect(all.cardShadow, hasLength(1));
      expect(all.tabBarShadow, hasLength(1));
      expect(all.structure.showTaskIds, isTrue);
      expect(all.radii.cardRadius, BorderRadius.circular(8));
      expect(all.radii.pillRadius, BorderRadius.circular(999));
    });

    test('lerp swaps at the halfway point', () {
      expect(sadeLight.lerp(sadeDark, 0.2), same(sadeLight));
      expect(sadeLight.lerp(sadeDark, 0.5), same(sadeDark));
      expect(sadeLight.lerp(null, 1), same(sadeLight));
    });

    test('project palette has at least four colours', () {
      for (final spec in appThemes.values) {
        expect(spec.light!.projectPalette.length, greaterThanOrEqualTo(4));
        expect(spec.dark!.projectPalette.length, greaterThanOrEqualTo(4));
      }
    });
  });

  group('buildThemeData', () {
    test('carries tokens, colours and fonts into ThemeData', () {
      final theme = buildThemeData(akisLight);
      expect(theme.extension<ThemeTokens>(), same(akisLight));
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, akisLight.colors.background);
      expect(theme.colorScheme.primary, akisLight.colors.accent);
      expect(theme.colorScheme.onSurface, akisLight.colors.text);
      expect(theme.textTheme.bodyMedium!.fontFamily, 'Manrope');
      expect(theme.dividerColor, akisLight.colors.divider);
      expect(theme.splashFactory, NoSplash.splashFactory);
    });

    test('dark variant is a dark ThemeData', () {
      final theme = buildThemeData(sadeDark);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, sadeDark.colors.background);
    });

    testWidgets('context.tokens finds the tokens', (tester) async {
      late ThemeTokens found;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildThemeData(sadeLight),
          home: Builder(
            builder: (context) {
              found = context.tokens;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(found, same(sadeLight));
    });
  });

  group('providers', () {
    late AppDatabase db;
    late ProviderContainer container;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FixedClock(DateTime.utc(2026, 12))),
        ],
      );
    });
    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('defaults: Sade, follow the system, 100 % text', () {
      expect(container.read(selectedThemeIdProvider), AppThemeId.sade);
      expect(container.read(selectedThemeModeProvider), ThemeMode.system);
      expect(container.read(appTextScaleProvider), 1.0);
      expect(container.read(lightTokensProvider), same(sadeLight));
      expect(
        container.read(darkThemeDataProvider).extension<ThemeTokens>(),
        same(sadeDark),
      );
    });

    test(
      'settings drive theme, mode, accent, contrast and text size',
      () async {
        container
          ..listen(selectedThemeModeProvider, (_, _) {})
          ..listen(selectedThemeIdProvider, (_, _) {})
          ..listen(darkTokensProvider, (_, _) {})
          ..listen(appTextScaleProvider, (_, _) {});
        final store = container.read(settingsStoreProvider);
        await store.write(AppSettings.themeMode, 'dark');
        await store.write(AppSettings.theme, 'gece');
        await store.write(AppSettings.accent, 1);
        await store.write(AppSettings.highContrast, true);
        await store.write(AppSettings.textScale, 120);
        await pumpEventQueue();
        expect(container.read(selectedThemeModeProvider), ThemeMode.dark);
        expect(container.read(selectedThemeIdProvider), AppThemeId.gece);
        final tokens = container.read(darkTokensProvider);
        expect(tokens.themeId, AppThemeId.gece);
        expect(tokens.colors.accent, const Color(0xFF4CC38A));
        expect(tokens.colors.text, const Color(0xFFFFFFFF));
        expect(container.read(appTextScaleProvider), 1.2);
        await store.write(AppSettings.themeMode, 'light');
        await pumpEventQueue();
        expect(container.read(selectedThemeModeProvider), ThemeMode.light);
      },
    );
  });

  test('AMOLED makes the dark background pure black, light stays', () {
    for (final id in AppThemeId.values) {
      final dark = resolveTokens(id, Brightness.dark, amoled: true);
      expect(dark.colors.background, const Color(0xFF000000), reason: id.name);
      final plain = resolveTokens(id, Brightness.dark);
      expect(plain.colors.background, isNot(const Color(0xFF000000)));
      expect(
        resolveTokens(id, Brightness.light, amoled: true).colors.background,
        resolveTokens(id, Brightness.light).colors.background,
      );
    }
  });
}
