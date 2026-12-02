import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/plan_import/plan_import.dart';

ImportedTask only(String text) {
  final plan = parsePlan(text);
  expect(plan.groups, hasLength(1));
  expect(plan.groups.single.tasks, hasLength(1));
  return plan.groups.single.tasks.single;
}

List<ImportWarningKind> kinds(PlanImport plan) => [
  for (final w in plan.warnings) w.kind,
];

void main() {
  group('structure', () {
    test('empty and blank text has nothing', () {
      for (final text in ['', '   ', '\n\n  \n']) {
        final plan = parsePlan(text);
        expect(plan.isEmpty, isTrue);
        expect(plan.taskCount, 0);
        expect(plan.warnings, isEmpty);
      }
    });

    test('a plain list needs no tags and no heading', () {
      final plan = parsePlan('- Süt al\n- Ekmek al\n- Yumurta');
      expect(plan.groups, hasLength(1));
      expect(plan.groups.single.name, isNull);
      expect(plan.groups.single.pool, isFalse);
      expect(plan.groups.single.tasks.map((t) => t.title), [
        'Süt al',
        'Ekmek al',
        'Yumurta',
      ]);
      expect(plan.warnings, isEmpty);
    });

    test('lines without a bullet and other bullet styles are items', () {
      final plan = parsePlan(
        'Düz satır\n* Yıldız\n• Nokta\n– Çizgi\n1. Bir\n2) İki',
      );
      expect(plan.groups.single.tasks.map((t) => t.title), [
        'Düz satır',
        'Yıldız',
        'Nokta',
        'Çizgi',
        'Bir',
        'İki',
      ]);
    });

    test('a number that starts a title is not a bullet', () {
      expect(only('10 sayfa oku').title, '10 sayfa oku');
    });

    test('headings make projects, items before one are unnamed', () {
      final plan = parsePlan(
        '- Önce\n# Tez\n- Kaynak\n## Hobi [havuz]\n- Gitar\n# Boş',
      );
      expect(plan.groups.map((g) => g.name), [null, 'Tez', 'Hobi', 'Boş']);
      expect(plan.groups.map((g) => g.pool), [false, false, true, false]);
      expect(plan.groups.map((g) => g.tasks.length), [1, 1, 1, 0]);
      expect(plan.taskCount, 3);
      expect(plan.isEmpty, isFalse);
    });

    test('an empty heading is skipped; tag names ignore case', () {
      final plan = parsePlan('#\n# Proje [HAVUZ] [taslak]\n#Bitişik');
      expect(plan.groups.map((g) => g.name), ['Proje [taslak]']);
      expect(plan.groups.first.pool, isTrue);
      expect(kinds(plan), [ImportWarningKind.emptyHeading]);
      expect(plan.warnings.single.line, 1);
      // "#Bitişik" has no space: it is an item, not a heading.
      expect(plan.groups.single.tasks.single.title, '#Bitişik');
    });

    test('a heading with only a tag is empty', () {
      final plan = parsePlan('# [havuz]');
      expect(plan.groups, isEmpty);
      expect(kinds(plan), [ImportWarningKind.emptyHeading]);
    });

    test('two [havuz] tags on a heading: the first counts', () {
      final plan = parsePlan('# A [havuz] [havuz]');
      expect(plan.groups.single.name, 'A [havuz]');
      expect(plan.groups.single.pool, isTrue);
    });
  });

  group('indentation', () {
    test('two spaces or a tab make a sub-step', () {
      final plan = parsePlan('- A\n  - a1\n\t- a2\n- B\n    - b1');
      final tasks = plan.groups.single.tasks;
      expect(tasks.map((t) => t.title), ['A', 'B']);
      expect(tasks[0].steps, ['a1', 'a2']);
      expect(tasks[1].steps, ['b1']);
      expect(plan.stepCount, 3);
    });

    test('mixed indentation and CRLF line ends', () {
      final plan = parsePlan('- A\r\n \t- x\r\n  \t- y\r\n- B');
      expect(plan.groups.single.tasks[0].steps, ['x', 'y']);
    });

    test('a list that is indented as a whole keeps its tasks', () {
      final plan = parsePlan('  - A\n    - a1\n  - B');
      expect(plan.groups.single.tasks.map((t) => t.title), ['A', 'B']);
      expect(plan.groups.single.tasks.first.steps, ['a1']);
    });

    test('a one-space indent is still level 0', () {
      final plan = parsePlan('- A\n - B');
      expect(plan.groups.single.tasks.map((t) => t.title), ['A', 'B']);
    });

    test('a deep step is flat; empty steps are dropped', () {
      final plan = parsePlan('- A\n  - a1\n      - a2\n  -\n  - [x] hâlâ');
      expect(plan.groups.single.tasks.single.steps, ['a1', 'a2', '[x] hâlâ']);
    });

    test('an indented first line after a heading is a task, not a step', () {
      final plan = parsePlan('# P\n  - A\n  - B');
      expect(plan.groups.single.tasks.map((t) => t.title), ['A', 'B']);
    });

    test('a step after a heading with no task above becomes a task', () {
      final plan = parsePlan('- A\n# P\n  - x\n- y');
      expect(plan.groups.first.tasks.single.steps, isEmpty);
      expect(plan.groups.last.tasks.map((t) => t.title), ['x', 'y']);
    });
  });

  group('notes', () {
    test('> lines go to the previous task, joined', () {
      final task = only('- A\n  > bir\n  > iki\n  - adım\n  > üç\n  >');
      expect(task.notes, 'bir\niki\nüç');
      expect(task.steps, ['adım']);
    });

    test('a task without notes has none', () {
      expect(only('- A').notes, isNull);
    });

    test('a note before any task is a warning', () {
      final plan = parsePlan('> yetim\n- A\n# P\n> yine');
      expect(kinds(plan), [
        ImportWarningKind.orphanNote,
        ImportWarningKind.orphanNote,
      ]);
      expect(plan.warnings.first.line, 1);
      expect(plan.warnings.first.text, 'yetim');
      expect(plan.warnings.first.toString(), 'line 1: orphanNote "yetim"');
      expect(plan.groups.first.tasks.single.notes, isNull);
    });
  });

  group('tags', () {
    test('duration: minutes, hours, both, decimal, long words', () {
      expect(only('- A [25dk]').estimateMin, 25);
      expect(only('- A [25 dk]').estimateMin, 25);
      expect(only('- A [90dak]').estimateMin, 90);
      expect(only('- A [5 dakika]').estimateMin, 5);
      expect(only('- A [2sa]').estimateMin, 120);
      expect(only('- A [2 saat]').estimateMin, 120);
      expect(only('- A [1sa30dk]').estimateMin, 90);
      expect(only('- A [1 sa 30 dk]').estimateMin, 90);
      expect(only('- A [1,5sa]').estimateMin, 90);
      expect(only('- A [1.5 sa]').estimateMin, 90);
      expect(only('- A [25DK]').estimateMin, 25);
      expect(only('- A [25dk]').title, 'A');
    });

    test('duration out of range stays in the title with a warning', () {
      for (final tag in ['[0dk]', '[25sa]', '[0sa]']) {
        final plan = parsePlan('- A $tag');
        final task = plan.groups.single.tasks.single;
        expect(task.title, 'A $tag');
        expect(task.estimateMin, isNull);
        expect(kinds(plan), [ImportWarningKind.badDuration]);
      }
    });

    test('priority: words in any case and numbers', () {
      expect(only('- A [!yüksek]').priority, 1);
      expect(only('- A [!YÜKSEK]').priority, 1);
      expect(only('- A [!yuksek]').priority, 1);
      expect(only('- A [!Orta]').priority, 2);
      expect(only('- A [!düşük]').priority, 3);
      expect(only('- A [!DÜŞÜK]').priority, 3);
      expect(only('- A [!dusuk]').priority, 3);
      expect(only('- A [!4]').priority, 4);
      expect(only('- A [!1]').priority, 1);
      expect(only('- A [!5]').priority, isNull);
      expect(only('- A [!5]').title, 'A [!5]');
    });

    test('deadline: real dates only', () {
      expect(only('- A [son:2026-12-20]').deadline, LogicalDate(2026, 12, 20));
      expect(only('- A [SON: 2026-12-20]').deadline, LogicalDate(2026, 12, 20));
      expect(only('- A [son:2026-12-20]').title, 'A');
      for (final bad in ['2026-02-30', '20.12.2026', '', 'yarın']) {
        final plan = parsePlan('- A [son:$bad]');
        final task = plan.groups.single.tasks.single;
        expect(task.deadline, isNull);
        expect(task.title, 'A [son:$bad]');
        expect(kinds(plan), [ImportWarningKind.badDate]);
        expect(plan.warnings.single.text, '[son:$bad]');
      }
    });

    test('energy', () {
      expect(only('- A [enerji:düşük]').energy, ImportEnergy.low);
      expect(only('- A [Enerji: ORTA]').energy, ImportEnergy.medium);
      expect(only('- A [enerji:yüksek]').energy, ImportEnergy.high);
      final plan = parsePlan('- A [enerji:aşırı]');
      final task = plan.groups.single.tasks.single;
      expect(task.energy, isNull);
      expect(task.title, 'A [enerji:aşırı]');
      expect(kinds(plan), [ImportWarningKind.unknownValue]);
    });

    test('context: one, several, Turkish spelling, unknown', () {
      expect(only('- A [bağlam:bilgisayar]').contexts, {
        ImportContext.computer,
      });
      expect(only('- A [bağlam:telefon,ev]').contexts, {
        ImportContext.phone,
        ImportContext.home,
      });
      expect(only('- A [Bağlam: dışarı + ev]').contexts, {
        ImportContext.outside,
        ImportContext.home,
      });
      expect(only('- A').contexts, isEmpty);
      final plan = parsePlan('- A [bağlam:ev,ay]');
      final task = plan.groups.single.tasks.single;
      expect(task.contexts, isEmpty);
      expect(task.title, 'A [bağlam:ev,ay]');
      expect(kinds(plan), [ImportWarningKind.unknownValue]);
    });

    test('target: a number and a unit word', () {
      final task = only('- Oku [10 sayfa]');
      expect(task.targetTotal, 10);
      expect(task.targetUnit, 'sayfa');
      expect(task.title, 'Oku');
      expect(only('- A [2,5 km]').targetTotal, 2.5);
      expect(only('- A [12 şınav seti]').targetUnit, 'şınav seti');
    });

    test('target: zero, a long or a colon unit stays in the text', () {
      for (final tag in ['[0 sayfa]', '[3 ${'u' * 25}]', '[3 a:b]']) {
        final task = only('- A $tag');
        expect(task.targetTotal, isNull);
        expect(task.title, 'A $tag');
      }
    });

    test('repeat', () {
      final task = only('- Gitar çal [tekrar]');
      expect(task.repeatable, isTrue);
      expect(task.title, 'Gitar çal');
      expect(only('- A').repeatable, isFalse);
    });

    test('all tags together, anywhere in the line', () {
      final task = only(
        '- [25dk] Rapor [!yüksek] yaz [10 sayfa] [son:2026-12-20] '
        '[enerji:düşük] [bağlam:bilgisayar] [tekrar]',
      );
      expect(task.title, 'Rapor yaz');
      expect(task.estimateMin, 25);
      expect(task.priority, 1);
      expect(task.targetTotal, 10);
      expect(task.targetUnit, 'sayfa');
      expect(task.deadline, LogicalDate(2026, 12, 20));
      expect(task.energy, ImportEnergy.low);
      expect(task.contexts, {ImportContext.computer});
      expect(task.repeatable, isTrue);
    });

    test('unknown tags stay in the text, no warning', () {
      final plan = parsePlan('- Kitap [PDF] oku [x] [] [a [b]');
      expect(
        plan.groups.single.tasks.single.title,
        'Kitap [PDF] oku [x] [] [a [b]',
      );
      expect(plan.warnings, isEmpty);
    });

    test('Turkish letters survive', () {
      expect(only('- İşi bitir ğüşıöç').title, 'İşi bitir ğüşıöç');
    });

    test('the second tag of a kind stays with a warning', () {
      final plan = parsePlan(
        '- A [25dk] [30dk] [!1] [!2] [son:2026-01-01] [son:2026-01-02]'
        ' [enerji:orta] [enerji:düşük] [bağlam:ev] [bağlam:telefon]'
        ' [5 sayfa] [6 sayfa] [tekrar] [tekrar]',
      );
      final task = plan.groups.single.tasks.single;
      expect(task.estimateMin, 25);
      expect(task.priority, 1);
      expect(task.deadline, LogicalDate(2026, 1, 1));
      expect(task.energy, ImportEnergy.medium);
      expect(task.contexts, {ImportContext.home});
      expect(task.targetTotal, 5);
      expect(
        task.title,
        'A [30dk] [!2] [son:2026-01-02] [enerji:düşük] '
        '[bağlam:telefon] [6 sayfa] [tekrar]',
      );
      expect(kinds(plan).toSet(), {ImportWarningKind.duplicateTag});
      expect(plan.warnings, hasLength(7));
    });

    test('an item with only tags is skipped with a warning', () {
      final plan = parsePlan('- [25dk]\n- Gerçek');
      expect(plan.groups.single.tasks.single.title, 'Gerçek');
      expect(kinds(plan), [ImportWarningKind.emptyTitle]);
      expect(plan.warnings.single.line, 1);
    });

    test('an empty bullet is skipped with a warning', () {
      final plan = parsePlan('-\n- A');
      expect(plan.groups.single.tasks.single.title, 'A');
      expect(kinds(plan), [ImportWarningKind.emptyTitle]);
    });
  });

  test('a whole plan: project, tasks, steps, notes, tags', () {
    final plan = parsePlan('''
# Tez
- Kaynak tara [2sa] [!yüksek]
  - Makaleleri indir
  - Özet çıkar
  > Önce son beş yıl
- Taslak yaz [10 sayfa] [son:2026-12-20]

# Hobi [havuz]
- Gitar [30dk] [tekrar]
- Resim
''');
    expect(plan.groups.map((g) => (g.name, g.pool)), [
      ('Tez', false),
      ('Hobi', true),
    ]);
    expect(plan.taskCount, 4);
    expect(plan.stepCount, 2);
    final first = plan.groups.first.tasks.first;
    expect(first.title, 'Kaynak tara');
    expect(first.estimateMin, 120);
    expect(first.notes, 'Önce son beş yıl');
    expect(first.line, 2);
    expect(plan.warnings, isEmpty);
  });
}
