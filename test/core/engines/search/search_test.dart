import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/search/search.dart';

void main() {
  final today = LogicalDate(2026, 12, 1);

  SearchItem task(
    String id,
    String title, {
    String? body,
    String? parent,
    SearchStatus status = SearchStatus.open,
    int? estimateMin,
    int? priority,
    LogicalDate? deadline,
    int? contextMask,
  }) => SearchItem(
    kind: SearchKind.task,
    id: id,
    title: title,
    body: body,
    parent: parent,
    status: status,
    estimateMin: estimateMin,
    priority: priority,
    deadline: deadline,
    contextMask: contextMask,
  );

  List<String> ids(
    Iterable<SearchItem> items,
    String text, {
    SearchFilters filters = const SearchFilters(),
  }) => [
    for (final h in searchItems(items, text, filters: filters, today: today))
      h.item.id,
  ];

  group('Turkish letter case (ROADMAP 1.9.3)', () {
    final items = [task('a', 'İstanbul gezisi'), task('b', 'ılık süt')];

    test('"istanbul" finds "İstanbul"', () {
      expect(ids(items, 'istanbul'), ['a']);
      expect(ids(items, 'İSTANBUL'), ['a']);
    });

    test('dotless ı and dotted i stay different letters', () {
      expect(ids(items, 'ılık'), ['b']);
      expect(ids(items, 'ILIK'), ['b']);
      expect(ids(items, 'ilik'), isEmpty);
      expect(ids(items, 'Istanbul'), isEmpty);
    });

    test('folding trims and lower-cases', () {
      expect(foldForSearch('  İĞNE  '), 'iğne');
    });
  });

  group('matching', () {
    final items = [
      task('t1', 'Taslak yaz', body: 'Giriş bölümü', parent: 'Tez'),
      task('t2', 'Kaynakça', body: 'taslak listesi', parent: 'Tez'),
      task('t3', 'Çamaşır'),
      const SearchItem(kind: SearchKind.project, id: 'p1', title: 'Tez'),
    ];

    test('title, notes and parent are searched', () {
      expect(ids(items, 'giriş'), ['t1']);
      expect(ids(items, 'tez'), ['p1', 't1', 't2']);
      expect(ids(items, 'çamaşır'), ['t3']);
    });

    test('every word must occur, in any order', () {
      expect(ids(items, 'yaz taslak'), ['t1']);
      expect(ids(items, 'taslak çamaşır'), isEmpty);
    });

    test('best matches first, ties in the given order', () {
      expect(ids(items, 'taslak'), ['t1', 't2']);
      final more = [
        task('x', 'Büyük taslak'),
        task('y', 'Taslak'),
        task('z', 'notlar', body: 'taslak'),
        task('w', 'Taslak notu'),
      ];
      expect(ids(more, 'taslak'), ['y', 'w', 'x', 'z']);
      // Words all in the title but not as a phrase.
      expect(ids([task('a', 'yaz bir taslak')], 'taslak yaz'), ['a']);
      final hits = searchItems(
        [task('a', 'yaz bir taslak')],
        'taslak yaz',
        today: today,
      );
      expect(hits.single.score, 100);
    });

    test('an empty text lists everything that passes the filters', () {
      expect(ids(items, ''), ['t1', 't2', 't3', 'p1']);
      expect(ids(items, '   '), ['t1', 't2', 't3', 'p1']);
    });
  });

  group('quick filters (ROADMAP 1.9.4)', () {
    final items = [
      task('open', 'A', estimateMin: 10, priority: 1, contextMask: 1),
      task('done', 'B', status: SearchStatus.done, estimateMin: 45),
      task('wait', 'C', status: SearchStatus.waiting, priority: 3),
      task(
        'late',
        'D',
        deadline: LogicalDate(2026, 11, 30),
        estimateMin: 20,
        contextMask: 2 | 4,
      ),
      task(
        'doneLate',
        'E',
        status: SearchStatus.done,
        deadline: LogicalDate(2026, 11, 1),
      ),
      task('now', 'F', deadline: today),
      task('soon', 'G', deadline: LogicalDate(2026, 12, 8)),
      task('far', 'H', deadline: LogicalDate(2026, 12, 9)),
      const SearchItem(kind: SearchKind.routine, id: 'r', title: 'Rutin'),
    ];

    List<String> with_(SearchFilters f) => ids(items, '', filters: f);

    test('no filter means everything, filters mean tasks only', () {
      expect(with_(const SearchFilters()), hasLength(9));
      expect(const SearchFilters().isEmpty, isTrue);
      expect(with_(const SearchFilters(maxMinutes: 999)), isNot(contains('r')));
    });

    test('status', () {
      expect(with_(const SearchFilters(statuses: {SearchStatus.done})), [
        'done',
        'doneLate',
      ]);
      expect(
        with_(
          const SearchFilters(
            statuses: {SearchStatus.waiting, SearchStatus.done},
          ),
        ),
        ['done', 'wait', 'doneLate'],
      );
    });

    test('duration up to X; no estimate does not match', () {
      expect(with_(const SearchFilters(maxMinutes: 20)), ['open', 'late']);
      expect(with_(const SearchFilters(maxMinutes: 9)), isEmpty);
    });

    test('priority', () {
      expect(with_(const SearchFilters(priorities: {1, 3})), ['open', 'wait']);
    });

    test('context bit', () {
      expect(with_(const SearchFilters(contextBit: 1)), ['open']);
      expect(with_(const SearchFilters(contextBit: 4)), ['late']);
      expect(with_(const SearchFilters(contextBit: 8)), isEmpty);
    });

    test('deadline', () {
      expect(with_(const SearchFilters(due: DueFilter.overdue)), ['late']);
      expect(with_(const SearchFilters(due: DueFilter.today)), ['now']);
      expect(with_(const SearchFilters(due: DueFilter.next7days)), [
        'now',
        'soon',
      ]);
      expect(with_(const SearchFilters(due: DueFilter.none)), [
        'open',
        'done',
        'wait',
      ]);
    });

    test('filters combine and work with a text', () {
      expect(
        ids(
          items,
          'd',
          filters: const SearchFilters(maxMinutes: 30, contextBit: 2),
        ),
        ['late'],
      );
    });

    test('copyWith and equality', () {
      const f = SearchFilters(
        statuses: {SearchStatus.open},
        maxMinutes: 15,
        priorities: {2},
        due: DueFilter.today,
        contextBit: 1,
      );
      expect(f.copyWith(), f);
      expect(f.copyWith().hashCode, f.hashCode);
      expect(f.copyWith(maxMinutes: 5).maxMinutes, 5);
      expect(f.copyWith(clearMaxMinutes: true).maxMinutes, isNull);
      expect(f.copyWith(due: DueFilter.none).due, DueFilter.none);
      expect(f.copyWith(clearDue: true).due, isNull);
      expect(f.copyWith(contextBit: 2).contextBit, 2);
      expect(f.copyWith(clearContext: true).contextBit, isNull);
      expect(f.copyWith(statuses: {SearchStatus.done}).statuses, {
        SearchStatus.done,
      });
      expect(f.copyWith(priorities: {1}).priorities, {1});
      expect(f == f.copyWith(maxMinutes: 5), isFalse);
      expect(f == const SearchFilters(statuses: {SearchStatus.open}), isFalse);
      expect(f == Object(), isFalse);
    });
  });
}
