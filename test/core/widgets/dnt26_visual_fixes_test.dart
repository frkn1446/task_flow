import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/widgets/widgets.dart';

import '../../support/kit_harness.dart';

/// Regression tests for the 1.7 visual fixes (DNT-26 B).
void main() {
  group('TaskRow subtitle and badge stay inside the row', () {
    for (final (name, tokens) in allVariants) {
      testWidgets(name, (tester) async {
        await pumpKit(
          tester,
          tokens,
          const TaskRow(
            title: 'Sabah rutini',
            subtitle: 'Her gün · Sabah · Bugün',
            badge: AppChip('4 gün seri'),
            duration: '14 dk',
            capsuleMinutes: 14,
            timeLabel: '07:30',
          ),
        );
        final row = tester.getRect(find.byType(TaskRow)).inflate(1);
        final title = tester.getRect(find.text('Sabah rutini'));
        // Two-line themes put the duration and the rule on one line.
        final sub = tester.getRect(
          find.textContaining('Her gün · Sabah · Bugün'),
        );
        final badge = tester.getRect(find.text('4 gün seri'));
        expect(sub.left, closeTo(title.left, 0.5), reason: 'aligned');
        expect(sub.top, greaterThanOrEqualTo(title.bottom - 1));
        expect(row.contains(sub.topLeft), isTrue);
        expect(row.contains(sub.bottomRight), isTrue);
        expect(row.contains(badge.bottomRight), isTrue);
      });
    }
  });

  group('streak chip is never red', () {
    testWidgets('neutral fill in every theme', (tester) async {
      for (final (name, tokens) in allVariants) {
        await pumpKit(tester, tokens, const AppChip('4 gün seri'));
        final container = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(AppChip),
                matching: find.byType(Container),
              )
              .first,
        );
        final fill = (container.decoration! as BoxDecoration).color;
        expect(fill, tokens.colors.surfaceMuted, reason: name);
      }
    });
  });

  group('progress bar', () {
    for (final value in [0.0, 1 / 7, 0.5, 1.0]) {
      testWidgets('fills $value of a full-width track', (tester) async {
        await pumpKit(
          tester,
          allVariants.last.$2,
          ProjectHeader(name: 'Tez', progress: value),
        );
        final track = find.byWidgetPredicate(
          (w) => w is SizedBox && w.height == 6 && w.width == double.infinity,
        );
        expect(track, findsOneWidget);
        final trackWidth = tester.getSize(track).width;
        expect(trackWidth, greaterThan(300));
        final fill = find.descendant(
          of: track,
          matching: find.byType(FractionallySizedBox),
        );
        expect(tester.getSize(fill).width, closeTo(trackWidth * value, 0.5));
      });
    }
  });

  test('fab clearance covers the button, its margin and a gap', () {
    for (final (name, tokens) in allVariants) {
      expect(
        fabClearance(tokens),
        greaterThanOrEqualTo(tokens.structure.fabSize + 16 + 16),
        reason: name,
      );
    }
  });
}
