import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

import '../support/harness.dart';
import '../support/routine_seed.dart';
import '../support/screens_harness.dart';

/// No screen may draw text under the system bars or a camera cutout
/// (DNT-31): with a status bar at the top and insets at the sides, the first
/// text of every route starts below the status bar and stays between the
/// side insets.
void main() {
  const layouts = {
    'phone portrait': (Size(400, 800), EdgeInsets.only(top: 48, bottom: 24)),
    'phone landscape': (
      Size(800, 400),
      EdgeInsets.only(top: 24, left: 44, right: 44),
    ),
    'tablet portrait': (Size(800, 1100), EdgeInsets.only(top: 40, bottom: 24)),
    'tablet landscape': (
      Size(1180, 760),
      EdgeInsets.only(top: 32, left: 44, right: 44),
    ),
  };

  /// Route name to location; `{project}`, `{task}` and `{routine}` are
  /// replaced with the seeded ids.
  const routes = [
    '/today',
    '/calendar',
    '/projects',
    '/stats',
    '/settings',
    '/settings/advanced',
    '/routines',
    '/more',
    '/inbox',
    '/timeline',
    '/projects/{project}',
    '/projects/{project}/edit',
    '/task/{task}',
    '/routines/{routine}',
    '/routines/{routine}/run',
    '/themes',
    '/achievements',
    '/weekly',
    '/plan',
    '/carryover',
    '/import',
    '/timer',
    '/onboarding',
    '/battery-guide',
    '/backup',
    '/logs',
    '/budget',
    '/locked-days',
    '/search',
    '/logbook',
    '/trash',
    '/suggest',
  ];

  /// Every piece of text on screen, with its rectangle.
  List<(String, Rect)> visibleTexts(WidgetTester tester, Size size) {
    final screen = Offset.zero & size;
    final result = <(String, Rect)>[];
    for (final element in find.byType(RichText).evaluate()) {
      final box = element.renderObject! as RenderParagraph;
      if (!box.attached || !box.hasSize) continue;
      final text = box.text.toPlainText();
      if (text.trim().isEmpty) continue;
      final rect = MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      );
      if (!rect.overlaps(screen)) continue;
      result.add((text, rect));
    }
    return result;
  }

  /// Whether the text sits in a horizontally scrolling row: such a row may
  /// run past the side insets while it is scrolled.
  bool scrollsSideways(Element element) {
    var sideways = false;
    element.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is Scrollable &&
          axisDirectionToAxis(widget.axisDirection) == Axis.horizontal) {
        sideways = true;
        return false;
      }
      return true;
    });
    return sideways;
  }

  for (final MapEntry(key: layout, value: (size, insets)) in layouts.entries) {
    group(layout, () {
      for (final route in routes) {
        testWidgets('$route keeps clear of the system bars', (tester) async {
          tester.view
            ..physicalSize = size
            ..devicePixelRatio = 1
            ..padding = FakeViewPadding(
              top: insets.top,
              bottom: insets.bottom,
              left: insets.left,
              right: insets.right,
            )
            ..viewPadding = FakeViewPadding(
              top: insets.top,
              bottom: insets.bottom,
              left: insets.left,
              right: insets.right,
            );
          addTearDown(tester.view.reset);

          final harness = AppHarness(tester);
          final data = (await tester.runAsync(
            () => seedSample(harness.db, harness.clock),
          ))!;
          final routine = (await tester.runAsync(
            () => seedRoutines(harness.db, harness.clock),
          ))!;
          await tester.runAsync(
            () => seedTodayExtras(harness.db, harness.clock),
          );
          final store = SettingsStore(
            harness.db,
            harness.clock,
            harness.logger,
          );
          final stored = await tester.runAsync(store.loadRaw);
          await tester.pumpWidget(
            ProviderScope(
              overrides: harness.overrides(initialSettings: stored),
              child: const TaskFlowApp(),
            ),
          );
          await tester.pumpAndSettle();
          final container = ProviderScope.containerOf(
            tester.element(find.byType(TaskFlowApp)),
          );
          final location = route
              .replaceAll('{project}', data.project.id)
              .replaceAll('{task}', data.detailTask.id)
              .replaceAll('{routine}', routine);
          container.read(appRouterProvider).go(location);
          // The run screen and the timer tick; settle in fixed steps.
          for (var i = 0; i < 20; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }

          final texts = visibleTexts(tester, size);
          expect(texts, isNotEmpty);
          final underStatusBar = [
            for (final (text, rect) in texts)
              if (rect.top < insets.top - 0.5) '"$text" at ${rect.top}',
          ];
          expect(underStatusBar, isEmpty, reason: 'under the status bar');

          final sideTexts = <String>[
            for (final element in find.byType(RichText).evaluate())
              if (!scrollsSideways(element))
                if (element.renderObject case final RenderParagraph box
                    when box.attached &&
                        box.hasSize &&
                        box.text.toPlainText().trim().isNotEmpty)
                  if (MatrixUtils.transformRect(
                        box.getTransformTo(null),
                        Offset.zero & box.size,
                      )
                      case final rect
                      when rect.overlaps(Offset.zero & size) &&
                          (rect.left < insets.left - 0.5 ||
                              rect.right > size.width - insets.right + 0.5))
                    '"${box.text.toPlainText()}" at ${rect.left}–${rect.right}',
          ];
          expect(sideTexts, isEmpty, reason: 'under a side inset');
          expect(tester.takeException(), isNull);
        });
      }
    });
  }

  testWidgets('a bottom sheet ends above the system navigation bar', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 48, bottom: 48)
      ..viewPadding = const FakeViewPadding(top: 48, bottom: 48);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildThemeData(resolveTokens(AppThemeId.sade, Brightness.light)),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Center(
            child: GestureDetector(
              onTap: () => showAppBottomSheet<void>(
                context,
                title: 'Sheet',
                builder: (_) => const Text('Last line'),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.text('Last line')).dy,
      lessThanOrEqualTo(800 - 48),
    );
  });
}
