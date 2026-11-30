import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';

void main() {
  testWidgets('app starts and shows a scaffold', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TaskFlowApp()));

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
