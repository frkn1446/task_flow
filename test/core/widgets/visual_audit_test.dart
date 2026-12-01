import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/settings/presentation/gallery/kit_sheet.dart';

import '../../support/kit_harness.dart';

/// Regression tests for the 0.4 visual audit (DNT-16, ROADMAP 0.4.7).
void main() {
  /// Every theme × brightness × accent × high-contrast combination.
  final combos = <(String, ThemeTokens)>[
    for (final spec in appThemes.values)
      for (final dark in [false, true])
        for (var accent = 0; accent < 4; accent++)
          for (final hc in [false, true])
            (
              '${spec.id.name}/${dark ? 'dark' : 'light'}/a$accent'
                  '${hc ? '/hc' : ''}',
              resolveTokens(
                spec.id,
                dark ? Brightness.dark : Brightness.light,
                accentIndex: accent,
                highContrast: hc,
              ),
            ),
  ];

  group('(1) shadows are real blurred shadows', () {
    testWidgets('kit tests draw blurred shadows, not hard blocks', (
      tester,
    ) async {
      expect(debugDisableShadows, isTrue); // flutter_test default
      await pumpKit(tester, sadeLight, const SizedBox());
      expect(debugDisableShadows, isFalse);
    });

    test('every theme shadow has a blur', () {
      for (final (name, t) in allVariants) {
        for (final shadow in [
          ...t.fabShadow,
          ...t.cardShadow,
          ...t.tabBarShadow,
        ]) {
          expect(shadow.blurRadius, greaterThan(0), reason: name);
        }
      }
    });
  });

  group('(2) text on filled surfaces', () {
    test('every filled button label reaches 4.5:1 (sets x accents x HC)', () {
      for (final (name, t) in combos) {
        final c = t.colors;
        final filled = <String, (Color, Color)>{
          'primary': (c.primaryButton.foreground, c.primaryButton.fill),
          'secondary': (c.secondaryButton.foreground, c.secondaryButton.fill),
          'danger': (c.onDanger, c.danger),
          'timer button': (c.onTimerButton, c.timerButton),
        };
        for (final MapEntry(:key, value: (fg, fill)) in filled.entries) {
          expect(
            contrastRatio(fg, fill),
            greaterThanOrEqualTo(Contrast.text),
            reason: '$name $key',
          );
        }
        if (c.softButton.fill.a > 0) {
          expect(
            contrastRatio(c.softButton.foreground, c.softButton.fill),
            greaterThanOrEqualTo(Contrast.text),
            reason: '$name soft',
          );
        }
      }
    });

    test('the label colour on an accent fill is the better of white / ink', () {
      const white = Color(0xFFFFFFFF);
      for (final (name, t) in combos) {
        final c = t.colors;
        final chosen = contrastRatio(c.onAccentStrong, c.accentStrong);
        final alt = contrastRatio(
          c.onAccentStrong == white ? c.background : white,
          c.accentStrong,
        );
        // Never pick the weaker of the two unless both pass anyway.
        expect(chosen >= alt || chosen >= Contrast.text, isTrue, reason: name);
      }
    });
  });

  group('(3) buttons of every kind have the same height', () {
    for (final (name, t) in allVariants) {
      testWidgets(name, (tester) async {
        final heights = <double>[];
        for (final kind in ButtonKind.values) {
          await pumpKit(
            tester,
            t,
            AppButton(label: 'Vazgeç', onPressed: () {}, kind: kind),
          );
          heights.add(tester.getSize(find.byType(AppButton)).height);
        }
        expect(heights.toSet(), hasLength(1), reason: '$heights');
      });
    }

    testWidgets('the gallery shows no small danger button', (tester) async {
      await pumpKit(tester, sadeLight, const KitSheet(), height: 2600);
      final buttons = tester
          .widgetList<AppButton>(find.byType(AppButton))
          .where((b) => b.kind == ButtonKind.danger);
      expect(buttons, isNotEmpty);
      expect(buttons.every((b) => !b.small), isTrue);
    });
  });

  group('(4) running timer digits are readable', () {
    for (final (name, t) in allVariants) {
      testWidgets(name, (tester) async {
        await pumpKit(
          tester,
          t,
          TimerCard(
            title: 'Görev',
            caption: 'Tez · çalışıyor',
            remaining: '18:42',
            running: true,
            taskId: 'TEZ-12',
            onToggle: () {},
          ),
        );
        // The digits are inside "18:42" or "18:42 kaldı".
        final digits = tester.widget<Text>(find.textContaining('18:42').first);
        expect(
          contrastRatio(digits.style!.color!, t.colors.timerCard),
          greaterThanOrEqualTo(Contrast.text),
          reason: name,
        );
      });
    }
  });

  group('(5) timeline order and upcoming capsule', () {
    testWidgets('gallery task rows are in clock order', (tester) async {
      await pumpKit(tester, akisLight, const KitSheet(), height: 2600);
      final times = tester
          .widgetList<TaskRow>(find.byType(TaskRow))
          .map((r) => r.timeLabel)
          .whereType<String>()
          .toList();
      expect(times.length, greaterThan(3));
      expect(times, [...times]..sort());
    });

    testWidgets('an upcoming (queued) capsule is faded', (tester) async {
      Future<double> capsuleAlpha(TaskRowState state) async {
        await pumpKit(
          tester,
          akisLight,
          TaskRow(
            title: 'Yöntem',
            state: state,
            timeLabel: '12:00',
            capsuleMinutes: 30,
            onToggle: () {},
          ),
        );
        final box = tester
            .widgetList<Container>(find.byType(Container))
            .map((c) => c.decoration)
            .whereType<BoxDecoration>()
            .firstWhere((d) => d.borderRadius == BorderRadius.circular(15));
        return box.color!.a;
      }

      expect(await capsuleAlpha(TaskRowState.open), 1);
      expect(await capsuleAlpha(TaskRowState.queued), lessThan(0.5));
    });
  });

  group('(6) project header carries no unlabelled number', () {
    testWidgets('gallery has no bare "12"', (tester) async {
      await pumpKit(tester, geceDark, const KitSheet(), height: 2600);
      expect(find.text('12'), findsNothing);
    });
  });

  group('(7) upcoming text reaches 3:1', () {
    test('textGhost on page and card in all 10 sets', () {
      for (final (name, t) in allVariants) {
        for (final bg in [t.colors.background, t.colors.surface]) {
          expect(
            contrastRatio(t.colors.textGhost, bg),
            greaterThanOrEqualTo(Contrast.large),
            reason: name,
          );
        }
      }
    });
  });
}
