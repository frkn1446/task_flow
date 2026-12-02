import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/widgets/kit/app_button.dart';
import 'package:task_flow/core/widgets/kit/app_text_field.dart';
import 'package:task_flow/core/widgets/kit/headers.dart';

import '../../support/kit_harness.dart';
import 'tasks_support.dart';

/// Regression tests of the 1.2 visual audit (DNT-21).
void main() {
  group('(1) project page header keeps only the name', () {
    for (final scale in [1.0, 1.5]) {
      testWidgets('meta sits on one line with the facts, ${scale}x', (
        tester,
      ) async {
        await TasksApp.open(
          tester,
          textScale: scale,
          size: const Size(360, 800),
        );
        final header = tester.widget<ProjectHeader>(find.byType(ProjectHeader));
        expect(header.meta, isNull, reason: 'meta moved to the facts line');

        final flow = find.textContaining('0/3 görev');
        expect(flow, findsOneWidget);
        final text = tester.widget<Text>(flow);
        expect(text.maxLines, 1);
        expect(text.overflow, TextOverflow.ellipsis);
        // One line: the box is no taller than a single line of the style.
        final lineHeight =
            (text.style?.fontSize ?? 12) * scale * (text.style?.height ?? 1.6);
        expect(tester.getSize(flow).height, lessThan(lineHeight * 1.9));
        // It sits below the name, never beside the title row.
        expect(
          tester.getTopLeft(flow).dy,
          greaterThan(tester.getBottomLeft(find.text('Tez')).dy - 1),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('(2) Gece header meta uses the free width', () {
    testWidgets('a long meta is not cut while space is left', (tester) async {
      const meta = 'Bugün 3 / 10 sayfa · 12 gün';
      await pumpKit(
        tester,
        allVariants.firstWhere((v) => v.$1 == 'gece/dark').$2,
        const ProjectHeader(name: 'Tez', meta: meta, trailing: '12 gün'),
      );
      final metaFinder = find.text(meta);
      final box = tester.getRect(metaFinder);
      final text = tester.widget<Text>(metaFinder);
      // The text needs its natural width: painted untruncated.
      final painter = TextPainter(
        text: TextSpan(text: meta, style: text.style),
        textDirection: TextDirection.ltr,
      )..layout();
      expect(box.width, greaterThanOrEqualTo(painter.width - 0.5));
      // The trailing text stays at the right edge.
      expect(tester.getRect(find.text('12 gün')).right, greaterThan(300));
    });

    testWidgets('without space the meta is cut, nothing overflows', (
      tester,
    ) async {
      await pumpKit(
        tester,
        allVariants.firstWhere((v) => v.$1 == 'gece/dark').$2,
        const ProjectHeader(
          name: 'Çok uzun bir proje adı burada',
          meta: 'Bugün 3 / 10 sayfa · 12 gün · epey uzun bir üst bilgi',
          trailing: '12 gün',
        ),
        width: 240,
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('(3) the note hint shows only while the note is empty', () {
    testWidgets('empty: hint inside the field; filled: no hint', (
      tester,
    ) async {
      final app = await TasksApp.open(
        tester,
        titles: const ['A'],
        openPage: false,
      );
      final task = (await app.all()).single;
      unawaited(app.app.router.push<void>(taskPage(task)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not'));
      await tester.pumpAndSettle();

      // Empty: the hint is the field's own hint (visible), not a label.
      double hintOpacity() => tester
          .widget<AnimatedOpacity>(
            find
                .ancestor(
                  of: find.text('Not yaz…'),
                  matching: find.byType(AnimatedOpacity),
                )
                .first,
          )
          .opacity;
      final field = find.byType(TextField).at(1);
      expect(tester.widget<TextField>(field).decoration?.hintText, 'Not yaz…');
      expect(hintOpacity(), 1);

      await tester.enterText(find.byType(EditableText).at(1), 'merhaba');
      await tester.pumpAndSettle();
      expect(hintOpacity(), 0);
      expect(find.text('merhaba'), findsOneWidget);
    });
  });

  group('(4) add field and button have the same height', () {
    for (final scale in [1.0, 1.5]) {
      testWidgets('equal and at least 44 dp, ${scale}x', (tester) async {
        await TasksApp.open(tester, textScale: scale);
        final box = find.descendant(
          of: find.byType(AppTextField),
          matching: find.byType(TextField),
        );
        final field = tester.getSize(
          find.ancestor(of: box.last, matching: find.byType(Container)).first,
        );
        final button = tester.getSize(
          find.ancestor(
            of: find.text('Ekle'),
            matching: find.byType(AppButton),
          ),
        );
        expect(button.height, closeTo(field.height, 0.5));
        expect(button.height, greaterThanOrEqualTo(44));
      });
    }
  });
}
