import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/fractional_index/fractional_index.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/projects/domain/project.dart';

import '../../support/harness.dart';

void main() {
  late AppHarness harness;
  late ProjectRepository repo;

  setUp(() {
    harness = AppHarness();
    repo = ProjectRepository(
      harness.db,
      harness.clock,
      UuidV7Generator(harness.clock),
      () async => 'device-1',
    );
  });

  Future<List<String>> names() async =>
      (await repo.getAll()).map((p) => p.name).toList();

  group('create (ROADMAP 1.1.2)', () {
    test('only a name is needed; everything else gets its default', () async {
      final project = await repo.create(name: 'Tez');
      expect(project.name, 'Tez');
      expect(project.type, ProjectType.sequential);
      expect(project.status, ProjectStatus.active);
      expect(project.color, 0);
      expect(project.poolPick, isNull);
      expect(project.description, isNull);
      expect(project.deadline, isNull);
      expect(project.completedAt, isNull);
      expect(isUuidV7(project.id), isTrue);
    });

    test('stamps times and device from the clock and identity', () async {
      final project = await repo.create(name: 'Tez');
      final expected = harness.clock.now().toUtc();
      expect(project.createdAt, expected);
      expect(project.updatedAt, expected);
      final row = await harness.db.select(harness.db.projects).getSingle();
      expect(row.deviceId, 'device-1');
      expect(row.visibleOn, 15);
      expect(row.localOnly, isFalse);
    });

    test('trims the name; a blank name is refused', () async {
      expect((await repo.create(name: '  Tez  ')).name, 'Tez');
      await expectLater(repo.create(name: '   '), throwsArgumentError);
      await expectLater(repo.create(name: ''), throwsArgumentError);
      expect(await names(), ['Tez']);
    });

    test('colours go to the least used palette colour', () async {
      final colors = <int?>[];
      for (var i = 0; i < projectPaletteSize + 2; i++) {
        colors.add((await repo.create(name: 'P$i')).color);
      }
      expect(colors, [0, 1, 2, 3, 4, 5, 6, 7, 0, 1]);
    });

    test('a chosen colour is kept; an invalid one falls back', () async {
      expect((await repo.create(name: 'A', color: 5)).color, 5);
      expect((await repo.create(name: 'B', color: 99)).color, 0);
      // 0 is taken by B now, so the least used colour is 1.
      expect((await repo.create(name: 'C', color: -1)).color, 1);
    });

    test('blank optional text becomes null, text is trimmed', () async {
      final project = await repo.create(
        name: 'X',
        description: '  ',
        category: ' Okul ',
        emoji: '',
        targetUnit: ' sayfa ',
        targetTotal: 120,
        deadline: LogicalDate(2026, 12, 31),
      );
      expect(project.description, isNull);
      expect(project.category, 'Okul');
      expect(project.emoji, isNull);
      expect(project.targetUnit, 'sayfa');
      expect(project.targetTotal, 120);
      expect(project.deadline, LogicalDate(2026, 12, 31));
    });

    test('new projects go to the end of the list', () async {
      await repo.create(name: 'A');
      await repo.create(name: 'B');
      await repo.create(name: 'C');
      expect(await names(), ['A', 'B', 'C']);
    });

    test('a pool gets the pick mode; others never keep one', () async {
      final pool = await repo.create(name: 'Hobi', type: ProjectType.pool);
      expect(pool.poolPick, PoolPick.next);
      final random = await repo.create(
        name: 'Gereklilik',
        type: ProjectType.pool,
        poolPick: PoolPick.random,
      );
      expect(random.poolPick, PoolPick.random);
      final plain = await repo.create(name: 'Tez', poolPick: PoolPick.random);
      expect(plain.poolPick, isNull);
    });
  });

  group('update (ROADMAP 1.1.3)', () {
    test('saves every editable field', () async {
      final created = await repo.create(name: 'Tez');
      harness.clock.advance(const Duration(hours: 1));
      await repo.update(
        created.copyWith(
          name: ' Yeni ad ',
          description: 'Uzun açıklama',
          category: 'Okul',
          color: 4,
          emoji: '📚',
          type: ProjectType.parallel,
          status: ProjectStatus.onHold,
          deadline: LogicalDate(2027, 1, 15),
          targetUnit: 'sayfa',
          targetTotal: 250.5,
        ),
      );
      final saved = (await repo.get(created.id))!;
      expect(saved.name, 'Yeni ad');
      expect(saved.description, 'Uzun açıklama');
      expect(saved.category, 'Okul');
      expect(saved.color, 4);
      expect(saved.emoji, '📚');
      expect(saved.type, ProjectType.parallel);
      expect(saved.status, ProjectStatus.onHold);
      expect(saved.deadline, LogicalDate(2027, 1, 15));
      expect(saved.targetUnit, 'sayfa');
      expect(saved.targetTotal, 250.5);
      expect(saved.createdAt, created.createdAt);
      expect(saved.updatedAt.isAfter(created.updatedAt), isTrue);
      expect(saved.sortKey, created.sortKey);
    });

    test('clearing fields stores null', () async {
      final created = await repo.create(
        name: 'Tez',
        description: 'x',
        deadline: LogicalDate(2026, 12, 31),
        targetTotal: 5,
      );
      await repo.update(
        created.copyWith(description: '', deadline: null, targetTotal: null),
      );
      final saved = (await repo.get(created.id))!;
      expect(saved.description, isNull);
      expect(saved.deadline, isNull);
      expect(saved.targetTotal, isNull);
    });

    test('changing the type to or from pool fixes the pick mode', () async {
      final created = await repo.create(name: 'Liste');
      await repo.update(created.copyWith(type: ProjectType.pool));
      expect((await repo.get(created.id))!.poolPick, PoolPick.next);
      await repo.update(
        created.copyWith(type: ProjectType.pool, poolPick: PoolPick.random),
      );
      expect((await repo.get(created.id))!.poolPick, PoolPick.random);
      await repo.update(created.copyWith(type: ProjectType.sequential));
      expect((await repo.get(created.id))!.poolPick, isNull);
    });

    test('blank name or unknown project is refused', () async {
      final created = await repo.create(name: 'Tez');
      await expectLater(
        repo.update(created.copyWith(name: ' ')),
        throwsArgumentError,
      );
      await expectLater(
        repo.update(created.copyWith(id: 'missing')),
        throwsStateError,
      );
      expect((await repo.get(created.id))!.name, 'Tez');
    });
  });

  group('status and archive (ROADMAP 1.1.5)', () {
    test('every status can be reached from every other', () async {
      final project = await repo.create(name: 'Tez');
      for (final from in ProjectStatus.values) {
        for (final to in ProjectStatus.values) {
          await repo.setStatus(project.id, from);
          await repo.setStatus(project.id, to);
          expect((await repo.get(project.id))!.status, to);
        }
      }
    });

    test('unarchive brings an archived project back as active', () async {
      final project = await repo.create(name: 'Tez');
      await repo.setStatus(project.id, ProjectStatus.archived);
      expect((await repo.get(project.id))!.isArchived, isTrue);
      await repo.unarchive(project.id);
      expect((await repo.get(project.id))!.status, ProjectStatus.active);
    });

    test('a status change updates the timestamp and keeps the order', () async {
      final project = await repo.create(name: 'Tez');
      harness.clock.advance(const Duration(minutes: 5));
      await repo.setStatus(project.id, ProjectStatus.someday);
      final saved = (await repo.get(project.id))!;
      expect(saved.updatedAt.isAfter(project.updatedAt), isTrue);
      expect(saved.sortKey, project.sortKey);
    });

    test('an unknown id is refused', () async {
      await expectLater(
        repo.setStatus('missing', ProjectStatus.archived),
        throwsStateError,
      );
    });
  });

  group('order (ROADMAP 1.1.4, DNT-4)', () {
    late List<Project> p;

    setUp(() async {
      p = [
        for (final name in ['A', 'B', 'C', 'D']) await repo.create(name: name),
      ];
    });

    test('move to the front', () async {
      await repo.move(p[2].id, beforeId: p[0].id);
      expect(await names(), ['C', 'A', 'B', 'D']);
    });

    test('move to the end', () async {
      await repo.move(p[0].id, afterId: p[3].id);
      expect(await names(), ['B', 'C', 'D', 'A']);
    });

    test('move between two neighbours changes only the moved key', () async {
      final before = {for (final x in await repo.getAll()) x.id: x.sortKey};
      await repo.move(p[3].id, afterId: p[0].id, beforeId: p[1].id);
      expect(await names(), ['A', 'D', 'B', 'C']);
      for (final x in await repo.getAll()) {
        if (x.id != p[3].id) expect(x.sortKey, before[x.id]);
      }
    });

    test('the order survives reading it again', () async {
      await repo.move(p[1].id, afterId: p[3].id);
      expect(await names(), ['A', 'C', 'D', 'B']);
      expect(await names(), ['A', 'C', 'D', 'B']);
    });

    test('many moves to the same spot rebalance overlong keys', () async {
      // Always insert between the first two: keys keep growing.
      for (var i = 0; i < 70; i++) {
        final list = await repo.getAll();
        await repo.move(
          list.last.id,
          afterId: list[0].id,
          beforeId: list[1].id,
        );
      }
      final keys = (await repo.getAll()).map((x) => x.sortKey).toList();
      expect(keys.every((k) => !needsRebalance(k)), isTrue);
      expect(keys.toSet(), hasLength(4));
      final sorted = [...keys]..sort();
      expect(keys, sorted);
    });

    test('an unknown id is refused', () async {
      await expectLater(
        repo.move('missing', afterId: p[0].id),
        throwsStateError,
      );
    });
  });

  group('delete to the trash (ROADMAP 1.1.6)', () {
    test('a deleted project leaves the live list but stays stored', () async {
      final a = await repo.create(name: 'A');
      await repo.create(name: 'B');
      await repo.softDelete(a.id);
      expect(await names(), ['B']);
      expect(await repo.get(a.id), isNull);
      final trash = await repo.getDeleted();
      expect(trash.map((x) => x.name), ['A']);
      final row = await (harness.db.select(
        harness.db.projects,
      )..where((t) => t.id.equals(a.id))).getSingle();
      expect(row.deletedAt, harness.clock.now().toUtc().millisecondsSinceEpoch);
    });

    test('restore puts it back in its old place', () async {
      final a = await repo.create(name: 'A');
      await repo.create(name: 'B');
      await repo.softDelete(a.id);
      await repo.restore(a.id);
      expect(await names(), ['A', 'B']);
      expect(await repo.getDeleted(), isEmpty);
    });

    test(
      'a deleted project cannot be edited; the trash lists newest first',
      () async {
        final a = await repo.create(name: 'A');
        final b = await repo.create(name: 'B');
        await repo.softDelete(a.id);
        harness.clock.advance(const Duration(minutes: 1));
        await repo.softDelete(b.id);
        await expectLater(
          repo.setStatus(a.id, ProjectStatus.archived),
          throwsStateError,
        );
        expect((await repo.getDeleted()).map((x) => x.name), ['B', 'A']);
      },
    );

    test('deleted projects do not count for the next colour', () async {
      final a = await repo.create(name: 'A');
      await repo.softDelete(a.id);
      expect((await repo.create(name: 'B')).color, 0);
    });
  });

  group('watchAll', () {
    test('emits the list now and after every change', () async {
      final emissions = <List<String>>[];
      final sub = repo.watchAll().listen(
        (list) => emissions.add([for (final p in list) p.name]),
      );
      addTearDown(sub.cancel);
      await pumpEventQueue();
      await repo.create(name: 'A');
      await pumpEventQueue();
      final b = await repo.create(name: 'B');
      await pumpEventQueue();
      await repo.softDelete(b.id);
      await pumpEventQueue();
      expect(emissions.first, isEmpty);
      expect(emissions.last, ['A']);
      expect(emissions.any((e) => e.join(',') == 'A,B'), isTrue);
    });
  });
}
