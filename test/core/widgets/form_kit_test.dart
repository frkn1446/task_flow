import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/widgets.dart';

import '../../support/kit_harness.dart';

Finder spoken(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
);

void main() {
  group('Turkish letter case', () {
    test('upper-cases i and ı the Turkish way', () {
      expect(upperTr('aktif'), 'AKTİF');
      expect(upperTr('vakit kalırsa'), 'VAKİT KALIRSA');
      expect(upperTr('Arşiv'), 'ARŞİV');
      expect(upperTr('Bir gün'), 'BİR GÜN');
      expect(upperTr('ığdır'), 'IĞDIR');
    });

    test('lower-cases I and İ the Turkish way', () {
      expect(lowerTr('AKTİF'), 'aktif');
      expect(lowerTr('IĞDIR'), 'ığdır');
      expect(lowerTr('Çiçek'), 'çiçek');
    });

    testWidgets('Sade section headers keep the dot on the İ', (tester) async {
      await pumpKit(tester, sadeLight, const SectionHeader('Aktif'));
      expect(find.text('AKTİF'), findsOneWidget);
    });
  });

  for (final (name, tokens) in allVariants) {
    group('form components — $name', () {
      testWidgets('AppTextField shows label, text and error', (tester) async {
        final controller = TextEditingController(text: 'Tez');
        addTearDown(controller.dispose);
        await pumpKit(
          tester,
          tokens,
          AppTextField(
            controller: controller,
            label: 'Ad',
            errorText: 'Gerekli',
          ),
        );
        expect(find.text('Ad'), findsOneWidget);
        expect(find.text('Tez'), findsOneWidget);
        expect(find.text('Gerekli'), findsOneWidget);
        expect(
          tester.getSize(find.byType(TextField)).height,
          lessThanOrEqualTo(tokens.space.minTouch),
        );
        final box = tester.getSize(
          find
              .ancestor(
                of: find.byType(TextField),
                matching: find.byType(Container),
              )
              .first,
        );
        expect(box.height, greaterThanOrEqualTo(tokens.space.minTouch));
      });

      testWidgets('ChoiceRow marks the selection and reports taps', (
        tester,
      ) async {
        String? tapped;
        await pumpKit(
          tester,
          tokens,
          ChoiceRow<String>(
            label: 'Tür',
            choices: const [Choice('a', 'Sıralı'), Choice('b', 'Serbest')],
            selected: 'a',
            onChanged: (value) => tapped = value,
          ),
        );
        final chips = tester
            .widgetList<AppChip>(find.byType(AppChip))
            .map((c) => (c.label, c.accent))
            .toList();
        expect(chips, [('Sıralı', true), ('Serbest', false)]);
        await tester.tap(find.text('Serbest'));
        expect(tapped, 'b');
      });

      testWidgets('ColorSwatchRow shows every palette colour', (tester) async {
        int? picked;
        await pumpKit(
          tester,
          tokens,
          ColorSwatchRow(
            label: 'Renk',
            selected: 2,
            colorLabel: (n) => 'Renk $n',
            onChanged: (i) => picked = i,
          ),
        );
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is Semantics &&
                (w.properties.label ?? '').startsWith('Renk ') &&
                w.properties.label != 'Renk',
          ),
          findsNWidgets(tokens.projectPalette.length),
        );
        expect(find.byType(AppIcon), findsOneWidget); // the check on #3
        await tester.tap(spoken('Renk 6'));
        expect(picked, 5);
      });
    });
  }

  group('date picker', () {
    final today = LogicalDate(2026, 12, 1);

    Future<DatePick?> open(
      WidgetTester tester, {
      required Future<void> Function() interact,
      LogicalDate? initial,
      bool allowClear = true,
    }) async {
      DatePick? result;
      var closed = false;
      await pumpKit(
        tester,
        sadeLight,
        Builder(
          builder: (context) => AppButton(
            label: 'Aç',
            onPressed: () async {
              result = await showAppDatePicker(
                context,
                today: today,
                initial: initial,
                allowClear: allowClear,
              );
              closed = true;
            },
          ),
        ),
      );
      await tester.tap(find.text('Aç'));
      await tester.pumpAndSettle();
      await interact();
      await tester.pumpAndSettle();
      if (!closed) {
        // Still open: dismiss to read the outcome.
        await tester.tapAt(const Offset(200, 20));
        await tester.pumpAndSettle();
      }
      return result;
    }

    testWidgets('starts on the month of the initial date, Monday first', (
      tester,
    ) async {
      await open(
        tester,
        initial: LogicalDate(2027, 3, 9),
        interact: () async {
          expect(find.text('Mart 2027'), findsOneWidget);
          final labels = [
            for (final day in ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'])
              tester.getTopLeft(find.text(day)).dx,
          ];
          expect(labels, [...labels]..sort());
          expect(find.text('Tarih seç'), findsOneWidget);
          // 1 March 2027 is a Monday: the "1" sits under "Pzt".
          expect(
            tester.getCenter(find.text('1').first).dx,
            closeTo(tester.getCenter(find.text('Pzt')).dx, 2),
          );
        },
      );
    });

    testWidgets('picking a day returns it', (tester) async {
      final result = await open(
        tester,
        interact: () async {
          await tester.tap(find.text('15'));
        },
      );
      expect(result!.date, LogicalDate(2026, 12, 15));
    });

    testWidgets('months step forward and back over a year end', (tester) async {
      final result = await open(
        tester,
        interact: () async {
          await tester.tap(spoken('Sonraki ay'));
          await tester.pumpAndSettle();
          expect(find.text('Ocak 2027'), findsOneWidget);
          await tester.tap(spoken('Sonraki ay'));
          await tester.tap(spoken('Önceki ay'));
          await tester.tap(spoken('Önceki ay'));
          await tester.pumpAndSettle();
          expect(find.text('Aralık 2026'), findsOneWidget);
          await tester.tap(spoken('Önceki ay'));
          await tester.pumpAndSettle();
          expect(find.text('Kasım 2026'), findsOneWidget);
          await tester.tap(find.text('30'));
        },
      );
      expect(result!.date, LogicalDate(2026, 11, 30));
    });

    testWidgets('months have the right number of days', (tester) async {
      await open(
        tester,
        initial: LogicalDate(2028, 2, 10),
        interact: () async {
          expect(find.text('Şubat 2028'), findsOneWidget);
          expect(find.text('29'), findsOneWidget); // leap year
          expect(find.text('30'), findsNothing);
          await tester.tap(spoken('Sonraki ay'));
          await tester.pumpAndSettle();
          expect(find.text('31'), findsOneWidget);
        },
      );
    });

    testWidgets('Bugün picks today, Temizle clears', (tester) async {
      final todayResult = await open(
        tester,
        initial: LogicalDate(2027, 5, 5),
        interact: () async {
          await tester.tap(find.text('Bugün'));
        },
      );
      expect(todayResult!.date, today);

      final cleared = await open(
        tester,
        initial: LogicalDate(2027, 5, 5),
        interact: () async {
          await tester.tap(find.text('Temizle'));
        },
      );
      expect(cleared, isNotNull);
      expect(cleared!.date, isNull);
    });

    testWidgets('dismissing gives no result; clearing can be switched off', (
      tester,
    ) async {
      final result = await open(
        tester,
        allowClear: false,
        interact: () async => expect(find.text('Temizle'), findsNothing),
      );
      expect(result, isNull);
    });

    testWidgets('the selected day is highlighted', (tester) async {
      await open(
        tester,
        initial: LogicalDate(2026, 12, 9),
        interact: () async {
          final selected = tester
              .widgetList<Semantics>(find.byType(Semantics))
              .where((s) => s.properties.selected ?? false)
              .map((s) => s.properties.label)
              .toList();
          expect(selected, ['9']);
        },
      );
    });
  });
}
