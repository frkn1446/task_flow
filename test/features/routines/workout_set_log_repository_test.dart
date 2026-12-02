import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/routines/data/workout_set_log_repository.dart';

import '../../support/harness.dart';

LogicalDate d(String text) => LogicalDate.parse(text);

void main() {
  late AppHarness harness;
  late WorkoutSetLogRepository repo;

  setUp(() {
    harness = AppHarness();
    repo = WorkoutSetLogRepository(
      harness.db,
      harness.clock,
      UuidV7Generator(harness.clock),
      () async => 'device-1',
    );
  });

  Future<void> set(
    String day,
    int index,
    int reps, {
    double? weight,
    String step = 's1',
  }) => repo.record(
    routineId: 'r1',
    stepId: step,
    date: d(day),
    setIndex: index,
    reps: reps,
    weight: weight,
  );

  group('workout set logs (ROADMAP 1.6.4)', () {
    test('records sets of a day in set order', () async {
      await set('2026-12-02', 2, 8, weight: 22.5);
      await set('2026-12-02', 1, 10, weight: 20);
      final day = await repo.getDay('r1', d('2026-12-02'));
      expect(day.map((s) => s.setIndex), [1, 2]);
      expect(day.first.reps, 10);
      expect(day.first.weight, 20);
      expect(day.last.weight, 22.5);
      expect(day.first.stepId, 's1');
      expect(await repo.getDay('r1', d('2026-12-03')), isEmpty);
      expect(await repo.getDay('other', d('2026-12-02')), isEmpty);
    });

    test('doing a set again replaces its numbers', () async {
      await set('2026-12-02', 1, 10, weight: 20);
      await set('2026-12-02', 1, 12);
      final day = await repo.getDay('r1', d('2026-12-02'));
      expect(day, hasLength(1));
      expect(day.single.reps, 12);
      expect(day.single.weight, isNull);
    });

    test('bad numbers are refused', () async {
      await expectLater(set('2026-12-02', 0, 5), throwsArgumentError);
      await expectLater(set('2026-12-02', 1, 0), throwsArgumentError);
      await expectLater(
        set('2026-12-02', 1, 5, weight: -1),
        throwsArgumentError,
      );
    });

    test('removing a set is a soft delete and the set can be redone', () async {
      await set('2026-12-02', 1, 10);
      final saved = (await repo.getDay('r1', d('2026-12-02'))).single;
      await repo.remove(saved.id);
      expect(await repo.getDay('r1', d('2026-12-02')), isEmpty);
      // Removing again does nothing.
      await repo.remove(saved.id);
      await set('2026-12-02', 1, 9);
      expect((await repo.getDay('r1', d('2026-12-02'))).single.reps, 9);
    });

    test('history is newest first with sets in order', () async {
      await set('2026-11-28', 1, 10, weight: 15);
      await set('2026-11-30', 2, 8, weight: 20);
      await set('2026-11-30', 1, 10, weight: 17.5);
      await set('2026-11-30', 1, 5, step: 'other');
      final history = await repo.history('s1');
      expect(history.map((h) => h.date.toIso()), ['2026-11-30', '2026-11-28']);
      expect(history.first.sets.map((s) => s.setIndex), [1, 2]);
      expect(history.first.topWeight, 20);
      expect(history.first.volume, 10 * 17.5 + 8 * 20);
      expect(await repo.history('s1', limit: 1), hasLength(1));
      expect(await repo.history('nope'), isEmpty);
    });

    test('last time is the latest earlier day only', () async {
      await set('2026-11-28', 1, 10, weight: 15);
      await set('2026-11-30', 1, 12, weight: 17.5);
      await set('2026-12-02', 1, 14, weight: 20);
      final last = await repo.lastTime('s1', before: d('2026-12-02'));
      expect(last.single.reps, 12);
      expect(await repo.lastTime('s1', before: d('2026-11-28')), isEmpty);
    });

    test('a session without weights has no top weight or volume', () async {
      await set('2026-12-02', 1, 15);
      final session = (await repo.history('s1')).single;
      expect(session.topWeight, isNull);
      expect(session.volume, 0);
    });
  });
}
