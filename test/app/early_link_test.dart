import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/early_link.dart';

import '../support/harness.dart';

/// A link that Android delivers while the app is still starting (DNT-34 G):
/// the process was dead, a widget or a notification was tapped.
void main() {
  Future<void> link(WidgetTester tester, String uri) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/navigation',
      const JSONMethodCodec().encodeMethodCall(
        MethodCall('pushRouteInformation', {'location': uri}),
      ),
      (_) {},
    );
  }

  testWidgets('a link that comes before the first frame is opened', (
    tester,
  ) async {
    final h = AppHarness(tester);
    final early = EarlyLink();
    await link(tester, 'taskflow://timer');
    await tester.pumpWidget(
      ProviderScope(
        overrides: h.overrides(),
        child: TaskFlowApp(earlyLink: early),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Çalışan zamanlayıcı yok'), findsOneWidget);

    // From now on the router gets the links itself.
    await link(tester, 'taskflow://routines');
    await tester.pumpAndSettle();
    expect(find.text('Çalışan zamanlayıcı yok'), findsNothing);
  });

  testWidgets('without a link the app opens on Bugün', (tester) async {
    final h = AppHarness(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: h.overrides(),
        child: TaskFlowApp(earlyLink: EarlyLink()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Şimdi ne yapsam?'), findsOneWidget);
  });
}
