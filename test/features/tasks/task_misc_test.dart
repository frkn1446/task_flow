import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project_stats.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_labels.dart';
import 'package:task_flow/features/tasks/presentation/task_list_settings.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/l10n/generated/app_localizations_tr.dart';

Task _task(String id, TaskStatus status, {int? minutes}) => Task(
  id: id,
  title: id,
  sortKey: 'a$id',
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  status: status,
  estimateMin: minutes,
);

void main() {
  group('postpone dates', () {
    // 2026-12-01 is a Tuesday.
    final tuesday = LogicalDate(2026, 12, 1);

    test('the weekend is the coming Saturday, today when it is one', () {
      expect(nextWeekend(tuesday), LogicalDate(2026, 12, 5));
      expect(nextWeekend(LogicalDate(2026, 12, 5)), LogicalDate(2026, 12, 5));
      expect(nextWeekend(LogicalDate(2026, 12, 6)), LogicalDate(2026, 12, 12));
    });

    test('next Monday is never today', () {
      expect(nextMonday(tuesday), LogicalDate(2026, 12, 7));
      expect(nextMonday(LogicalDate(2026, 12, 7)), LogicalDate(2026, 12, 14));
      expect(nextMonday(LogicalDate(2026, 12, 6)), LogicalDate(2026, 12, 7));
    });
  });

  group('priority', () {
    test('rows show the canonical value in three marks', () {
      expect(rowPriority(1), TaskPriority.high);
      expect(rowPriority(2), TaskPriority.medium);
      expect(rowPriority(3), TaskPriority.low);
      expect(rowPriority(4), TaskPriority.low);
      expect(rowPriority(null), TaskPriority.none);
    });

    test('systems offer their levels', () {
      expect(PrioritySystem.three.levels, [1, 2, 3]);
      expect(PrioritySystem.four.levels, [1, 2, 3, 4]);
      expect(PrioritySystem.eisenhower.levels, [1, 2, 3, 4]);
      expect(PrioritySystem.fromStorage('four'), PrioritySystem.four);
      expect(PrioritySystem.fromStorage('?'), PrioritySystem.three);
    });

    test('labels follow ENGINES §9', () {
      final l10n = AppLocalizationsTr();
      expect(l10n.priorityTitle(PrioritySystem.three, 1), 'Yüksek');
      expect(l10n.priorityTitle(PrioritySystem.three, 2), 'Orta');
      expect(l10n.priorityTitle(PrioritySystem.three, 3), 'Düşük');
      expect(l10n.priorityTitle(PrioritySystem.three, 4), 'Düşük');
      expect(l10n.priorityTitle(PrioritySystem.four, 3), 'P3');
      expect(l10n.priorityTitle(PrioritySystem.eisenhower, 1), 'Acil + önemli');
      expect(
        l10n.priorityTitle(PrioritySystem.eisenhower, 2),
        'Önemli, acil değil',
      );
      expect(
        l10n.priorityTitle(PrioritySystem.eisenhower, 3),
        'Acil, önemli değil',
      );
      expect(
        l10n.priorityTitle(PrioritySystem.eisenhower, 4),
        'İkisi de değil',
      );
    });
  });

  test('labels of energy, context and device', () {
    final l10n = AppLocalizationsTr();
    expect(l10n.energyTitle(TaskEnergy.low), 'Düşük');
    expect(l10n.energyTitle(TaskEnergy.medium), 'Orta');
    expect(l10n.energyTitle(TaskEnergy.high), 'Yüksek');
    expect(l10n.contextTitle(TaskContext.outside), 'Dışarı');
    expect(l10n.deviceTitle(DeviceVisibility.desktop), 'Masaüstü');
  });

  test('swipe actions are read by name, unknown ones do nothing', () {
    expect(SwipeAction.fromStorage('complete'), SwipeAction.complete);
    expect(SwipeAction.fromStorage('postpone'), SwipeAction.postpone);
    expect(SwipeAction.fromStorage('x'), SwipeAction.none);
  });

  group('ProjectStats', () {
    test('counts done, waiting and open; time of the open ones', () {
      final stats = ProjectStats.fromTasks([
        _task('a', TaskStatus.done),
        _task('b', TaskStatus.open, minutes: 10),
        _task('c', TaskStatus.open),
        _task('d', TaskStatus.waiting, minutes: 99),
      ], defaultMinutes: 25);
      expect(stats.done, 1);
      expect(stats.total, 4);
      expect(stats.remainingMinutes, 35);
      expect(stats.progress, 0.25);
      expect(stats.isEmpty, isFalse);
    });

    test('a project without tasks is empty', () {
      final stats = ProjectStats.fromTasks(const [], defaultMinutes: 25);
      expect(stats.isEmpty, isTrue);
      expect(stats.progress, 0);
    });
  });
}
