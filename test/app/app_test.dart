import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';

void main() {
  testWidgets('app starts in Turkish and shows the skeleton home', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: TaskFlowApp()));
    await tester.pumpAndSettle();

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('task_flow hazırlanıyor…'), findsOneWidget);

    final context = tester.element(find.byType(Scaffold));
    expect(Localizations.localeOf(context), const Locale('tr'));
    // Material strings come from flutter_localizations in Turkish.
    expect(MaterialLocalizations.of(context).okButtonLabel, 'Tamam');
  });
}
