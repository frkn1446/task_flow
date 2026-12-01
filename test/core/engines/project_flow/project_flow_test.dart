import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/fractional_index/fractional_index.dart';
import 'package:task_flow/core/engines/project_flow/project_flow.dart';

FlowTask t(
  String id, {
  String? key,
  FlowStatus status = FlowStatus.open,
  int? minutes,
}) => FlowTask(
  id: id,
  sortKey: key ?? 'a${id.codeUnitAt(0) - 96}',
  status: status,
  estimateMin: minutes,
);

/// Ids in the order a list would show them.
List<String> order(Iterable<FlowTask> tasks) =>
    sortedTasks(tasks).map((e) => e.id).toList();

/// [tasks] with the task [id] moved to [key].
List<FlowTask> withKey(List<FlowTask> tasks, String id, String key) => [
  for (final task in tasks)
    if (task.id == id)
      FlowTask(id: id, sortKey: key, status: task.status)
    else
      task,
];

void main() {
  group('buildFlow sequential', () {
    final five = [
      for (final id in ['a', 'b', 'c', 'd', 'e']) t(id),
    ];

    test('an empty project has nothing to show', () {
      final view = buildFlow(const [], mode: FlowMode.sequential);
      expect(view.active, isEmpty);
      expect(view.dimmed, isEmpty);
      expect(view.hiddenCount, 0);
      expect(view.waiting, isEmpty);
      expect(view.completedCount, 0);
      expect(view.progress, 0);
      expect(view.remainingMinutes, 0);
    });

    test('active, three faded and +N by default', () {
      final seven = [for (final id in 'abcdefg'.split('')) t(id)];
      final view = buildFlow(seven, mode: FlowMode.sequential);
      expect(view.active, ['a']);
      expect(view.dimmed, ['b', 'c', 'd']);
      expect(view.hiddenCount, 3);
    });

    test('input order does not matter', () {
      final view = buildFlow(five.reversed, mode: FlowMode.sequential);
      expect(view.active, ['a']);
      expect(view.dimmed, ['b', 'c', 'd']);
      expect(view.hiddenCount, 1);
    });

    test('equal keys fall back to the id', () {
      final view = buildFlow(const [
        FlowTask(id: 'y', sortKey: 'a0'),
        FlowTask(id: 'x', sortKey: 'a0'),
      ], mode: FlowMode.sequential);
      expect(view.active, ['x']);
      expect(view.dimmed, ['y']);
    });

    test('a smaller faded count shows fewer', () {
      final view = buildFlow(five, mode: FlowMode.sequential, dimmedCount: 1);
      expect(view.dimmed, ['b']);
      expect(view.hiddenCount, 3);
    });

    test('a negative faded count behaves like zero', () {
      final view = buildFlow(five, mode: FlowMode.sequential, dimmedCount: -2);
      expect(view.dimmed, isEmpty);
      expect(view.hiddenCount, 4);
    });

    test('activeOnly hides everything after the active task', () {
      final view = buildFlow(
        five,
        mode: FlowMode.sequential,
        upcoming: UpcomingMode.activeOnly,
      );
      expect(view.active, ['a']);
      expect(view.dimmed, isEmpty);
      expect(view.hiddenCount, 4);
    });

    test('all fades every later task and has no +N', () {
      final view = buildFlow(
        five,
        mode: FlowMode.sequential,
        upcoming: UpcomingMode.all,
      );
      expect(view.dimmed, ['b', 'c', 'd', 'e']);
      expect(view.hiddenCount, 0);
    });

    test('waiting tasks are passed over and listed apart', () {
      final view = buildFlow([
        t('a', status: FlowStatus.waiting),
        t('b'),
        t('c'),
        t('d', status: FlowStatus.waiting),
      ], mode: FlowMode.sequential);
      expect(view.active, ['b']);
      expect(view.dimmed, ['c']);
      expect(view.waiting, ['a', 'd']);
    });

    test('everything waiting leaves no active task', () {
      final view = buildFlow([
        t('a', status: FlowStatus.waiting),
        t('b', status: FlowStatus.waiting),
      ], mode: FlowMode.sequential);
      expect(view.active, isEmpty);
      expect(view.waiting, ['a', 'b']);
      expect(view.progress, 0);
    });

    test('everything done: no active task, progress 1, count shown', () {
      final view = buildFlow([
        t('a', status: FlowStatus.done),
        t('b', status: FlowStatus.done),
      ], mode: FlowMode.sequential);
      expect(view.active, isEmpty);
      expect(view.completedCount, 2);
      expect(view.progress, 1);
      expect(view.remainingMinutes, 0);
    });

    test('completing moves the next task up; undoing restores the order', () {
      final before = buildFlow(five, mode: FlowMode.sequential);
      final completed = [t('a', status: FlowStatus.done), ...five.skip(1)];
      final after = buildFlow(completed, mode: FlowMode.sequential);
      expect(after.active, ['b']);
      expect(after.dimmed, ['c', 'd', 'e']);
      expect(after.completedCount, 1);
      // Done tasks keep their key, so re-opening puts them back first.
      final restored = buildFlow(five, mode: FlowMode.sequential);
      expect(restored.active, before.active);
      expect(restored.dimmed, before.dimmed);
    });

    test('progress and remaining time', () {
      final view = buildFlow([
        t('a', status: FlowStatus.done),
        t('b', minutes: 10),
        t('c'),
        t('d', status: FlowStatus.waiting, minutes: 99),
      ], mode: FlowMode.sequential);
      expect(view.progress, 0.25);
      // 10 + the 25 minute default; waiting and done do not count.
      expect(view.remainingMinutes, 35);
    });

    test('the default duration can be changed', () {
      final view = buildFlow(
        [t('a'), t('b', minutes: 5)],
        mode: FlowMode.sequential,
        defaultMinutes: 15,
      );
      expect(view.remainingMinutes, 20);
    });
  });

  group('buildFlow free', () {
    test('every open task is active and nothing is faded', () {
      final view = buildFlow([
        t('a'),
        t('b', status: FlowStatus.waiting),
        t('c'),
        t('d', status: FlowStatus.done),
      ], mode: FlowMode.free);
      expect(view.active, ['a', 'c']);
      expect(view.dimmed, isEmpty);
      expect(view.hiddenCount, 0);
      expect(view.waiting, ['b']);
      expect(view.completedCount, 1);
    });

    test('switching between sequential and free changes only the view', () {
      final tasks = [t('a'), t('b'), t('c')];
      final sequential = buildFlow(tasks, mode: FlowMode.sequential);
      final free = buildFlow(tasks, mode: FlowMode.free);
      expect(sequential.active, ['a']);
      expect(free.active, ['a', 'b', 'c']);
      expect(sequential.progress, free.progress);
      expect(sequential.remainingMinutes, free.remainingMinutes);
    });
  });

  group('skipSortKey', () {
    test('moves the active task right behind the next open one', () {
      final tasks = [t('a'), t('b'), t('c'), t('d')];
      final moved = withKey(tasks, 'a', skipSortKey(tasks, 'a')!);
      expect(order(moved), ['b', 'a', 'c', 'd']);
    });

    test('skipping the second to last goes to the end', () {
      final tasks = [t('a'), t('b')];
      final moved = withKey(tasks, 'a', skipSortKey(tasks, 'a')!);
      expect(order(moved), ['b', 'a']);
    });

    test('a waiting task in between stays where it is', () {
      final tasks = [
        t('a'),
        t('w', key: 'a1V', status: FlowStatus.waiting),
        t('b'),
        t('c'),
      ];
      final moved = withKey(tasks, 'a', skipSortKey(tasks, 'a')!);
      expect(order(moved), ['w', 'b', 'a', 'c']);
      final view = buildFlow(moved, mode: FlowMode.sequential);
      expect(view.active, ['b']);
      expect(view.dimmed, ['a', 'c']);
    });

    test('skipping again and again alternates the first two', () {
      var tasks = [t('a'), t('b'), t('c')];
      for (var i = 0; i < 4; i++) {
        final active = buildFlow(tasks, mode: FlowMode.sequential).active.first;
        tasks = withKey(tasks, active, skipSortKey(tasks, active)!);
        expect(order(tasks).last, 'c');
      }
      expect(order(tasks), ['a', 'b', 'c']);
    });

    test('nothing to skip to', () {
      expect(skipSortKey([t('a')], 'a'), isNull);
      expect(
        skipSortKey([t('a'), t('b', status: FlowStatus.done)], 'a'),
        isNull,
      );
    });

    test('unknown or not open tasks cannot be skipped', () {
      final tasks = [t('a'), t('b', status: FlowStatus.waiting), t('c')];
      expect(skipSortKey(tasks, 'zz'), isNull);
      expect(skipSortKey(tasks, 'b'), isNull);
    });

    test('equal keys behind the next task still give a valid key', () {
      const tasks = [
        FlowTask(id: 'a', sortKey: 'a0'),
        FlowTask(id: 'b', sortKey: 'a1'),
        FlowTask(id: 'c', sortKey: 'a1'),
      ];
      final key = skipSortKey(tasks, 'a')!;
      expect(key.compareTo('a1'), greaterThan(0));
    });

    test('a long random series of skips keeps every task', () {
      final random = Random(7);
      var tasks = [
        for (final (i, id) in 'abcdefgh'.split('').indexed)
          FlowTask(id: id, sortKey: 'a$i'),
      ];
      for (var i = 0; i < 300; i++) {
        final ids = order(tasks);
        final id = ids[random.nextInt(ids.length - 1)];
        tasks = withKey(tasks, id, skipSortKey(tasks, id)!);
        for (final task in tasks) {
          expect(task.sortKey.length, lessThanOrEqualTo(maxKeyLength));
        }
      }
      expect(order(tasks).toSet(), 'abcdefgh'.split('').toSet());
    });
  });
}
