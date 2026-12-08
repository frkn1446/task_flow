import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';

import '../support/harness.dart';

/// "Today" moves on without a restart (ENGINES §1, DNT-31): on coming back
/// to the app and when the day ends while it is open.
void main() {
  Future<AppHarness> open(WidgetTester tester, DateTime now) async {
    final h = AppHarness(tester)..clock.jumpTo(now);
    await tester.pumpWidget(
      ProviderScope(overrides: h.overrides(), child: const TaskFlowApp()),
    );
    await tester.pumpAndSettle();
    return h;
  }

  testWidgets('coming back the next morning shows the new day', (tester) async {
    final h = await open(tester, DateTime(2026, 12, 1, 22));
    expect(find.text('Salı, 1 Aralık'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    h.clock.jumpTo(DateTime(2026, 12, 2, 8));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Çarşamba, 2 Aralık'), findsOneWidget);
  });

  testWidgets('the day turns at its start while the app is open', (
    tester,
  ) async {
    final h = await open(tester, DateTime(2026, 12, 2, 3, 59));
    expect(find.text('Salı, 1 Aralık'), findsOneWidget);

    h.clock.jumpTo(DateTime(2026, 12, 2, 4));
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Çarşamba, 2 Aralık'), findsOneWidget);
  });
}
