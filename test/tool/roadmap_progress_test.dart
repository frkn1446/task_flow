import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/roadmap_progress.dart';

const _sample = '''
# Yol Haritası
> The implementer turns `- [ ]` into `- [x]` (this line is not a step).

## Faz 0 — Temel

### 0.1 Proje iskeleti
- [x] 0.1.1 `flutter create` ...
- [X] 0.1.2 pubspec
- [ ] 0.1.3 Klasör yapısı
  - [ ] nested items are not steps
**Kabul:** ...

## Faz 1 — Çekirdek
- [ ] 1.1.1 projects tablosu

## Faz 7 — Genişleme
- [x] 7.1 Web
''';

void main() {
  group('parseRoadmap', () {
    final progress = parseRoadmap(_sample);

    test('groups steps by phase heading', () {
      expect(progress.phases.map((p) => p.title), [
        'Faz 0 — Temel',
        'Faz 1 — Çekirdek',
        'Faz 7 — Genişleme',
      ]);
      expect(progress.phases.map((p) => (p.done, p.total)), [
        (2, 3),
        (0, 1),
        (1, 1),
      ]);
    });

    test('counts only top-level checkbox lines', () {
      expect(progress.total, 5);
      expect(progress.done, 3);
    });

    test('reads step ids and titles', () {
      final first = progress.steps.first;
      expect(first.id, '0.1.1');
      expect(first.title, '`flutter create` ...');
      expect(first.done, isTrue);
    });

    test('next is the first unchecked step', () {
      expect(progress.next?.id, '0.1.3');
    });

    test('Faz 6 comes before Faz 5 (DNT-27)', () {
      const text =
          '## Faz 4 — A\n- [x] 4.1\n## Faz 5 — B\n- [ ] 5.1\n'
          '## Faz 6 — C\n- [ ] 6.0\n## Faz 7 — D\n- [ ] 7.1\n';
      expect(parseRoadmap(text).next?.id, '6.0');
      final sixDone = text.replaceFirst('[ ] 6.0', '[x] 6.0');
      expect(parseRoadmap(sixDone).next?.id, '5.1');
    });

    test('handles CRLF line endings', () {
      final crlf = parseRoadmap(_sample.replaceAll('\n', '\r\n'));
      expect((crlf.done, crlf.total), (3, 5));
    });

    test('steps before any phase heading get a "-" phase', () {
      final p = parseRoadmap('- [x] a\n- [ ] b\n');
      expect(p.phases.single.title, '-');
      expect((p.done, p.total), (1, 2));
    });

    test('empty document', () {
      final p = parseRoadmap('');
      expect(p.total, 0);
      expect(p.next, isNull);
    });
  });

  group('formatPercent', () {
    test('one decimal with a Turkish comma', () {
      expect(formatPercent(1, 3), '%33,3');
      expect(formatPercent(2, 3), '%66,7');
      expect(formatPercent(8, 356), '%2,2');
    });

    test('whole numbers have no decimals', () {
      expect(formatPercent(1, 2), '%50');
      expect(formatPercent(5, 5), '%100');
      expect(formatPercent(0, 5), '%0');
    });

    test('zero total is %0', () {
      expect(formatPercent(0, 0), '%0');
    });
  });

  group('formatProgressReport', () {
    test('lists overall, phases and next step', () {
      expect(
        formatProgressReport(parseRoadmap(_sample)),
        'Genel ilerleme: %60 (3/5 adım)\n'
        '  Faz 0 — Temel: %66,7 (2/3)\n'
        '  Faz 1 — Çekirdek: %0 (0/1)\n'
        '  Faz 7 — Genişleme: %100 (1/1)\n'
        'Sıradaki: 0.1.3',
      );
    });

    test('says when everything is done', () {
      expect(
        formatProgressReport(parseRoadmap('## Faz 0 — T\n- [x] 0.1\n')),
        endsWith('Sıradaki: yok (tümü tamam)'),
      );
    });
  });

  test('the real ROADMAP parses into phases 0-7 with steps', () {
    final markdown = File('docs/ROADMAP.md').readAsStringSync();
    final progress = parseRoadmap(markdown);
    expect(progress.phases.map((p) => p.title.split(' ').take(2).join(' ')), [
      'Faz 0',
      'Faz 1',
      'Faz 2',
      'Faz 3',
      'Faz 4',
      'Faz 5',
      'Faz 6',
      'Faz 7',
    ]);
    final checkboxLines = RegExp(
      r'^- \[[ xX]\] ',
      multiLine: true,
    ).allMatches(markdown.replaceAll('\r\n', '\n')).length;
    expect(progress.total, checkboxLines);
    expect(progress.phases.every((p) => p.total > 0), isTrue);
  });
}
