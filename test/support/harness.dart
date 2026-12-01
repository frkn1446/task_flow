import 'package:drift/native.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SizedBox;
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/settings/settings.dart';

/// Shared pieces for tests that need the app's providers: an in-memory
/// database, a fixed clock and a memory logger, all closed after the test.
class AppHarness {
  /// Creates a harness and registers its clean-up with the current test.
  ///
  /// Pass the [tester] in widget tests: closing the database needs real
  /// async time, which `testWidgets` only grants inside `runAsync`.
  factory([WidgetTester? tester]) {
    final harness = AppHarness._(
      AppDatabase(NativeDatabase.memory()),
      FixedClock(DateTime(2026, 12, 1, 9, 30)),
      MemoryLogger(),
    );
    addTearDown(() async {
      if (tester == null) {
        await harness.db.close();
        return;
      }
      // Stream queries release their listeners on a zero-length timer that
      // only fires when time is pumped; close the database afterwards.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
      await tester.runAsync(harness.db.close);
    });
    return harness;
  }
  new _(this.db, this.clock, this.logger);

  final AppDatabase db;
  final FixedClock clock;
  final MemoryLogger logger;

  /// Provider overrides every widget/provider test needs.
  List<Override> overrides({Map<String, String>? initialSettings}) => [
    appDatabaseProvider.overrideWithValue(db),
    clockProvider.overrideWithValue(clock),
    appLoggerProvider.overrideWithValue(logger),
    if (initialSettings != null)
      initialSettingsProvider.overrideWithValue(initialSettings),
  ];
}
