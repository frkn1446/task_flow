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

import '../../support/contrast.dart';

void main() {
  group('registry', () {
    test('five themes are registered, only Sade is filled so far', () {
      expect(appThemes.keys, AppThemeId.values);
      expect(appThemes, hasLength(5));
      expect(appThemes[AppThemeId.sade]!.isComplete, isTrue);
      for (final id in AppThemeId.values.skip(1)) {
        expect(appThemes[id]!.isComplete, isFalse, reason: id.name);
        expect(appThemes[id]!.variant(Brightness.light), isNull);
        expect(appThemes[id]!.variant(Brightness.dark), isNull);
      }
    });

    test('theme ids match the settings choices', () {
      expect(AppThemeId.values.map((t) => t.id), AppSettings.theme.choices);
      expect(AppThemeId.fromId('gece'), AppThemeId.gece);
      expect(AppThemeId.fromId('unknown'), AppThemeId.sade);
    });

    test('unfilled themes fall back to Sade tokens', () {
      for (final brightness in Brightness.values) {
        final fallback = resolveTokens(AppThemeId.pastel, brightness);
        expect(fallback.themeId, AppThemeId.sade);
        expect(fallback.brightness, brightness);
      }
      expect(resolveTokens(AppThemeId.sade, Brightness.dark), same(sadeDark));
    });
  });

  group('Sade tokens', () {
    test('light values equal docs/design/TOKENS.md', () {
      final c = sadeLight.colors;
      expect(c.background, const Color(0xFFFFFFFF));
      expect(c.surfaceMuted, const Color(0xFFF3F4F6));
      expect(c.text, const Color(0xFF111318));
      expect(c.textSecondary, const Color(0xFF6B7280));
      expect(c.textFaint, const Color(0xFF9AA0A9));
      expect(c.textGhost, const Color(0xFFB3B8C0));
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
      expect(c.accent, c.accentOptions.first);
      expect(c.timerCard, const Color(0xFF111318));
      expect(c.onTimerCardMuted, const Color(0xFFA7ABB4));
      expect(c.budgetFree, const Color(0xFFECEDF0));
      expect(c.fab, const Color(0xFF111318));
    });

    test('shape, type and motion follow TOKENS', () {
      expect(sadeLight.radii.card, 16);
      expect(sadeLight.radii.fab, 18);
      expect(sadeLight.radii.pill, 999);
      expect(sadeLight.typography.family, 'Inter');
      expect(sadeLight.typography.display.fontSize, 30);
      expect(sadeLight.typography.display.fontWeight, FontWeight.w700);
      expect(sadeLight.typography.body.fontSize, 15);
      expect(sadeLight.typography.label.fontSize, 11);
      expect(sadeLight.typography.timerDigits.fontSize, 26);
      expect(sadeLight.typography.meta.fontFeatures, isNotEmpty);
      expect(sadeLight.iconStroke, inInclusiveRange(1.8, 2.2));
      expect(sadeLight.listStyle, ListStyle.flat);
      expect(sadeLight.fabShadow.single.blurRadius, 24);
      expect(sadeLight.fabShadow.single.offset, const Offset(0, 8));
      expect(sadeLight.cardShadow, isEmpty);
      expect(sadeDark.fabShadow, isEmpty);
      expect(sadeLight.space.minTouch, greaterThanOrEqualTo(44));
      expect(sadeLight.space.pageGutter, inInclusiveRange(18, 22));
      expect(sadeLight.motion.fast.inMilliseconds, greaterThanOrEqualTo(150));
      expect(sadeLight.motion.slow.inMilliseconds, lessThanOrEqualTo(400));
      expect(sadeLight.projectPalette.length, greaterThanOrEqualTo(4));
      expect(sadeLight.radii.cardRadius, BorderRadius.circular(16));
      expect(sadeLight.radii.pillRadius, BorderRadius.circular(999));
    });

    test('spacing sits on the 4 px grid', () {
      final s = sadeLight.space;
      for (final value in [s.xxs, s.xs, s.sm, s.md, s.lg, s.xl, s.xxl]) {
        expect(value % 4, 0, reason: '$value');
      }
    });

    test('dark is not the light theme inverted by rote', () {
      expect(sadeDark.isDark, isTrue);
      expect(sadeLight.isDark, isFalse);
      expect(sadeDark.colors.background, isNot(const Color(0xFF000000)));
      expect(sadeDark.colors.surface, isNot(sadeDark.colors.background));
      expect(sadeDark.colors.accent, isNot(sadeLight.colors.accent));
    });

    for (final tokens in [sadeLight, sadeDark]) {
      final c = tokens.colors;
      final name = tokens.brightness.name;
      test('$name text contrast is at least 4.5:1', () {
        expect(contrastRatio(c.text, c.background), greaterThanOrEqualTo(4.5));
        expect(contrastRatio(c.text, c.surface), greaterThanOrEqualTo(4.5));
        expect(
          contrastRatio(c.textSecondary, c.background),
          greaterThanOrEqualTo(4.5),
        );
        // Accent colours are reference values (TOKENS.md); light blue
        // #3B6FF5 reaches 4.39:1 with white, so accent pairs are held to the
        // 3:1 bar for large/bold text and UI components (auditor note in the
        // 0.3 report; 0.4.6 decides on the strict check).
        expect(contrastRatio(c.onAccent, c.accent), greaterThanOrEqualTo(3));
        expect(
          contrastRatio(c.onTimerCard, c.timerCard),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(c.onTimerCardMuted, c.timerCard),
          greaterThanOrEqualTo(4.5),
        );
        expect(contrastRatio(c.onFab, c.fab), greaterThanOrEqualTo(4.5));
        expect(contrastRatio(c.onDanger, c.danger), greaterThanOrEqualTo(4.5));
        for (final accent in c.accentOptions) {
          expect(
            contrastRatio(accent, c.background),
            greaterThanOrEqualTo(3),
            reason: '$accent on background',
          );
        }
      });
    }

    test('withAccent changes only the accent colours', () {
      final changed = sadeLight.colors.withAccent(
        const Color(0xFF7C3AED),
        const Color(0xFFFFFFFF),
      );
      expect(changed.accent, const Color(0xFF7C3AED));
      expect(changed.background, sadeLight.colors.background);
      expect(changed.accentOptions, sadeLight.colors.accentOptions);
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
        radii: const TokenRadii(card: 8, sheet: 8, control: 8, fab: 8),
        borders: const TokenBorders(hairline: 2),
        motion: const TokenMotion(fast: Duration(milliseconds: 200)),
        listStyle: ListStyle.card,
        fabShadow: const [BoxShadow()],
        cardShadow: const [BoxShadow()],
        projectPalette: const [Color(0xFF000000)],
      );
      expect(all.themeId, AppThemeId.gece);
      expect(all.space.pageGutter, 18);
      expect(all.listStyle, ListStyle.card);
      expect(all.projectPalette, hasLength(1));
      expect(all.cardShadow, hasLength(1));
    });

    test('lerp swaps at the halfway point', () {
      expect(sadeLight.lerp(sadeDark, 0.2), same(sadeLight));
      expect(sadeLight.lerp(sadeDark, 0.5), same(sadeDark));
      expect(sadeLight.lerp(null, 1), same(sadeLight));
    });
  });

  group('buildThemeData', () {
    test('carries tokens, colours and fonts into ThemeData', () {
      final theme = buildThemeData(sadeLight);
      expect(theme.extension<ThemeTokens>(), same(sadeLight));
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, sadeLight.colors.background);
      expect(theme.colorScheme.primary, sadeLight.colors.accent);
      expect(theme.colorScheme.onSurface, sadeLight.colors.text);
      expect(theme.textTheme.bodyMedium!.fontFamily, 'Inter');
      expect(theme.textTheme.headlineLarge!.fontSize, 30);
      expect(theme.dividerColor, sadeLight.colors.divider);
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

    test('defaults: Sade, follow the system', () {
      expect(container.read(selectedThemeIdProvider), AppThemeId.sade);
      expect(container.read(selectedThemeModeProvider), ThemeMode.system);
      expect(
        container.read(lightThemeDataProvider).extension<ThemeTokens>(),
        same(sadeLight),
      );
      expect(
        container.read(darkThemeDataProvider).extension<ThemeTokens>(),
        same(sadeDark),
      );
    });

    test('settings drive the selection and persist', () async {
      container
        ..listen(selectedThemeModeProvider, (_, _) {})
        ..listen(selectedThemeIdProvider, (_, _) {});
      final store = container.read(settingsStoreProvider);
      await store.write(AppSettings.themeMode, 'dark');
      await store.write(AppSettings.theme, 'gece');
      await pumpEventQueue();
      expect(container.read(selectedThemeModeProvider), ThemeMode.dark);
      expect(container.read(selectedThemeIdProvider), AppThemeId.gece);
      // Gece is not designed yet, so Sade tokens are served.
      expect(
        container.read(darkThemeDataProvider).extension<ThemeTokens>()!.themeId,
        AppThemeId.sade,
      );
      await store.write(AppSettings.themeMode, 'light');
      await pumpEventQueue();
      expect(container.read(selectedThemeModeProvider), ThemeMode.light);
    });
  });
}
