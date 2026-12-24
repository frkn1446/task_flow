import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';

import '../today/today_support.dart';

/// The appearance settings of DECISIONS C32 (DNT-31): density, corners,
/// list style, week start and clock.
void main() {
  group('tokens', () {
    ThemeTokens tokens(
      AppThemeId id, {
      String density = 'comfortable',
      String corners = 'theme',
      String listStyle = 'theme',
    }) => resolveTokens(
      id,
      Brightness.light,
      density: density,
      corners: corners,
      listStyle: listStyle,
    );

    test('the defaults leave every theme as it is', () {
      for (final id in AppThemeId.values) {
        final plain = resolveTokens(id, Brightness.light);
        final same = tokens(id);
        expect(same.space.rowPaddingV, plain.space.rowPaddingV);
        expect(same.radii.card, plain.radii.card);
        expect(same.structure.rowLayout, plain.structure.rowLayout);
      }
    });

    test('compact takes air out, not touch size', () {
      final roomy = tokens(AppThemeId.sade);
      final tight = tokens(AppThemeId.sade, density: 'compact');
      expect(tight.space.rowPaddingV, lessThan(roomy.space.rowPaddingV));
      expect(tight.space.sectionGap, lessThan(roomy.space.sectionGap));
      expect(tight.space.cardPadding, lessThan(roomy.space.cardPadding));
      expect(tight.space.minTouch, roomy.space.minTouch);
    });

    test('corners', () {
      final sharp = tokens(AppThemeId.pastel, corners: 'sharp');
      final round = tokens(AppThemeId.belge, corners: 'round');
      expect(sharp.radii.card, 4);
      expect(sharp.radii.button, 4);
      expect(round.radii.card, 22);
      expect(round.radii.chip, 999);
    });

    test('tall blocks are never full pills', () {
      for (final id in AppThemeId.values) {
        for (final corners in ['theme', 'sharp', 'round']) {
          final radii = tokens(id, corners: corners).radii;
          expect(radii.block, lessThanOrEqualTo(12), reason: id.name);
          expect(radii.block, lessThanOrEqualTo(radii.chip));
        }
      }
    });

    test('list style', () {
      for (final id in AppThemeId.values) {
        expect(
          tokens(id, listStyle: 'cards').structure.rowLayout,
          RowLayout.card,
        );
        final lined = tokens(id, listStyle: 'lines').structure;
        expect(
          lined.rowLayout,
          anyOf(RowLayout.hairline, RowLayout.hairlineTop),
          reason: id.name,
        );
        // The large timeline check does not belong to an ordinary row.
        expect(lined.checkSize, lessThanOrEqualTo(24), reason: id.name);
      }
      // Gece keeps its own line, above the row.
      expect(
        tokens(AppThemeId.gece, listStyle: 'lines').structure.rowLayout,
        RowLayout.hairlineTop,
      );
    });
  });

  Future<TodayApp> openToday(WidgetTester tester) => TodayApp.open(
    tester,
    seed: (a) async {
      await a.routines.create(
        title: 'Su iç',
        kind: RoutineKind.single,
        startDate: testDay.addDays(-5),
        estimateMin: 5,
        timeMode: TimeMode.exact,
        exactTime: 19 * 60 + 40,
      );
    },
  );

  Future<void> set(TodayApp today, SettingDef<String> def, String value) async {
    unawaited(
      today.app.container.read(settingsStoreProvider).write(def, value),
    );
    await today.tester.pumpAndSettle();
  }

  testWidgets('Ayarlar → Görünüm lists the five new settings', (tester) async {
    final today = await TodayApp.open(
      tester,
      location: '/settings/advanced',
      size: const Size(400, 2000),
    );
    expect(today.topLocation, '/settings/advanced');
    for (final title in [
      'Yoğunluk',
      'Köşe yuvarlaklığı',
      'Liste stili',
      'Hafta başlangıcı',
      'Saat biçimi',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    await tester.tap(find.text('Yoğunluk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sıkı'));
    await tester.pumpAndSettle();
    expect(
      today.app.container.read(settingProvider(AppSettings.density)),
      'compact',
    );
  });

  testWidgets('compact rows are lower', (tester) async {
    final today = await openToday(tester);
    final roomy = tester.getSize(find.byType(TaskRow)).height;
    await set(today, AppSettings.density, 'compact');
    expect(tester.getSize(find.byType(TaskRow)).height, lessThan(roomy));
  });

  testWidgets('the 12-hour clock reaches the Today screen', (tester) async {
    final today = await openToday(tester);
    expect(find.textContaining('19:40'), findsWidgets);
    await set(today, AppSettings.clockFormat, 'h12');
    expect(find.textContaining('ÖS 7:40'), findsWidgets);
    expect(find.textContaining('19:40'), findsNothing);
  });

  testWidgets('the calendar and the date picker start on the chosen day', (
    tester,
  ) async {
    final today = await TodayApp.open(tester, location: '/calendar');
    double left(String text) => tester.getTopLeft(find.text(text).first).dx;
    expect(left('Pzt'), lessThan(left('Paz')));
    await set(today, AppSettings.weekStart, 'sunday');
    expect(left('Paz'), lessThan(left('Pzt')));
    // December 2026 starts on a Tuesday: Sunday 29 November leads the grid.
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('cal-cell-2026-11-29'))).dx,
      lessThan(
        tester.getTopLeft(find.byKey(const ValueKey('cal-cell-2026-11-30'))).dx,
      ),
    );

    unawaited(
      showAppDatePicker(
        tester.element(find.byType(Scaffold).first),
        today: testDay,
      ),
    );
    await tester.pumpAndSettle();
    final sheet = find.byType(DatePickerSheet);
    double inSheet(String text) => tester
        .getTopLeft(find.descendant(of: sheet, matching: find.text(text)))
        .dx;
    expect(inSheet('Paz'), lessThan(inSheet('Pzt')));
    // Tuesday the 1st sits in the third column.
    expect(inSheet('1'), closeTo(inSheet('Sal'), 20));
  });
}
