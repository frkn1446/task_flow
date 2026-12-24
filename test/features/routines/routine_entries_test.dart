import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';

LogicalDate d(String text) => LogicalDate.parse(text);

final LogicalDate today = d('2026-12-02'); // a Wednesday

Routine routine({
  String id = 'r',
  RecurrenceRule rule = const RecurrenceRule.daily(),
  RoutineKind kind = RoutineKind.single,
  TimeMode timeMode = TimeMode.none,
  DayPart? dayPart,
  int? exactTime,
  int? estimateMin,
  bool active = true,
  bool carry = false,
  String sortKey = 'a0',
  String start = '2026-01-01',
}) => Routine(
  id: id,
  title: id,
  kind: kind,
  rule: rule,
  startDate: d(start),
  sortKey: sortKey,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  timeMode: timeMode,
  dayPart: dayPart,
  exactTime: exactTime,
  estimateMin: estimateMin,
  active: active,
  carryOver: carry,
);

RoutineEntry entry(
  Routine r, {
  Map<LogicalDate, RoutineOutcome> logs = const {},
  List<PauseSpan> pauses = const [],
  List<RoutineStep> steps = const [],
}) => buildEntry(r, today: today, logs: logs, pauses: pauses, steps: steps);

RoutineStep step(int? seconds) => RoutineStep(
  id: 's$seconds',
  routineId: 'r',
  title: 't',
  sortKey: 'a0',
  durationSec: seconds,
);

void main() {
  group('status (ROADMAP 1.5.4)', () {
    test('a daily routine is due today', () {
      final e = entry(routine());
      expect(e.status, RoutineStatus.due);
      expect(e.isOpenToday, isTrue);
      expect(e.next, d('2026-12-03'));
    });

    test('switched off wins over everything', () {
      final e = entry(
        routine(active: false),
        logs: {today: RoutineOutcome.done},
        pauses: [PauseSpan(today, today)],
      );
      expect(e.status, RoutineStatus.inactive);
      expect(e.section, RoutineSection.inactive);
      expect(e.isOpenToday, isFalse);
    });

    test('a pause covering today shows as paused', () {
      final e = entry(routine(), pauses: [PauseSpan(today, today)]);
      expect(e.status, RoutineStatus.paused);
    });

    test('every explicit result maps to its status', () {
      expect(
        entry(routine(), logs: {today: RoutineOutcome.done}).status,
        RoutineStatus.done,
      );
      expect(
        entry(routine(), logs: {today: RoutineOutcome.notNeeded}).status,
        RoutineStatus.notNeeded,
      );
      expect(
        entry(routine(), logs: {today: RoutineOutcome.skipped}).status,
        RoutineStatus.skipped,
      );
      expect(
        entry(routine(), logs: {today: RoutineOutcome.missed}).status,
        RoutineStatus.missed,
      );
    });

    test('a routine not scheduled today is later, with its next day', () {
      final e = entry(routine(rule: RecurrenceRule.weekly([1])));
      expect(e.status, RoutineStatus.later);
      expect(e.next, d('2026-12-07'));
    });

    test('an open day carries over', () {
      final e = entry(routine(rule: RecurrenceRule.weekly([1]), carry: true));
      expect(e.status, RoutineStatus.carried);
      expect(e.carriedFrom, d('2026-11-30'));
      expect(e.isOpenToday, isTrue);
    });

    test('a finished routine has no next day', () {
      final r = routine().copyWith(endDate: d('2026-12-02'));
      expect(entry(r).next, isNull);
    });
  });

  group('sections and order', () {
    test('day part and no time of day', () {
      expect(sectionOf(routine()), RoutineSection.anytime);
      for (final (part, section) in [
        (DayPart.morning, RoutineSection.morning),
        (DayPart.noon, RoutineSection.noon),
        (DayPart.evening, RoutineSection.evening),
        (DayPart.night, RoutineSection.night),
      ]) {
        expect(
          sectionOf(routine(timeMode: TimeMode.dayPart, dayPart: part)),
          section,
        );
      }
      expect(
        sectionOf(routine(timeMode: TimeMode.dayPart)),
        RoutineSection.anytime,
      );
    });

    test('an exact time falls into the part it belongs to', () {
      RoutineSection at(int minutes) =>
          sectionOf(routine(timeMode: TimeMode.exact, exactTime: minutes));
      expect(at(4 * 60 + 59), RoutineSection.night);
      expect(at(5 * 60), RoutineSection.morning);
      expect(at(11 * 60 + 59), RoutineSection.morning);
      expect(at(12 * 60), RoutineSection.noon);
      expect(at(16 * 60 + 59), RoutineSection.noon);
      expect(at(17 * 60), RoutineSection.evening);
      expect(at(20 * 60 + 59), RoutineSection.evening);
      expect(at(21 * 60), RoutineSection.night);
      expect(
        sectionOf(routine(timeMode: TimeMode.exact)),
        RoutineSection.anytime,
      );
    });

    test('sorted by section, then exact time, then the saved order', () {
      final entries = [
        entry(routine(id: 'off', active: false)),
        entry(routine(id: 'any', sortKey: 'a1')),
        entry(
          routine(
            id: 'm2',
            timeMode: TimeMode.exact,
            exactTime: 9 * 60,
            sortKey: 'a2',
          ),
        ),
        entry(
          routine(
            id: 'm1',
            timeMode: TimeMode.exact,
            exactTime: 7 * 60,
            sortKey: 'a9',
          ),
        ),
        entry(
          routine(
            id: 'm3',
            timeMode: TimeMode.dayPart,
            dayPart: DayPart.morning,
            sortKey: 'a3',
          ),
        ),
        entry(
          routine(
            id: 'm4',
            timeMode: TimeMode.dayPart,
            dayPart: DayPart.morning,
            sortKey: 'a3',
          ),
        ),
        entry(
          routine(
            id: 'e',
            timeMode: TimeMode.dayPart,
            dayPart: DayPart.evening,
          ),
        ),
      ];
      expect(sortedEntries(entries).map((e) => e.routine.id), [
        'm1',
        'm2',
        'm3',
        'm4',
        'e',
        'any',
        'off',
      ]);
      final groups = groupBySection(entries);
      expect(groups.keys, [
        RoutineSection.morning,
        RoutineSection.evening,
        RoutineSection.anytime,
        RoutineSection.inactive,
      ]);
      expect(groups[RoutineSection.morning], hasLength(4));
    });
  });

  group('minutes', () {
    test('single and check use the estimate', () {
      expect(entry(routine(estimateMin: 5)).minutes, 5);
      expect(entry(routine()).minutes, isNull);
    });

    test('chain and workout add the steps, rounded up to whole minutes', () {
      final chain = routine(kind: RoutineKind.chain);
      expect(entry(chain, steps: [step(120), step(90)]).minutes, 4);
      expect(entry(chain, steps: [step(null), step(30)]).minutes, 1);
      expect(entry(chain, steps: [step(null)]).minutes, isNull);
      expect(entry(chain).minutes, isNull);
      expect(
        routineMinutes(routine(kind: RoutineKind.workout), [
          step(600),
        ], weekday: 1),
        10,
      );
    });

    test('its own estimate wins over the steps', () {
      final chain = routine(kind: RoutineKind.chain, estimateMin: 20);
      expect(entry(chain, steps: [step(120)]).minutes, 20);
    });

    test('ek-gunluk-adim: steps of other weekdays do not count', () {
      final monday = step(1800).copyWith(weekdayMask: 1);
      final chain = routine(kind: RoutineKind.workout);
      expect(routineMinutes(chain, [monday, step(600)], weekday: 1), 40);
      expect(routineMinutes(chain, [monday, step(600)], weekday: 2), 10);
    });
  });
}
