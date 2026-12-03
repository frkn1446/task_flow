import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/today/data/day_plan_repository.dart';

import '../../support/harness.dart';
import 'today_support.dart';

void main() {
  test(
    'the one-time available time is set, replaced, cleared, validated',
    () async {
      final h = AppHarness();
      final repo = DayPlanRepository(
        h.db,
        h.clock,
        UuidV7Generator(h.clock),
        () async => 'd',
      );
      expect(await repo.get(testDay), isNull);
      await repo.setAvailableOverride(testDay, 180);
      expect((await repo.get(testDay))!.availableMinOverride, 180);
      await repo.setAvailableOverride(testDay, 60);
      expect((await repo.get(testDay))!.availableMinOverride, 60);
      // Another day is untouched.
      expect(await repo.get(testDay.addDays(1)), isNull);
      await repo.setAvailableOverride(testDay, null);
      expect((await repo.get(testDay))!.availableMinOverride, isNull);
      await expectLater(
        repo.setAvailableOverride(testDay, -1),
        throwsArgumentError,
      );
    },
  );
}
