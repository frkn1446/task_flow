import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/app/bootstrap.dart';
import 'package:task_flow/core/notifications/widget_port.dart';

// ROADMAP 4.4.8 on a real Android system: the app hands the home screen
// widgets their snapshot (texts, colours, today's open tasks) and the
// Android side stores it.
void main() {
  const port = ChannelWidgetPort();

  patrolTest('the app keeps the widget snapshot up to date', ($) async {
    await $.pumpWidgetAndSettle(await bootstrapApp());
    final end = DateTime.now().add(const Duration(seconds: 30));
    String? stored;
    while (DateTime.now().isBefore(end)) {
      stored = await port.stored();
      if (stored != null) break;
      await $.pump(const Duration(milliseconds: 500));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    expect(stored, isNotNull, reason: 'no snapshot arrived');
    expect(stored, contains('todayTitle'));
    expect(stored, contains('budgetText'));
  });
}
